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

## TP1 — Création du squelette SQL pour CoinGecko

### Objectif

Créer une nouvelle table dans le schéma `staging` afin de conserver les données brutes provenant de l'API CoinGecko, tout en respectant les principes de traçabilité, d'idempotence et de séparation des schémas.

### Migration SQL

Fichier : `sql/002_init_coingecko.sql`

Cette migration crée la table `staging.coingecko_raw`. Elle doit être exécutée avec la connexion Oracle staging.

Les migrations précédentes sont conservées sans modification.

### Structure de la table

| Colonne | Type | Description |
|---|---|---|
| id | NUMBER IDENTITY | Identifiant technique et clé primaire |
| source | VARCHAR2(100) | Nom de la source |
| endpoint | VARCHAR2(500) | URL de collecte |
| external_id | VARCHAR2(200) | Identifiant CoinGecko |
| ingested_at | TIMESTAMP WITH TIME ZONE | Date d'ingestion |
| run_id | VARCHAR2(100) | Identifiant de l'exécution |
| payload | JSON | Objet JSON brut |
| payload_hash | VARCHAR2(64) | Empreinte SHA-256 |

La contrainte d'unicité repose sur les trois colonnes suivantes :

```sql
UNIQUE (source, external_id, payload_hash)
```

Elle empêche l'insertion répétée d'un contenu identique pour une même cryptomonnaie, tout en permettant de conserver ses différents états.

### Vérification des frontières des schémas

Tests réalisés avant l'ingestion :

| Connexion | Résultat obtenu |
|---|---|
| staging | 0 ligne |
| admin | 0 ligne |
| integration | ORA-00942 |

Ces résultats confirment que le schéma integration ne dispose pas d'un accès direct à la nouvelle table staging.

### Vérification après ingestion

Nombre total de lignes :

```sql
SELECT COUNT(*) AS total_lignes
FROM coingecko_raw;
```

Résultat : 300 lignes.

Nombre d'insertions par exécution :

```sql
SELECT run_id, COUNT(*) AS nb_insertions
FROM coingecko_raw
GROUP BY run_id
ORDER BY run_id;
```

Résultat : trois exécutions ayant chacune inséré 100 lignes.

Vérification de l'absence de doublons :

```sql
SELECT source, external_id, payload_hash,
       COUNT(*) AS occurrences
FROM coingecko_raw
GROUP BY source, external_id, payload_hash
HAVING COUNT(*) > 1;
```

Résultat : aucune ligne.

Extraction d'informations depuis le JSON :

```sql
SELECT external_id,
       JSON_VALUE(payload, '$.name') AS nom,
       JSON_VALUE(payload, '$.current_price'
                  RETURNING NUMBER) AS prix_eur,
       ingested_at
FROM coingecko_raw
WHERE external_id = 'bitcoin'
ORDER BY ingested_at;
```

Lors des premiers tests, deux états du Bitcoin ont été observés le 3 décembre 2026 :

| Heure UTC | Prix EUR |
|---|---:|
| 11:46:45 | 48 830 |
| 11:50:55 | 48 699 |

Ces résultats démontrent la conservation de différents états d'une même cryptomonnaie.

### Conclusion

Le squelette SQL permet le stockage des données brutes, leur historisation, la prévention des doublons et le respect des frontières entre les schémas Oracle.

### Dépôt Python associé

https://github.com/justine-AI12/collecte-ingestion-python

Branche de livraison : `tp-1`.



\## Évolution du projet



Ce dépôt sera progressivement enrichi au fil des travaux pratiques du module. Les évolutions de la structure seront enregistrées dans de nouveaux fichiers SQL numérotés.



\## Dépôt associé



`collecte-ingestion-python` : scripts Python de collecte et d'ingestion des données dans Oracle.

