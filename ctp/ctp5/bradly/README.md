# CTP5 — Bradly

Les deux snapshots de scorecard sont ceux du starter (W43 et W48). Le contrat utilise `datacontract-cli` avec le backend DuckDB pour les CSV locaux. Vérification prévue avec Python 3.12 :

```powershell
py -3.12 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install "datacontract-cli[duckdb]"
Set-Location .\ctp5_bradly
 datacontract lint .\payments.yaml
 datacontract test --server history .\payments.yaml
 if ($LASTEXITCODE -ne 0) { throw "Le test history a échoué" }
 datacontract test --server batch_2 .\payments.yaml
 if ($LASTEXITCODE -eq 0) { throw "Le lot centimes devait échouer" }
 Get-Content .\lint_output.txt | Select-Object -First 8
 Get-Content .\test_history_output.txt | Select-Object -First 12
 Get-Content .\test_batch2_output.txt | Select-Object -Last 18
```

Les fichiers de données sont dans `test_data/`. La copie `test_data/payments.csv` provient de `shopfast-kit/data/payments.csv`; `payments_batch_2.csv` du starter CTP5. Relancer les commandes depuis le dossier contenant `payments.yaml` permet de retrouver les chemins relatifs du contrat. Les fichiers `*_output.txt` ci-joints sont les sorties exécutées ici avec datacontract-cli 1.2.11, pas des sorties supposées. Python 3.12 n’était pas l’interpréteur de ce sandbox (Python 3.13.18) ; les commandes de reproduction sous 3.12 sont indiquées ci-dessus.
