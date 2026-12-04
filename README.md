# Collecte et ingestion de données — SQL

## 1. Présentation du projet

Ce dépôt s'inscrit dans le cadre du module Collecte et ingestion de données du Master 1 Data Engineering.

Il centralise les scripts SQL nécessaires à la création, à la structuration et à l'évolution d'une base de données Oracle destinée à accueillir des données provenant de différentes sources.

Le projet adopte une approche professionnelle en séparant les migrations SQL des scripts Python d'ingestion.

## 2. Environnement technique

- Oracle Database Free
- Docker Desktop
- Oracle SQL Developer
- Git et GitHub
- Git Bash

## 3. Architecture des données

La base de données est organisée en trois schémas :

| Schéma | Responsabilité |
|---|---|
| staging | Stockage des données brutes |
| integration | Nettoyage, typage et transformation des données |
| mart | Préparation des données pour les usages métier |

## 4. Structure du dépôt

```text
m1-db-justine-douanla/
├── migrations/
│   ├── 000_create_schemas.sql
│   ├── 001_init_staging.sql
│   └── 002_init_coingecko.sql
├── tests/
│   └── test_coingecko.sql
├── .gitignore
└── README.md
```

Le dossier `migrations/` contient les scripts de création et d'évolution de la structure de la base de données.

Le dossier `tests/` contient les requêtes SQL permettant de vérifier les résultats des ingestions.

## 5. Installation et exécution des migrations

### Prérequis

- Docker Desktop installé et démarré.
- Oracle Database Free disponible.
- Oracle SQL Developer configuré.
- Connexions administrateur, staging, integration et mart configurées avec les identifiants appropriés, après création des schémas pour les trois dernières.

Démarrer le conteneur Oracle existant :

```bash
docker start oracle-free
```

### Ordre d'application des migrations

Sur une nouvelle base de données, les migrations doivent être exécutées dans l'ordre suivant :

| Version | Migration | Connexion |
|---|---|---|
| 000 | `migrations/000_create_schemas.sql` | Administrateur |
| 001 | `migrations/001_init_staging.sql` | Staging |
| 002 | `migrations/002_init_coingecko.sql` | Staging |

Les scripts sont exécutés avec Oracle SQL Developer en utilisant la touche F5.

La migration 000 crée les trois schémas et attribue les privilèges nécessaires.

La migration 001 crée la table `staging.meteo_raw`.

La migration 002 crée la table `staging.coingecko_raw`.

Une migration déjà appliquée ne doit pas être modifiée ni exécutée une seconde fois. Toute évolution de la structure doit faire l'objet d'une nouvelle migration numérotée.

## 6. Table meteo_raw — Open-Meteo

Cette table permet de stocker les réponses brutes de l'API Open-Meteo.

| Colonne | Description |
|---|---|
| id | Identifiant technique et clé primaire |
| source | Nom de la source |
| endpoint | URL de l'API |
| ingested_at | Date et heure d'ingestion |
| run_id | Identifiant de l'exécution |
| payload | Réponse brute au format JSON |
| payload_hash | Empreinte SHA-256 du contenu |

La contrainte d'unicité sur les colonnes `source` et `payload_hash` permet d'empêcher l'insertion de doublons exacts.

```sql
UNIQUE (source, payload_hash)
```

## 7. TP1 — Création du squelette SQL pour CoinGecko

### 7.1. Objectif

Créer une nouvelle table dans le schéma `staging` afin de conserver les données brutes provenant de l'API CoinGecko, tout en respectant les principes de traçabilité, d'idempotence et de séparation des schémas.

### 7.2. Migration SQL

Fichier : `migrations/002_init_coingecko.sql`

Cette migration crée la table `staging.coingecko_raw`. Elle doit être exécutée avec la connexion Oracle staging.

Les migrations précédentes sont conservées sans modification de leur contenu.

### 7.3. Structure de la table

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

### 7.4. Vérification des frontières des schémas

Les tests suivants ont été réalisés avant l'ingestion des données.

**Connexion staging :**

```sql
SELECT COUNT(*)
FROM coingecko_raw;
```

**Connexion administrateur :**

```sql
SELECT COUNT(*)
FROM staging.coingecko_raw;
```

**Connexion integration :**

```sql
SELECT COUNT(*)
FROM staging.coingecko_raw;
```

Résultats obtenus :

| Connexion | Résultat obtenu | Statut |
|---|---|---|
| staging | 0 ligne | Validé |
| admin | 0 ligne | Validé |
| integration | ORA-00942 | Validé |

Ces résultats confirment que le schéma integration ne dispose pas d'un accès direct à la nouvelle table staging.

### 7.5. Requêtes de vérification après ingestion

Les requêtes de vérification sont regroupées dans le fichier :

