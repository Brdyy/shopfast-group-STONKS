#!/usr/bin/env python3
"""Scan and redact ShopFast ticket free text locally with Presidio.
Usage: python presidio_scan.py [input.csv] [output.csv]
Requires presidio-analyzer, presidio-anonymizer, spaCy and en_core_web_sm.
"""
from pathlib import Path
import re
import sys
import pandas as pd
from presidio_analyzer import AnalyzerEngine
from presidio_analyzer.nlp_engine import NlpEngineProvider
from presidio_analyzer.predefined_recognizers import PhoneRecognizer
from presidio_anonymizer import AnonymizerEngine
from presidio_anonymizer.entities import OperatorConfig

HERE = Path(__file__).resolve().parent
DEFAULT_INPUT = HERE / "shopfast-kit" / "data" / "support_tickets.csv"
source = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else DEFAULT_INPUT
output = Path(sys.argv[2]).resolve() if len(sys.argv) > 2 else HERE / "support_tickets_redacted.csv"
findings_path = output.with_name("pii_findings.csv")
nlp = NlpEngineProvider(nlp_configuration={"nlp_engine_name": "spacy", "models": [{"lang_code": "en", "model_name": "en_core_web_sm"}]}).create_engine()
analyzer = AnalyzerEngine(nlp_engine=nlp, supported_languages=["en"])
# Include ShopFast's French, Belgian and Spanish ticket phone formats.
analyzer.registry.add_recognizer(PhoneRecognizer(supported_regions=["FR", "BE", "ES"]))
anonymizer = AnonymizerEngine()
df = pd.read_csv(source, dtype=str).fillna("")
# Do not carry the direct customer key into the redacted analysis export.
if "customer_id" in df.columns:
    df = df.drop(columns=["customer_id"])
# DATE_TIME deliberately excluded: the supplied data generates many false positives on order refs.
# Keep entities whose false-negative cost is material; review LOCATION/PERSON output before sharing.
entities = ["PERSON", "EMAIL_ADDRESS", "PHONE_NUMBER", "IBAN_CODE", "CREDIT_CARD", "LOCATION"]
rows=[]
for idx, row in df.iterrows():
    for col in ("message", "agent_notes"):
        text = row[col]
        results = analyzer.analyze(text=text, language="en", entities=entities, score_threshold=0.4)
        for r in results:
            rows.append({"ticket_id": row.get("ticket_id", ""), "column": col, "entity": r.entity_type,
                         "text": text[r.start:r.end], "score": round(r.score, 2)})
        redacted = anonymizer.anonymize(
            text=text, analyzer_results=results,
            operators={"DEFAULT": OperatorConfig("replace", {"new_value": "<REDACTED>"})}
        ).text if results else text
        # A targeted contextual rule catches explicit birth dates while avoiding broad DATE_TIME noise.
        redacted = re.sub(r"(?i)(\b(?:born|birth(?:\s+date)?|date of birth)\s*[:=]?\s*)\d{4}-\d{2}-\d{2}", r"\1<REDACTED>", redacted)
        df.at[idx, col] = redacted
pd.DataFrame(rows, columns=["ticket_id", "column", "entity", "text", "score"]).to_csv(findings_path, index=False)
df.to_csv(output, index=False)
print(f"Tickets: {len(df)}; detections: {len(rows)}")
if rows:
    print(pd.DataFrame(rows).groupby(["column", "entity"]).size().to_string())
print(f"Findings: {findings_path}; redacted output: {output}")
