"""Load fewshot_500.csv into Postgres (pgvector), replacing what is there.

Run once from the project root, from your laptop:
    python -m backend.fewshot.seed

It needs write access, so it connects with SUPABASE_ADMIN_URL (the postgres admin user,
session pooler) and falls back to DATABASE_URL. It also needs OPENAI_API_KEY for the embeddings.
The read-only app role gets SELECT on this schema from supabase/readonly_role.sql.
"""
import csv
import logging
import os
from pathlib import Path

from dotenv import load_dotenv
from sqlalchemy import create_engine, text

from backend.fewshot.store import FEWSHOT_SCHEMA, FEWSHOT_TABLE, VECTOR_SEARCH_PATH, to_pgvector
from backend.llm.llm_client import EMBEDDING_DIMENSIONS, get_embeddings

load_dotenv()

logger = logging.getLogger(__name__)

CSV_PATH = Path(__file__).resolve().parents[2] / "fewshot_500.csv"
BATCH_SIZE = 100


def load_rows(csv_path: Path = CSV_PATH) -> list[dict]:
    with open(csv_path, encoding="utf-8") as f:
        return [row for row in csv.DictReader(f) if row.get("input") and row.get("query")]


def _admin_engine():
    url = os.getenv("SUPABASE_ADMIN_URL") or os.getenv("DATABASE_URL")
    if not url:
        raise RuntimeError("SUPABASE_ADMIN_URL (atau DATABASE_URL) belum diset di .env")
    if url.startswith("postgres://"):
        url = "postgresql://" + url[len("postgres://"):]
    return create_engine(url, connect_args={"sslmode": os.getenv("DB_SSLMODE", "require")})


def seed() -> int:
    rows = load_rows()
    embeddings = get_embeddings()

    with _admin_engine().begin() as conn:
        conn.exec_driver_sql("CREATE EXTENSION IF NOT EXISTS vector WITH SCHEMA extensions")
        conn.exec_driver_sql(f"CREATE SCHEMA IF NOT EXISTS {FEWSHOT_SCHEMA}")
        conn.exec_driver_sql(f"SET LOCAL search_path = {VECTOR_SEARCH_PATH}")
        conn.exec_driver_sql(
            f"""
            CREATE TABLE IF NOT EXISTS {FEWSHOT_TABLE} (
                id        integer PRIMARY KEY,
                input     text NOT NULL,
                query     text NOT NULL,
                embedding vector({EMBEDDING_DIMENSIONS}) NOT NULL
            )
            """
        )
        conn.exec_driver_sql(f"TRUNCATE {FEWSHOT_TABLE}")

        insert = text(
            f"INSERT INTO {FEWSHOT_TABLE} (id, input, query, embedding) "
            "VALUES (:id, :input, :query, CAST(:embedding AS vector))"
        )
        for start in range(0, len(rows), BATCH_SIZE):
            batch = rows[start:start + BATCH_SIZE]
            vectors = embeddings.embed_documents([row["input"] for row in batch])
            conn.execute(
                insert,
                [
                    {"id": start + i, "input": row["input"], "query": row["query"], "embedding": to_pgvector(vec)}
                    for i, (row, vec) in enumerate(zip(batch, vectors))
                ],
            )
            logger.info("inserted %d/%d", start + len(batch), len(rows))

    return len(rows)


if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO)
    total = seed()
    print(f"Seeded {total} examples into {FEWSHOT_TABLE}")
