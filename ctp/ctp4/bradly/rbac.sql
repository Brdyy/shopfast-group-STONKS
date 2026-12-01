-- CTP4 ShopFast least-privilege policy. Run as shopfast_admin after 00_setup_analytics.sql.
DO $$ BEGIN
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname='analyst') THEN CREATE ROLE analyst NOLOGIN; END IF;
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname='marketing') THEN CREATE ROLE marketing NOLOGIN; END IF;
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname='data_science') THEN CREATE ROLE data_science NOLOGIN; END IF;
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname='support_fr') THEN CREATE ROLE support_fr NOLOGIN; END IF;
END $$;
GRANT analyst TO ana; GRANT marketing TO mkt; GRANT data_science TO ds; GRANT support_fr TO sup_fr;
REVOKE ALL ON SCHEMA raw FROM PUBLIC, analyst, marketing, data_science, support_fr;
REVOKE ALL ON ALL TABLES IN SCHEMA raw FROM PUBLIC, analyst, marketing, data_science, support_fr;
REVOKE ALL ON SCHEMA analytics FROM PUBLIC, analyst, marketing, data_science, support_fr;
GRANT USAGE ON SCHEMA analytics TO analyst, marketing, data_science, support_fr;
CREATE OR REPLACE VIEW analytics.v_customers_masked AS
 SELECT customer_id, left(first_name,1)||'.' AS first_initial,
 regexp_replace(email, '^([^@]).*(@.*)$', E'\\1***\\2') AS email,
 country_code, loyalty_tier, (birth_year/10)*10 AS birth_decade FROM analytics.customers;
GRANT SELECT ON analytics.v_customers_masked, analytics.orders TO analyst;
REVOKE ALL ON analytics.customers, analytics.orders FROM analyst;
CREATE OR REPLACE VIEW analytics.v_marketing_audience AS
 SELECT customer_id,email,first_name,loyalty_tier FROM analytics.customers WHERE has_marketing_consent IS TRUE;
GRANT SELECT ON analytics.v_marketing_audience TO marketing;
REVOKE ALL ON analytics.customers, analytics.orders FROM marketing;
CREATE OR REPLACE VIEW analytics.v_ds_churn_features AS
 SELECT encode(sha256(convert_to(c.customer_id::text || ':shopfast-ctp4-ds-salt-v1','UTF8')),'hex') AS customer_pseudo_id,
 c.country_code,c.loyalty_tier,c.birth_year,count(o.order_id)::int AS order_count,max(o.order_date) AS last_order_date,
 coalesce(sum(o.total_amount_eur),0)::numeric(12,2) AS lifetime_order_value_eur
 FROM analytics.customers c LEFT JOIN analytics.orders o USING(customer_id)
 GROUP BY c.customer_id,c.country_code,c.loyalty_tier,c.birth_year;
GRANT SELECT ON analytics.v_ds_churn_features TO data_science;
REVOKE ALL ON analytics.customers,analytics.orders,analytics.v_customers_masked FROM data_science;
REVOKE ALL ON analytics.customers FROM support_fr;
GRANT SELECT(customer_id,first_name,last_name,phone,country_code) ON analytics.customers TO support_fr;
ALTER TABLE analytics.customers ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS support_fr_french_customers ON analytics.customers;
CREATE POLICY support_fr_french_customers ON analytics.customers FOR SELECT TO support_fr USING(country_code='FR');
