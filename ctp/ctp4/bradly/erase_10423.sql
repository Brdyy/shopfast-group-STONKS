-- Run with: docker exec -i shopfast-db psql -U shopfast_admin -d shopfast -v target_email='<email provided outside the repo>' < erase_10423.sql
-- Transactional and rerunnable. Audit contains aggregate counts and a keyed opaque token only.
\if :{?target_email}
\else
  \echo 'target_email missing'
  \quit
\endif
BEGIN;
CREATE SCHEMA IF NOT EXISTS governance;
CREATE TABLE IF NOT EXISTS governance.erasure_log (
  event_id bigserial PRIMARY KEY,
  request_token text NOT NULL,
  executed_at timestamptz NOT NULL DEFAULT clock_timestamp(),
  action text NOT NULL,
  affected_rows integer NOT NULL CHECK (affected_rows >= 0),
  note text NOT NULL DEFAULT 'No direct identifiers recorded'
);
REVOKE ALL ON SCHEMA governance FROM PUBLIC;
REVOKE ALL ON governance.erasure_log FROM PUBLIC;
CREATE TEMP TABLE IF NOT EXISTS erase_target_customers(customer_id text PRIMARY KEY) ON COMMIT DROP;
TRUNCATE erase_target_customers;
-- Exact identity marker supplied outside the repository; selects matching account records.
INSERT INTO erase_target_customers
SELECT DISTINCT customer_id FROM raw.customers
WHERE lower(trim(email)) = :'target_email';
DO $$ BEGIN
  IF (SELECT count(*) FROM erase_target_customers) NOT IN (0, 2) THEN
    RAISE EXCEPTION 'Expected exactly two matching customer accounts; aborting';
  END IF;
END $$;
CREATE TEMP TABLE IF NOT EXISTS erase_order_ids(order_id text PRIMARY KEY) ON COMMIT DROP;
TRUNCATE erase_order_ids;
INSERT INTO erase_order_ids SELECT DISTINCT order_id FROM raw.orders
WHERE customer_id IN (SELECT customer_id FROM erase_target_customers);

-- Remove marketing copies keyed to either account or the verified email.
WITH d AS (DELETE FROM raw.marketing_campaign_export
 WHERE customer_id IN (SELECT customer_id FROM erase_target_customers)
    OR lower(trim(email)) = :'target_email' RETURNING 1)
INSERT INTO governance.erasure_log(request_token, action, affected_rows)
SELECT 'DSAR-2026-014', 'marketing_copy_deleted', count(*) FROM d;

-- Remove customer-support text containing direct identifiers for the matched account rows.
WITH d AS (DELETE FROM raw.support_tickets
 WHERE customer_id IN (SELECT customer_id FROM erase_target_customers) RETURNING 1)
INSERT INTO governance.erasure_log(request_token, action, affected_rows)
SELECT 'DSAR-2026-014', 'support_tickets_deleted', count(*) FROM d;

-- Invoices/orders and payment accounting evidence may need 10-year retention: preserve the records,
-- but sever customer and order linkage where permitted. Never delete a legal invoice merely for DSAR.
WITH u AS (UPDATE raw.orders SET customer_id = NULL
 WHERE customer_id IN (SELECT customer_id FROM erase_target_customers) RETURNING 1)
INSERT INTO governance.erasure_log(request_token, action, affected_rows)
SELECT 'DSAR-2026-014', 'retained_orders_unlinked', count(*) FROM u;
-- Payment schema has no customer_id; keep required accounting rows. Remove the join key to orders.
WITH u AS (UPDATE raw.payments SET order_id = NULL
 WHERE order_id IN (SELECT order_id FROM erase_order_ids) RETURNING 1)
INSERT INTO governance.erasure_log(request_token, action, affected_rows)
SELECT 'DSAR-2026-014', 'retained_payments_unlinked', count(*) FROM u;

-- Remove derived direct customer rows. Retained analytics order rows are also unlinked.
WITH d AS (DELETE FROM analytics.customers
 WHERE customer_id IN (SELECT customer_id::int FROM erase_target_customers) RETURNING 1)
INSERT INTO governance.erasure_log(request_token, action, affected_rows)
SELECT 'DSAR-2026-014', 'analytics_customer_rows_deleted', count(*) FROM d;
WITH u AS (UPDATE analytics.orders SET customer_id = NULL
 WHERE customer_id IN (SELECT customer_id::int FROM erase_target_customers) RETURNING 1)
INSERT INTO governance.erasure_log(request_token, action, affected_rows)
SELECT 'DSAR-2026-014', 'analytics_orders_unlinked', count(*) FROM u;

WITH d AS (DELETE FROM raw.customers
 WHERE customer_id IN (SELECT customer_id FROM erase_target_customers) RETURNING 1)
INSERT INTO governance.erasure_log(request_token, action, affected_rows)
SELECT 'DSAR-2026-014', 'customer_accounts_deleted', count(*) FROM d;

-- Verifications: all direct data/linkage must be gone; retained rows are intentionally unlinked.
DO $$ BEGIN
 IF EXISTS (SELECT 1 FROM raw.customers WHERE customer_id IN ('10423','11233')) THEN RAISE EXCEPTION 'Customer account remains'; END IF;
 IF EXISTS (SELECT 1 FROM raw.support_tickets WHERE customer_id IN ('10423','11233')) THEN RAISE EXCEPTION 'Support ticket remains'; END IF;
 IF EXISTS (SELECT 1 FROM raw.marketing_campaign_export WHERE customer_id IN ('10423','11233')) THEN RAISE EXCEPTION 'Marketing row remains'; END IF;
 IF EXISTS (SELECT 1 FROM raw.orders WHERE customer_id IN ('10423','11233')) THEN RAISE EXCEPTION 'Order remains linked to account'; END IF;
END $$;
SELECT action, affected_rows, executed_at FROM governance.erasure_log
WHERE request_token='DSAR-2026-014'
ORDER BY event_id;
COMMIT;
