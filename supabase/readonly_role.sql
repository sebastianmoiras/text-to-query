-- Read-only login for the public Text-to-SQL demo.
-- The app already runs every query in a READ ONLY transaction; this role is the second guard:
-- even if a generated query slipped through, it can only SELECT from the texttosql schema.
--
-- Run once, after restoring texttosql_dump.sql, as the postgres admin user:
--   psql "$SUPABASE_ADMIN_URL" -v ro_password="$TEXTTOSQL_RO_PASSWORD" -f supabase/readonly_role.sql
-- Safe to run again (it updates the password and re-applies the grants).

SELECT format('CREATE ROLE texttosql_ro LOGIN PASSWORD %L', :'ro_password')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'texttosql_ro')
\gexec

ALTER ROLE texttosql_ro WITH LOGIN PASSWORD :'ro_password';

-- Only texttosql is granted. Supabase grants tables in other schemas (e.g. public) to
-- anon/authenticated/service_role, not to PUBLIC, so this role cannot read them.
GRANT USAGE ON SCHEMA texttosql TO texttosql_ro;
GRANT SELECT ON ALL TABLES IN SCHEMA texttosql TO texttosql_ro;
ALTER DEFAULT PRIVILEGES IN SCHEMA texttosql GRANT SELECT ON TABLES TO texttosql_ro;

-- Fewshot examples (pgvector), filled by `python -m backend.fewshot.seed`. Created here too so
-- this script and the seed can run in either order.
CREATE SCHEMA IF NOT EXISTS fewshot;
GRANT USAGE ON SCHEMA fewshot TO texttosql_ro;
GRANT SELECT ON ALL TABLES IN SCHEMA fewshot TO texttosql_ro;
ALTER DEFAULT PRIVILEGES IN SCHEMA fewshot GRANT SELECT ON TABLES TO texttosql_ro;

-- pgvector's type and operators (Supabase puts the extension in the "extensions" schema)
GRANT USAGE ON SCHEMA extensions TO texttosql_ro;

-- Defaults for every session of this role
ALTER ROLE texttosql_ro SET default_transaction_read_only = on;
ALTER ROLE texttosql_ro SET statement_timeout = '15s';
ALTER ROLE texttosql_ro SET search_path = texttosql;
