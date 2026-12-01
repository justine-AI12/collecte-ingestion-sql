\# Collecte et ingestion de données — SQL



\## Présentation du projet



Ce dépôt s'inscrit dans le cadre du module Collecte et ingestion de données du Master 1 Data Engineering.



Il centralise les scripts SQL nécessaires à la création, à la structuration et à l'évolution d'une base de données Oracle destinée à accueillir des données provenant de différentes sources.



Le projet adopte une approche professionnelle en séparant les migrations SQL des scripts Python d'ingestion.



\## Environnement technique



\- Oracle Database Free

\- Docker Desktop

\- Oracle SQL Developer

\- Git et GitHub

\- Git Bash



\## Architecture des données



La base de données est organisée en trois schémas :



| Schéma | Responsabilité |

|---|---|

| staging | Stockage des données brutes |

| integration | Nettoyage, typage et transformation des données |

| mart | Préparation des données pour les usages métier |



\## Structure du dépôt



```text

collecte-ingestion-sql/

├── sql/

│   ├── 000\_create\_schemas.sql

│   └── 001\_init\_staging.sql

└── README.md

```



\## Installation et exécution



Les scripts doivent être exécutés dans l'ordre suivant sur une nouvelle base :



1\. `000\_create\_schemas.sql` : création des trois schémas et attribution des privilèges depuis la connexion administrateur.

2\. `001\_init\_staging.sql` : création de la table `meteo\_raw` depuis la connexion staging.



Les scripts sont exécutés avec Oracle SQL Developer en utilisant la touche F5.



\## Table meteo\_raw



Cette table permet de stocker les réponses brutes de l'API Open-Meteo.



| Colonne | Description |

|---|---|

| id | Identifiant technique |

| source | Nom de la source |

| endpoint | URL de l'API |

| ingested\_at | Date et heure d'ingestion |

| run\_id | Identifiant de l'exécution |

| payload | Réponse brute au format JSON |

| payload\_hash | Empreinte SHA-256 du contenu |



La contrainte d'unicité sur les colonnes `source` et `payload\_hash` permet d'empêcher l'insertion de doublons exacts.



\## Sécurité et bonnes pratiques



\- Aucun mot de passe réel enregistré dans le dépôt.

\- Utilisation de variables de substitution SQL pour les mots de passe.

\- Séparation des responsabilités entre SQL et Python.

\- Versionnement des migrations SQL.

\- Conservation des données brutes et de leur traçabilité.

\- Respect du principe d'idempotence lors de l'ingestion.



\## Évolution du projet



Ce dépôt sera progressivement enrichi au fil des travaux pratiques du module. Les évolutions de la structure seront enregistrées dans de nouveaux fichiers SQL numérotés.



\## Dépôt associé



`collecte-ingestion-python` : scripts Python de collecte et d'ingestion des données dans Oracle.

