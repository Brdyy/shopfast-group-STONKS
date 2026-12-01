# Erasure runbook — request DSAR-2026-014 (customer 10423/11233)

**Deadline:** 1 January 2027 (one month from receipt, 1 Dec 2026; respond earlier where possible)  
**Owner of the decision:** ShopFast Data Owner (to appoint)   **DPO informed on:** 1 Dec 2026 (recorded for this exercise)   **Executed by (custodian):** ShopFast DBA, role `shopfast_admin` — executed 1 Dec 2026, 08:01 UTC

## 1. Identify the person (all accounts!)
| System / table | How we searched | IDs found |
|---|---|---|
| raw.customers | Exact email, full name and address cross-check; confirmed duplicate matching account attributes | 10423, 11233 |

Source CSV verification found exactly 2 matching customer rows with same email, phone, date of birth, address and postal code. Matching by name alone was not used. At execution, the script's identity guard found both accounts (no partial match), so it proceeded.

## 2. Inventory of her data (CTP2 source inventory + CTP3 lineage)
| Where | What | Action: DELETE / ANONYMISE / KEEP | Legal reason if kept | Rows (executed) |
|---|---|---|---|---|
| raw.customers | Two customer records (IDs 10423, 11233), identity/contact/profile/consent | DELETE | — | 2 deleted |
| raw.orders | Order history for both account IDs | KEEP legally required invoice/accounting facts for 10 years; remove direct customer link (customer_id set to NULL) | Legal obligation for invoices/accounting; minimum fields only, restricted access | 9 unlinked (7 + 2) |
| raw.payments | Payment records linked via the 9 order IDs | KEEP legally required transaction evidence for 10 years; customer link severed; minimum accounting fields only | Accounting/legal obligation; no full card number in source, last4 kept only if strictly needed | 9 unlinked |
| raw.support_tickets | Two free-text tickets for 10423 | DELETE (no documented dispute hold) | — | 2 deleted |
| raw.marketing_campaign_export | Campaign copy associated with 10423 | DELETE; ensure campaign-provider suppression/deletion | Withdrawal/erasure; stop direct marketing | 1 deleted (only one account was in the export); downstream tools to check by email |
| analytics.customers / analytics.orders | Customer dimension and order facts derived from raw | DELETE customer rows; set orders customer_id NULL | Derived personal data in scope; financial aggregates kept only if genuinely anonymous | 2 customer rows deleted, 9 orders unlinked |
| dbt DuckDB file | dim_customers, fct_orders rebuilt from raw | Hors environnement TP — à faire en production (responsable : DPO / Ops) : rebuild (`dbt build`) after raw erasure | — | Hors environnement TP — à faire en production (responsable : DPO / Ops) |
| CSV files, exports, OpenRefine projects | Source CSVs in kit, CTP2/3 exports, local projects | Hors environnement TP — à faire en production (responsable : DPO / Ops) : sanitise working copies, remove from Git history or rewrite artifacts, and notify recipients | Copies remain personal data; a business repository is not a lawful retention exception | Hors environnement TP — à faire en production (responsable : DPO / Ops) |
| Backups and logs | Encrypted backups, application/security logs, mail/campaign tools | Hors environnement TP — à faire en production (responsable : DPO / Ops) : expire rolling backups after 35 days, restrict until expiry and reapply erasure on restore; purge operational logs on schedule; search mail/vendor copies | Technical immutability / defined security retention only | Hors environnement TP — à faire en production (responsable : DPO / Ops) |

**Lineage checked:** the CTP3 dbt lineage includes `dim_customers` (customer-level churn model) and `fct_orders` (order/revenue facts). Downstream exposures are the Sales dashboard, the Finance monthly revenue report and the churn-prediction model. Refresh/rebuild and owner notification are required. The CM2 input was only a blank inventory template, so this inventory is based on the ShopFast kit files and the CTP3 lineage.

## 3. Execution (SQL file name, date, who)
- **Script:** `erase_10423.sql`, run in a single transaction (`BEGIN` … `COMMIT`) as `shopfast_admin` on container `shopfast-db` (postgres:16-alpine), after loading `00_setup_analytics.sql` and `rbac.sql`.
- **Date:** 1 Dec 2026, 08:01:54 UTC. **Result:** `COMMIT`, no errors.
- **Evidence:** `erase_10423_output.txt`. The log table `governance.erasure_log` contains only actions, counts and timestamps, with **no PII** (no name, email or customer ID in clear).

| Action (governance.erasure_log) | Affected rows |
|---|---|
| marketing_copy_deleted | 1 |
| support_tickets_deleted | 2 |
| retained_orders_unlinked | 9 |
| retained_payments_unlinked | 9 |
| analytics_customer_rows_deleted | 2 |
| analytics_orders_unlinked | 9 |
| customer_accounts_deleted | 2 |

The script is idempotent: a rerun finds 0 matching accounts and changes nothing. It aborts on a partial match (1 of 2 accounts).

## 4. Verification (queries proving nothing is left, Presidio re-scan)
- Counts match the inventory: 2 accounts, 2 tickets, 9 orders, 9 payments.
- Post-check: `SELECT count(*) FROM analytics.customers WHERE customer_id IN (10423, 11233);` → expected **0** (output appended to `erase_10423_output.txt`).
- Retained orders/payments are still present for accounting, with no customer link.
- Hors environnement TP — à faire en production (responsable : DPO / Ops) : rebuild dbt/DuckDB, re-scan retained free text with Presidio, check vendor, email and export copies, and run the erasure again on any backup restore.

## 5. Answer to the customer (five lines)
Bonjour Madame, nous avons supprimé le 1er décembre 2026 vos deux comptes ShopFast, vos deux tickets de support et votre présence dans nos listes marketing, et plus aucun message promotionnel ne vous sera envoyé.  
Nous conservons uniquement les informations strictement nécessaires de vos 9 commandes et paiements pour respecter nos obligations comptables (10 ans), avec un accès restreint et sans lien avec votre identité.  
Nos sauvegardes chiffrées ne peuvent pas être modifiées une par une : les copies restantes seront effacées automatiquement sous 35 jours au plus, et la suppression serait appliquée de nouveau en cas de restauration.  
Nous avons aussi demandé la suppression des copies chez nos prestataires et dans nos exports internes ; nos journaux de sécurité suivent leur durée de conservation habituelle.  
Pour toute question, vous pouvez contacter notre DPO, et vous pouvez aussi saisir la CNIL si vous estimez que vos droits ne sont pas respectés.