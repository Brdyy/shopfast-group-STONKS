# ShopFast — Data Retention Policy

**Version:** 1.0 · **Owner:** ShopFast Privacy Lead · **Approved by DPO on:** approval pending · **Review:** every 12 months

## 1. Purpose and scope
This policy implements GDPR storage limitation (Article 5(1)(e)) across ShopFast production, analytics, support, marketing exports, local files and backups. It applies to identifiable and pseudonymised data; pseudonymisation is not anonymisation. Periods below are proposed operational rules and must be validated against applicable French/EU tax, accounting, consumer and limitation requirements before adoption.

## 2. Retention schedule
| Data category | Example tables | Retention period | Starts from | Legal or business reason | Action at the end (delete / anonymise / archive) |
|---|---|---|---|---|---|
| Customer account | raw.customers | Account lifetime; erase promptly after verified request unless a specific legal hold/obligation applies | Account closure or valid erasure request | Contract performance; minimisation | Delete account/contact/profile; retain only segregated required transaction records |
| Orders & invoices | raw.orders, raw.payments | 10 years for invoices/accounting records (as stated in course case); retain only legally required fields | Close of relevant accounting period / invoice date | Legal obligation; limitation of claims | Restrict/archive invoices and necessary order evidence; delete non-required identifiers; anonymise when period expires |
| Support tickets | raw.support_tickets | 24 months after ticket closure, unless active dispute/claim | Ticket closure | Support contract/legitimate interest for service and claims, subject to balancing | Delete or anonymise free text and identity links |
| Marketing lists | raw.marketing_campaign_export | Until consent withdrawal, objection, or 24 months of inactivity, whichever comes first | Withdrawal/objection or last meaningful engagement | Consent (Art. 6(1)(a)); direct-marketing rules | Immediately suppress from active campaigns, erase list entry; keep minimal suppression token only if necessary to respect opt-out |
| Analytics aggregates | analytics.*, marts, dbt/DuckDB outputs | Identifiable/pseudonymised features: 13 months; truly anonymous aggregates may be retained | Feature/aggregate creation | Defined analytics purpose and minimisation | Delete customer-level rows; retain only aggregates with groups >=5 and re-identification risk assessment |
| Logs & backups | access/audit logs, database backups, laptop exports | Security logs 12 months; rolling encrypted backups 35 days | Log event / backup creation | Security/accountability; resilience | Auto-expire; access-restrict; deletion requests propagate on restore before service use; no indefinite archival |

## 3. Legal hold
Only the DPO with Legal may approve a hold, limited to necessary records and a documented case, scope, legal basis, owner and expiry/review date. Record it in a restricted legal-hold register; suspend only affected deletion jobs. Review at least quarterly and release promptly when the necessity ends. A hold does not permit marketing use.

## 4. Roles (RACI)
- **Responsible (R):** Data custodian/DBA executes approved purge and verifies counts; system owners remove downstream copies.
- **Accountable (A):** Data owner approves purpose and retention schedule; DPO/Legal approves exceptions and legal holds.
- **Consulted (C):** Data steward maintains inventory/lineage; Security advises on logs and backups.
- **Informed (I):** relevant business owners and requester receive completion/limitation updates.

## 5. Evidence
Keep an access-controlled, non-PII purge/erasure audit record (request reference, timestamp, table/action/count, operator, verification status). Retain SQL/job versions and verification evidence. Never put names, emails, addresses, ticket text or raw IDs in the audit log; use a keyed token or request reference. Review purge exceptions and backup expiry monthly.
