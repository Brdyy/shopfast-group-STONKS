# CTP4 — Bradly (Privacy & contrôle d’accès)

## Vérification sous Windows / PowerShell

Depuis la racine du dépôt (adaptez le chemin au dossier cloné) :

```powershell
cd .\ctp\ctp4\bradly\shopfast-kit
docker compose up -d
python -m pip install -r requirements.txt
```

Dans une deuxième fenêtre PowerShell, depuis `ctp\ctp4\bradly` (au besoin, fermez puis rouvrez la connexion si les vues/grants viennent d’être appliqués) :

```powershell
Get-Content .\00_setup_analytics.sql | docker exec -i shopfast-db psql -U shopfast_admin -d shopfast
Get-Content .\rbac.sql | docker exec -i shopfast-db psql -U shopfast_admin -d shopfast
 $ env:TARGET_EMAIL = Read-Host "Adresse fournie hors du dépôt"
Get-Content .\erase_10423.sql | docker exec -i shopfast-db psql -U shopfast_admin -d shopfast -v "target_email= $ env:TARGET_EMAIL"
python .\test_access.py
```

Pour Presidio, depuis `ctp\ctp4\bradly` (les chemins par défaut du script trouvent le CSV embarqué) :

```powershell
python .\presidio_scan.py
```

Le script produit `support_tickets_redacted.csv` et `pii_findings.csv`. Pour k-anonymity, définissez d’abord une clé secrète locale non versionnée :

```powershell
$env:SHOPFAST_HMAC_KEY = "une-cle-secrete-locale-a-remplacer"
python .\pseudo_kanon.py
Remove-Item Env:SHOPFAST_HMAC_KEY
```

Après vérification des fichiers, depuis la racine du dépôt :

```powershell
git add .\ctp\ctp4\bradly
git commit -m "Submit CTP4 privacy and access controls"
git push
```

**Attention :** les identifiants PostgreSQL du kit et la clé HMAC sont destinés à l’exercice local seulement. Ne commitez pas une vraie clé. Exécuter `erase_10423.sql` uniquement sur une base d’exercice réinitialisable, après validation juridique des durées de conservation. Le SQL d’effacement a été exécuté avec COMMIT le 2026-12-01 08:01:54 UTC (voir erase_10423_output.txt). Note : une version précédente (commit b7b5fca) contenait l’e-mail de la cliente ; il a été retiré au commit suivant.