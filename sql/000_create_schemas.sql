-- Couche staging : données brutes

CREATE USER staging IDENTIFIED BY "&staging_password"
QUOTA UNLIMITED ON users;

GRANT CREATE SESSION,
      CREATE TABLE,
      CREATE VIEW,
      CREATE SEQUENCE
TO staging;

-- Couche integration : données nettoyées et structurées

CREATE USER integration IDENTIFIED BY "&integration_password"
QUOTA UNLIMITED ON users;

GRANT CREATE SESSION,
	CREATE TABLE,	
	CREATE VIEW,
	CREATE SEQUENCE
TO integration;

-- Couche mart : données prêtes pour les usages métier

CREATE USER mart IDENTIFIED BY "&mart_password"
QUOTA UNLIMITED ON users;

GRANT CREATE SESSION,
	CREATE TABLE,	
	CREATE VIEW,
	CREATE SEQUENCE
TO mart;