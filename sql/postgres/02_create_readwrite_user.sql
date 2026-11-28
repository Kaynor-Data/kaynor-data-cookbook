-- ============================================================
-- Créer un compte en lecture + écriture (SELECT, INSERT, UPDATE, DELETE)
-- SGBD : PostgreSQL
-- À adapter : ma_base, editeur, mot de passe, noms de schémas
-- Ne donne PAS : DROP, ALTER, CREATE TABLE (réservé au propriétaire)
-- ============================================================

-- ------------------------------------------------------------
-- ÉTAPE 0 (commune) : créer le compte + droit de connexion
-- ------------------------------------------------------------
CREATE ROLE editeur WITH LOGIN PASSWORD 'CHANGE_MOI';
GRANT CONNECT ON DATABASE ma_base TO editeur;


-- ============================================================
-- CAS 1 : UN SEUL SCHÉMA
-- ============================================================
GRANT USAGE ON SCHEMA public TO editeur;

-- Droits sur les tables existantes
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO editeur;

-- Droits sur les séquences (indispensable pour les colonnes SERIAL / IDENTITY)
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO editeur;

-- Droits sur les FUTURES tables et séquences
ALTER DEFAULT PRIVILEGES IN SCHEMA public
  GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO editeur;
ALTER DEFAULT PRIVILEGES IN SCHEMA public
  GRANT USAGE, SELECT ON SEQUENCES TO editeur;


-- ============================================================
-- CAS 2 : PLUSIEURS SCHÉMAS (ex : raw, staging, mart)
-- ============================================================

-- Option A : à la main (exemple avec raw, à répéter pour staging et mart)
GRANT USAGE ON SCHEMA raw TO editeur;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA raw TO editeur;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA raw TO editeur;
ALTER DEFAULT PRIVILEGES IN SCHEMA raw
  GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO editeur;
ALTER DEFAULT PRIVILEGES IN SCHEMA raw
  GRANT USAGE, SELECT ON SEQUENCES TO editeur;

-- Option B : avec une boucle (modifie juste la liste dans ARRAY[...])
DO $$
DECLARE
  s text;
BEGIN
  FOREACH s IN ARRAY ARRAY['raw', 'staging', 'mart'] LOOP
    EXECUTE format('GRANT USAGE ON SCHEMA %I TO editeur', s);
    EXECUTE format('GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA %I TO editeur', s);
    EXECUTE format('GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA %I TO editeur', s);
    EXECUTE format('ALTER DEFAULT PRIVILEGES IN SCHEMA %I GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO editeur', s);
    EXECUTE format('ALTER DEFAULT PRIVILEGES IN SCHEMA %I GRANT USAGE, SELECT ON SEQUENCES TO editeur', s);
  END LOOP;
END $$;


-- ============================================================
-- CAS 3 : TOUS LES SCHÉMAS D'UN COUP (PostgreSQL 14+)
-- ============================================================
GRANT pg_read_all_data  TO editeur;   -- SELECT partout
GRANT pg_write_all_data TO editeur;   -- INSERT / UPDATE / DELETE partout


-- ============================================================
-- OPTIONNEL
-- ============================================================

-- Autoriser TRUNCATE (vider une table) : à donner avec précaution
-- GRANT TRUNCATE ON ALL TABLES IN SCHEMA raw TO editeur;

-- Autoriser la création de tables dans un schéma
-- GRANT CREATE ON SCHEMA staging TO editeur;

-- Si les tables sont créées par un AUTRE user (ex : airflow_user)
-- ALTER DEFAULT PRIVILEGES FOR ROLE airflow_user IN SCHEMA raw
--   GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO editeur;
-- ALTER DEFAULT PRIVILEGES FOR ROLE airflow_user IN SCHEMA raw
--   GRANT USAGE, SELECT ON SEQUENCES TO editeur;


-- ============================================================
-- VÉRIFICATIONS
-- ============================================================
SELECT table_schema, table_name, privilege_type
FROM information_schema.role_table_grants
WHERE grantee = 'editeur'
ORDER BY table_schema, table_name, privilege_type;

-- Test avec le compte editeur (connexion séparée dans DBeaver)
-- SELECT * FROM raw.ma_table LIMIT 10;                 -- doit marcher
-- INSERT INTO raw.ma_table (col) VALUES ('test');      -- doit marcher
-- UPDATE raw.ma_table SET col = 'x' WHERE id = 1;      -- doit marcher
-- DELETE FROM raw.ma_table WHERE id = 1;               -- doit marcher
-- DROP TABLE raw.ma_table;                             -- doit échouer
-- ALTER TABLE raw.ma_table ADD COLUMN x int;           -- doit échouer


-- ============================================================
-- NETTOYAGE (supprimer le compte)
-- ============================================================
-- REVOKE ALL ON ALL TABLES IN SCHEMA raw FROM editeur;
-- REVOKE ALL ON ALL SEQUENCES IN SCHEMA raw FROM editeur;
-- REVOKE USAGE ON SCHEMA raw FROM editeur;
-- ALTER DEFAULT PRIVILEGES IN SCHEMA raw REVOKE ALL ON TABLES FROM editeur;
-- ALTER DEFAULT PRIVILEGES IN SCHEMA raw REVOKE ALL ON SEQUENCES FROM editeur;
-- REVOKE CONNECT ON DATABASE ma_base FROM editeur;
-- DROP ROLE editeur;