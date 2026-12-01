# ShopFast — Politique de qualité des données

**Version 1.0 · Propriétaire : Data Council · Approbation à formaliser · Revue annuelle**

## Objet et périmètre
L’incident des paiements en centimes plutôt qu’en euros a montré qu’une donnée lisible peut rester sémantiquement fausse. ShopFast impose donc des contrôles avant usage et une réaction traçable aux anomalies. Année 1 : données Gold et sources critiques qui les alimentent (notamment paiements) ; Silver est inclus si une sortie Gold en dépend.

## Principes
1. Chaque jeu Gold a un Data Owner qui approuve sens, seuils et risque.
2. Unités, formats, clés, valeurs autorisées et usages sont explicités dans les contrats et métadonnées.
3. Les données critiques sont testées avant diffusion ; une anomalie critique n’est jamais publiée silencieusement.
4. Les usages respectent classification, minimisation, accès et conservation.
5. Exceptions, incidents et améliorations ont un responsable, une échéance et une preuve.

## Standards minimums
| Dimension | Seuil |
|---|---|
| Complétude | ≥99 % des champs obligatoires par livraison ; clés primaires renseignées à 100 %. |
| Unicité | 100 % des clés primaires uniques et non nulles. |
| Validité | 100 % conformes schéma, unité et enums ; paiements : `0 < amount ≤ 2 000 EUR`, moyenne `50–500 EUR`. |
| Fraîcheur | ≥95 % des livraisons Gold quotidiennes avant 06:00 Europe/Paris ; retard ≤24 h. |

## RACI
| Activité | Owner | Steward | Custodian | Data Council |
|---|---|---|---|---|
| Définir sens, seuils, exceptions | A | R | C | I |
| Métadonnées, règles, scorecard | A | R | C | I |
| Contrôles, alertes, quarantaine | I | C | A/R | I |
| Résoudre et suivre un incident | A | R | R | I |
| Arbitrer risque majeur | R | C | C | A |

**A** redevable · **R** réalise · **C** consulté · **I** informé.

## Incidents et procédures
Appliquer la sévérité CTP2 (`compte_rendu.md`, §5) : critique = bloquer et alerter Owner/Custodian ; élevé = quarantaine et notification Steward ; moyen = corriger avec journal ; faible = suivre au scorecard. Le Steward suit cause, action et échéance jusqu’à clôture ; le Custodian conserve une preuve sans PII. Procédures : `payments.yaml`, suites CTP2 GX, `rbac.sql`, `test_access.py`, `retention_policy.md` et `erasure_runbook.md`. Toute dérogation requiert accord documenté de l’Owner, périmètre et expiration ; risque majeur soumis au Data Council.
