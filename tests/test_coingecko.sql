SELECT COUNT(*) FROM coingecko_raw;

SELECT id,
       source,
       external_id,
       ingested_at,
       run_id
FROM coingecko_raw
FETCH FIRST 10 ROWS ONLY;

SELECT COUNT(*) AS total_lignes
FROM coingecko_raw;

SELECT run_id,
       COUNT(*) AS nb_insertions
FROM coingecko_raw
GROUP BY run_id
ORDER BY run_id;

-- Vérifier l'absence de doublons
SELECT source,
       external_id,
       payload_hash,
       COUNT(*) AS occurrences
FROM coingecko_raw
GROUP BY source, external_id, payload_hash
HAVING COUNT(*) > 1;

-- Lire des informations à l'interieur du json
SELECT external_id,
       JSON_VALUE(payload, '$.name') AS nom,
       JSON_VALUE(payload, '$.current_price'
                  RETURNING NUMBER) AS prix_eur,
       ingested_at
FROM coingecko_raw
WHERE external_id = 'bitcoin'
ORDER BY ingested_at;

--Vérifier l'integrite des données, lors d'une panne réseau
SELECT COUNT(*) AS total_lignes
FROM coingecko_raw;