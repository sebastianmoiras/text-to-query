import logging
import os
import threading
import time

from dotenv import load_dotenv
from sqlalchemy import create_engine, inspect
from sqlalchemy.pool import NullPool

load_dotenv()

logger = logging.getLogger(__name__)

SCHEMA_TTL_SECONDS = 300


class Database:
    """Process-wide singleton: one engine (connection pool) and a cached schema.

    The previous version built a brand-new engine (and pool) on every request,
    which leaks connections and re-reads the schema from the database each time.
    """

    _instance = None
    _lock = threading.Lock()

    def __new__(cls):
        if cls._instance is None:
            with cls._lock:
                if cls._instance is None:
                    instance = super().__new__(cls)
                    instance._init()
                    cls._instance = instance
        return cls._instance

    def _init(self):
        url = os.getenv("DATABASE_URL")
        if not url:
            raise RuntimeError("DATABASE_URL is not set in the environment / .env")

        # Some providers hand out postgres:// which SQLAlchemy 2.x rejects.
        if url.startswith("postgres://"):
            url = "postgresql://" + url[len("postgres://"):]

        engine_kwargs: dict = {}
        if os.getenv("VERCEL"):
            # Serverless: no long-lived process, so let the Supabase pooler own the pooling.
            engine_kwargs["poolclass"] = NullPool
        else:
            engine_kwargs.update(pool_size=5, max_overflow=5, pool_pre_ping=True, pool_recycle=1800)

        sslmode = os.getenv("DB_SSLMODE")
        if sslmode:
            engine_kwargs["connect_args"] = {"sslmode": sslmode}

        self.engine = create_engine(url, **engine_kwargs)
        self.schema_name = os.getenv("DB_SCHEMA", "public")
        self._schema: dict | None = None
        self._schema_loaded_at = 0.0

    def get_engine(self):
        return self.engine

    def get_schema(self, force_refresh: bool = False):
        now = time.monotonic()
        if (
            not force_refresh
            and self._schema is not None
            and now - self._schema_loaded_at < SCHEMA_TTL_SECONDS
        ):
            return self._schema

        inspector = inspect(self.engine)
        schema = {}

        for table_name in inspector.get_table_names(schema=self.schema_name):
            columns = inspector.get_columns(table_name, schema=self.schema_name)
            schema[table_name] = [
                {"name": col["name"], "type": str(col["type"])}
                for col in columns
            ]

        self._schema = schema
        self._schema_loaded_at = now
        return schema

    def ping(self) -> bool:
        from sqlalchemy import text

        try:
            with self.engine.connect() as conn:
                conn.execute(text("SELECT 1"))
            return True
        except Exception:
            logger.exception("Database ping failed")
            return False
