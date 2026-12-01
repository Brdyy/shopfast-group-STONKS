import csv, re

PATH = "ctp/ctp4/bradly/support_tickets_redacted.csv"
R = "<REDACTED>"

patterns = [
    re.compile(r"\+\d{2,3}(?:[ .-]?\d){7,12}"),                  # téléphones internationaux
    re.compile(r"\b0\d(?:[ .-]?\d{2}){4}\b"),                     # téléphones FR 0X XX XX XX XX
    re.compile(r"\b[A-Z]{2}\d{2}(?: ?[A-Z0-9]{4}){2,7}(?: ?[A-Z0-9]{1,3})?\b"),  # IBAN
    re.compile(r"[\w.+-]+@[\w-]+\.[\w.]+"),                       # e-mails
]
# prénom/nom après une formule de signature
signature = re.compile(
    r"((?:Thanks|Thank you|Regards|Best|Cheers|Merci|Cordialement),\s*)"
    r"(?!<REDACTED>)[A-ZÀ-Ý][\w'’-]+(?:\s[A-ZÀ-Ý][\w'’-]+)?")

def clean(text):
    for p in patterns:
        text = p.sub(R, text)
    return signature.sub(r"\1" + R, text)

with open(PATH, encoding="utf-8-sig", newline="") as f:
    rows = list(csv.DictReader(f))
    fields = list(rows[0].keys())

changed = 0
for row in rows:
    for col in ("message", "agent_notes"):
        if col in row and row[col]:
            new = clean(row[col])
            if new != row[col]:
                row[col] = new
                changed += 1

with open(PATH, "w", encoding="utf-8", newline="") as f:
    w = csv.DictWriter(f, fieldnames=fields)
    w.writeheader()
    w.writerows(rows)

print(f"Cellules corrigées : {changed}")