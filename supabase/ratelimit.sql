-- Daily question limits for the public demos (Text-to-SQL and DIY RAG share this Supabase project).
-- The app roles may only call ratelimit.hit(); they cannot read the table, so the hashed
-- visitor keys stay out of reach of generated SQL.
--
-- Run once as the postgres admin user (safe to run again):
--   psql "$SUPABASE_ADMIN_URL" -f supabase/ratelimit.sql
-- Run it after readonly_role.sql (texttosql_ro) and diy-rag's setup.sql (diyrag_rw).

CREATE SCHEMA IF NOT EXISTS ratelimit;
REVOKE ALL ON SCHEMA ratelimit FROM PUBLIC;

CREATE TABLE IF NOT EXISTS ratelimit.usage (
    app        text    NOT NULL,
    client_key text    NOT NULL,   -- sha256 of the visitor key, never the raw IP
    day        date    NOT NULL DEFAULT current_date,
    count      integer NOT NULL DEFAULT 0,
    PRIMARY KEY (app, client_key, day)
);
ALTER TABLE ratelimit.usage ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON ratelimit.usage FROM PUBLIC;

-- Uses one question if the visitor is under p_limit today. Returns how many are left
-- after this one, or -1 when the limit was already reached (nothing is used then).
-- p_consume = false only reports what is left.
CREATE OR REPLACE FUNCTION ratelimit.hit(p_app text, p_key text, p_limit integer, p_consume boolean DEFAULT true)
RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ratelimit, pg_temp
AS $$
DECLARE
    used integer;
BEGIN
    IF NOT p_consume THEN
        SELECT count INTO used FROM usage WHERE app = p_app AND client_key = p_key AND day = current_date;
        RETURN greatest(p_limit - coalesce(used, 0), 0);
    END IF;

    INSERT INTO usage AS u (app, client_key, day, count)
    VALUES (p_app, p_key, current_date, 1)
    ON CONFLICT (app, client_key, day) DO UPDATE SET count = u.count + 1
    WHERE u.count < p_limit
    RETURNING u.count INTO used;

    IF used IS NULL OR used > p_limit THEN
        RETURN -1;
    END IF;

    -- Keep the table small: old days are useless.
    IF random() < 0.02 THEN
        DELETE FROM usage WHERE day < current_date - 7;
    END IF;

    RETURN p_limit - used;
END;
$$;

REVOKE ALL ON FUNCTION ratelimit.hit(text, text, integer, boolean) FROM PUBLIC;
GRANT USAGE ON SCHEMA ratelimit TO texttosql_ro, diyrag_rw;
GRANT EXECUTE ON FUNCTION ratelimit.hit(text, text, integer, boolean) TO texttosql_ro, diyrag_rw;
