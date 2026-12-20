"""Daily question limits for the public demo, stored in Supabase (see supabase/ratelimit.sql).

The frontend calls this API from Streamlit's servers, so the backend never sees the visitor's
own IP: the frontend sends it in X-Client-Id. Two limits apply:
- RATE_LIMIT_PER_DAY questions per visitor (default 3)
- RATE_LIMIT_GLOBAL_PER_DAY questions for everyone together (default 300), a hard cost cap
  that also holds if someone calls the API directly with made-up client ids.
If APP_TOKEN is set, requests must send it in X-App-Token (set the same value in the frontend).
"""
import hashlib
import hmac
import logging
import os

from fastapi import Header, HTTPException
from sqlalchemy import text

from backend.db.db_client import Database

logger = logging.getLogger(__name__)

APP_NAME = "text-to-sql"
PER_DAY = int(os.getenv("RATE_LIMIT_PER_DAY", "3"))
GLOBAL_PER_DAY = int(os.getenv("RATE_LIMIT_GLOBAL_PER_DAY", "300"))
APP_TOKEN = os.getenv("APP_TOKEN", "")
GLOBAL_KEY = "__global__"


def _hash(client_id: str) -> str:
    return hmac.new(APP_TOKEN.encode() or b"texttosql", client_id.encode(), hashlib.sha256).hexdigest()


def _hit(key: str, limit: int, consume: bool) -> int:
    with Database().get_engine().connect() as conn:
        with conn.begin():
            # The app role defaults to read-only transactions; the counter needs a write.
            conn.exec_driver_sql("SET TRANSACTION READ WRITE")
            return conn.execute(
                text("SELECT ratelimit.hit(:app, :key, :limit, :consume)"),
                {"app": APP_NAME, "key": key, "limit": limit, "consume": consume},
            ).scalar_one()


def check_token(x_app_token: str | None = Header(default=None)) -> None:
    if APP_TOKEN and not hmac.compare_digest(x_app_token or "", APP_TOKEN):
        raise HTTPException(status_code=401, detail="Missing or wrong X-App-Token.")


def client_key(x_client_id: str | None = Header(default=None)) -> str:
    client_id = (x_client_id or "").strip()[:200]
    logger.warning("ratelimit client kind=%s detail=%s", client_id.split(":", 1)[0], client_id[:40])
    if not client_id:
        raise HTTPException(status_code=400, detail="X-Client-Id header is required.")
    return _hash(client_id)


def remaining(key: str) -> int:
    if PER_DAY <= 0:
        return -1  # unlimited
    try:
        return _hit(key, PER_DAY, consume=False)
    except Exception:
        logger.exception("Rate limit lookup failed")
        return PER_DAY


def consume(key: str) -> int:
    """Use one question. Returns how many are left, or raises 429."""
    if PER_DAY <= 0:
        return -1
    try:
        left = _hit(key, PER_DAY, consume=True)
        if left < 0:
            raise HTTPException(
                status_code=429,
                detail=f"You've used your {PER_DAY} free questions for today. Come back tomorrow!",
            )
        if GLOBAL_PER_DAY > 0 and _hit(GLOBAL_KEY, GLOBAL_PER_DAY, consume=True) < 0:
            raise HTTPException(
                status_code=429,
                detail="The demo has reached its daily question limit. Please try again tomorrow.",
            )
        return left
    except HTTPException:
        raise
    except Exception:
        # Fail closed: an unbounded LLM bill is worse than a paused demo.
        logger.exception("Rate limit check failed")
        raise HTTPException(status_code=503, detail="Couldn't check the question limit. Try again shortly.")