`tests/test_coingecko.sql`

Elles doivent être exécutées avec la connexion staging, après le lancement du pipeline Python CoinGecko.

#### Nombre total de lignes

```sql
SELECT COUNT(*) AS total_lignes
FROM coingecko_raw;
```

Résultat obtenu : **300 lignes**.

#### Nombre d'insertions par exécution

```sql
SELECT run_id,
       COUNT(*) AS nb_insertions
FROM coingecko_raw
GROUP BY run_id
ORDER BY run_id;
```

Résultat obtenu : trois exécutions ayant chacune inséré 100 lignes.

| Run ID | Insertions |
|---|---:|
| 20261203T114644Z_c136ad26e93742f49e1c990eaa834545 | 100 |
| 20261203T115055Z_800038d8d401468d8301e86b81bf0688 | 100 |
| 20261203T120453Z_a1c0b5a2c59447b8b3108340c8d216ed | 100 |

#### Vérification de l'absence de doublons

```sql
SELECT source,
       external_id,
       payload_hash,
       COUNT(*) AS occurrences
FROM coingecko_raw
GROUP BY source, external_id, payload_hash
HAVING COUNT(*) > 1;
```

Résultat obtenu : aucune ligne.

La contrainte d'unicité composite est respectée.

#### Extraction d'informations depuis le JSON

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

Ces résultats démontrent la conservation de différents états d'une même cryptomonnaie et la possibilité d'exploiter les données JSON avec Oracle.

### 7.6. Bilan des tests du TP1

Tests réalisés le 3 décembre 2026.

| Indicateur | Résultat |
|---|---:|
| Exécutions Python réussies | 5 |
| Objets collectés | 500 |
| Lignes insérées | 300 |
| Doublons ignorés | 200 |
| Doublons présents dans Oracle | 0 |
| Panne simulée | 1 |

La variation du nombre de lignes entre certaines exécutions s'explique par l'évolution des données retournées par CoinGecko.

Lorsque les objets collectés sont identiques à ceux déjà présents dans Oracle, aucune nouvelle ligne n'est insérée.

Le pipeline a également repris correctement son fonctionnement après une simulation de panne réseau.

### 7.7. Conclusion du TP1

Le squelette SQL permet :

- Le stockage des données brutes au format JSON.
- L'historisation des différents états des données.
- La prévention des doublons exacts.
- La traçabilité des exécutions.
- Le respect des frontières entre les schémas Oracle.

## 8. Sécurité et bonnes pratiques

- Aucun mot de passe réel ne doit être enregistré dans le dépôt.
- Utilisation de variables de substitution SQL pour les mots de passe.
- Séparation des responsabilités entre SQL et Python.
- Versionnement des migrations SQL.
- Conservation des données brutes et de leur traçabilité.
- Respect du principe d'idempotence lors de l'ingestion.
- Séparation des migrations et des requêtes de vérification.
- Conservation du contenu des migrations déjà appliquées.

## 9. Organisation Git

La branche `main` est destinée à contenir les fonctionnalités opérationnelles et relues.

Chaque nouvelle fonctionnalité ou correction doit être développée sur une branche dédiée.

### Convention de nommage des branches

| Type | Utilisation |
|---|---|
| feature/ | Nouvelle fonctionnalité |
| fix/ | Correction |
| refactor/ | Réorganisation du code |
| docs/ | Documentation |
| chore/ | Configuration et outillage |

### Convention des messages de commit

| Préfixe | Utilisation |
|---|---|
| feat: | Nouvelle fonctionnalité |
| fix: | Correction |
| refactor: | Réorganisation |
| docs: | Documentation |
| test: | Tests |
| chore: | Configuration |
| perf: | Performance |
| style: | Mise en forme |

Les nouvelles fonctionnalités doivent rejoindre `main` par une Pull Request, après vérification des tests, de la sécurité et relecture intégrale des modifications.

La fusion doit être réalisée avec l'option Create a merge commit afin de conserver l'historique des commits.

Branche de développement du TP1 : `feature/staging-coingecko-raw`.

Branche cible de livraison : `main`.

## 10. Dépôt Python associé

**m1-ingestion-justine-douanla**

https://github.com/justine-AI12/m1-ingestion-justine-douanla

Ce dépôt contient les scripts Python de collecte et d'ingestion des données dans Oracle.

Le pipeline CoinGecko nécessite l'application des migrations SQL jusqu'à la version 002 incluse.

La structure de la base de données est exclusivement gérée dans le dépôt SQL.

## 11. Évolution du projet

Ce dépôt sera progressivement enrichi au fil des travaux pratiques du module.

Les futures évolutions de la structure de la base de données seront enregistrées dans de nouveaux fichiers SQL numérotés et développées sur des branches dédiées avant leur intégration dans main.