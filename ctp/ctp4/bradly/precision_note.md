@"
# Presidio precision check (20 findings per entity)

1. **DATE_TIME**: 5/20 (25 %) are real PII (dates of birth); the other 15 are order IDs or phone, IBAN or card fragments. With 601 noisy alerts, DATE_TIME is excluded from automatic redaction: DOBs are handled by a contextual rule plus manual review.
2. **PERSON**: 18/20 (90 %) are real names or first names; 2/20 are address fragments (street label, postal code or city). PERSON is kept, with review of ambiguous cases.
3. **Recall**: these figures measure precision, not recall. Presidio missed Belgian phone numbers (+32), some +33 numbers and first names in signatures ("Thanks, <name>"). A second regex pass (``redact_fix.py``, 50 cells corrected) removed them, then a regex re-scan found 0 remaining cases.

| # | DATE_TIME | PERSON |
|---:|---|---|
| 1 | PII (DOB) | PII (name) |
| 2 | No (phone fragment) | PII (name) |
| 3 | No (phone fragment) | PII (name) |
| 4 | No (order ID) | PII (first name) |
| 5 | No (order ID) | PII (name) |
| 6 | No (IBAN fragment) | PII (name) |
| 7 | No (card fragment) | PII (first name) |
| 8 | No (order ID) | PII (name) |
| 9 | PII (DOB) | PII (first name) |
| 10 | No (order ID) | PII (name) |
| 11 | PII (DOB) | PII (first name) |
| 12 | No (order ID) | PII (name) |
| 13 | No (order ID) | PII (first name) |
| 14 | No (IBAN fragment) | PII (name) |
| 15 | PII (DOB) | PII (name) |
| 16 | No (order ID) | PII (first name) |
| 17 | No (phone fragment) | No (street label) |
| 18 | PII (DOB) | No (postal/city fragment) |
| 19 | No (order ID) | PII (first name) |
| 20 | No (order ID) | PII (name) |
| **Total** | **5/20 PII** | **18/20 PII** |
"@ | Set-Content -Encoding UTF8 ctp\ctp4\bradly\precision_note.md