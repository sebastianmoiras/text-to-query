-- role read-only buat backend text-to-sql (lapis kedua selain READ ONLY transaction)
-- jalanin sekali abis restore dump:
--   psql "$SUPABASE_ADMIN_URL" -v ro_password="$TEXTTOSQL_RO_PASSWORD" -f supabase/readonly_role.sql

SELECT format('CREATE ROLE texttosql_ro LOGIN PASSWORD %L', :'ro_password')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'texttosql_ro')
\gexec

ALTER ROLE texttosql_ro WITH LOGIN PASSWORD :'ro_password';

-- cuma schema texttosql yang di-grant
GRANT USAGE ON SCHEMA texttosql TO texttosql_ro;
GRANT SELECT ON ALL TABLES IN SCHEMA texttosql TO texttosql_ro;
ALTER DEFAULT PRIVILEGES IN SCHEMA texttosql GRANT SELECT ON TABLES TO texttosql_ro;

-- tabel fewshot (pgvector)
CREATE SCHEMA IF NOT EXISTS fewshot;
GRANT USAGE ON SCHEMA fewshot TO texttosql_ro;
GRANT SELECT ON ALL TABLES IN SCHEMA fewshot TO texttosql_ro;
ALTER DEFAULT PRIVILEGES IN SCHEMA fewshot GRANT SELECT ON TABLES TO texttosql_ro;

-- pgvector ada di schema extensions
GRANT USAGE ON SCHEMA extensions TO texttosql_ro;

-- default tiap session
ALTER ROLE texttosql_ro SET default_transaction_read_only = on;
ALTER ROLE texttosql_ro SET statement_timeout = '15s';
ALTER ROLE texttosql_ro SET search_path = texttosql;
