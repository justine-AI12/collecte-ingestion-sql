-- TP1 : création de la table staging CoinGecko
-- À exécuter avec la connexion staging

CREATE TABLE coingecko_raw (
    id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    source VARCHAR2(100) NOT NULL,
    endpoint VARCHAR2(500) NOT NULL,
    external_id VARCHAR2(200) NOT NULL,
    ingested_at TIMESTAMP WITH TIME ZONE
        DEFAULT SYSTIMESTAMP NOT NULL,
    run_id VARCHAR2(100) NOT NULL,
    payload JSON NOT NULL,
    payload_hash VARCHAR2(64) NOT NULL,

    CONSTRAINT uq_coingecko_raw
        UNIQUE (source, external_id, payload_hash)
);