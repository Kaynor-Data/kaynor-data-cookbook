-- =============================================================
-- Créer un compte en lecture seule (SELECT only)
-- SGBD : PostgreSQL
-- À adapter : ma_base, lecteur, mot de passe, noms de schémas, 
-- =============================================================


CREATE ROLE lecteur WITH LOGIN PASSWORD 'CHANGE_MOI';
GRANT CONNECT ON DATABASE ma_base TO lecteur;



-- ============================================================
-- CAS 0 : UN SEUL SCHÉMA (exemple : mon_schema)
-- ============================================================
GRANT USAGE ON SCHEMA mon_schema TO lecteur;
GRANT SELECT ON ALL TABLES IN SCHEMA mon_schema TO lecteur;
ALTER DEFAULT PRIVILEGES IN SCHEMA mon_schema
  GRANT SELECT ON TABLES TO lecteur;



-- ============================================================
-- CAS 1 : UN SEUL SCHÉMA (exemple : public)
-- ============================================================
GRANT USAGE ON SCHEMA public TO lecteur;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO lecteur;
ALTER DEFAULT PRIVILEGES IN SCHEMA public
  GRANT SELECT ON TABLES TO lecteur;



-- ============================================================
-- CAS 2 : PLUSIEURS SCHÉMAS (ex : raw, staging, mart)
-- ============================================================



-- Option A : à la main (on répète le bloc pour chaque schéma)


-- Schéma 1 : raw
GRANT USAGE ON SCHEMA raw TO lecteur;
GRANT SELECT ON ALL TABLES IN SCHEMA raw TO lecteur;
ALTER DEFAULT PRIVILEGES IN SCHEMA raw
  GRANT SELECT ON TABLES TO lecteur;

-- Schéma 2 : staging
GRANT USAGE ON SCHEMA staging TO lecteur;
GRANT SELECT ON ALL TABLES IN SCHEMA staging TO lecteur;
ALTER DEFAULT PRIVILEGES IN SCHEMA staging
  GRANT SELECT ON TABLES TO lecteur;

-- Schéma 3 : mart
GRANT USAGE ON SCHEMA mart TO lecteur;
GRANT SELECT ON ALL TABLES IN SCHEMA mart TO lecteur;
ALTER DEFAULT PRIVILEGES IN SCHEMA mart
  GRANT SELECT ON TABLES TO lecteur;



-- Option B : avec une boucle (pratique quand il y en a beaucoup)

-- Il suffit de modifier la liste dans ARRAY[...] : pour le test 0 : lecteur 

DO $$
DECLARE
  s text;
BEGIN
  FOREACH s IN ARRAY ARRAY['raw', 'staging', 'mart'] LOOP
    EXECUTE format('GRANT USAGE ON SCHEMA %I TO lecteur', s);
    EXECUTE format('GRANT SELECT ON ALL TABLES IN SCHEMA %I TO lecteur', s);
    EXECUTE format('ALTER DEFAULT PRIVILEGES IN SCHEMA %I GRANT SELECT ON TABLES TO lecteur', s);
  END LOOP;
END $$;



-- ============================================================
-- CAS 3 : TOUS LES SCHÉMAS D'UN COUP (PostgreSQL 14+)
-- ============================================================
GRANT pg_read_all_data TO lecteur;



-- ============================================================
-- Si les tables sont créées par un AUTRE user (ex : airflow_user)
-- ============================================================
ALTER DEFAULT PRIVILEGES FOR ROLE airflow_user IN SCHEMA raw
  GRANT SELECT ON TABLES TO lecteur;


-- ============================================================
-- VÉRIFICATIONS
-- ============================================================

-- Le compte voit-il le schéma ?
SELECT has_schema_privilege('lecteur', 'raw', 'USAGE');

-- Quels droits sur quelles tables ?
SELECT table_schema, table_name, privilege_type
FROM information_schema.role_table_grants
WHERE grantee = 'lecteur'
ORDER BY table_schema, table_name;

-- Test avec le compte lecteur (connexion séparée dans DBeaver)
-- SELECT * FROM raw.ma_table LIMIT 10;   -- doit marcher
-- DELETE FROM raw.ma_table;              -- doit échouer


-- ============================================================
-- NETTOYAGE (supprimer le compte)
-- ============================================================
-- REVOKE ALL ON ALL TABLES IN SCHEMA raw FROM lecteur;
-- REVOKE USAGE ON SCHEMA raw FROM lecteur;
-- ALTER DEFAULT PRIVILEGES IN SCHEMA raw REVOKE SELECT ON TABLES FROM lecteur;
-- REVOKE CONNECT ON DATABASE ma_base FROM lecteur;
-- DROP ROLE lecteur;

-- Test : doit marcher
-- SELECT * FROM mon_schema.ma_table LIMIT 10;
-- Test : doit échouer (permission denied)
-- DELETE FROM mon_schema.ma_table;