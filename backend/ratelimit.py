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
            # role app defaultnya read only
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
        # kalo error tolak aja, daripada tagihan llm jebol
        logger.exception("Rate limit check failed")
        raise HTTPException(status_code=503, detail="Couldn't check the question limit. Try again shortly.")
