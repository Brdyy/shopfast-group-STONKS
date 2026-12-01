Nous pouvons publier `amount_cents` comme champ optionnel en version 1.1.0, sans modifier le sens de `amount` (EUR).
L’équipe productrice fournira les deux champs pendant la période de transition et documentera les contrôles d’unité.
Les consommateurs migreront vers `amount_cents`, valideront leurs traitements et confirmeront leur bascule au producteur.
Après confirmation des consommateurs, `amount` sera marqué déprécié et une date de retrait sera convenue et annoncée.
À cette date convenue, une version majeure 2.0.0 supprimera `amount` ; les consommateurs non migrés ne seront plus compatibles.
