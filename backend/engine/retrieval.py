import logging

from sqlalchemy import text

from backend.db.db_client import Database
from backend.fewshot.store import FEWSHOT_TABLE, VECTOR_SEARCH_PATH, to_pgvector
from backend.llm.llm_client import get_embeddings

logger = logging.getLogger(__name__)


def retrieve_fewshot(prompt, k: int = 5) -> list[dict]:
    """Find the k most similar example questions (with their SQL) for the latest user message."""
    question = prompt[-1].content
    if not isinstance(question, str) or not question.strip():
        return []

    embedding = to_pgvector(get_embeddings().embed_query(question))

    with Database().get_engine().connect() as conn:
        with conn.begin():
            conn.exec_driver_sql(f"SET LOCAL search_path = {VECTOR_SEARCH_PATH}")
            rows = conn.execute(
                text(
                    f"SELECT input, query FROM {FEWSHOT_TABLE} "
                    "ORDER BY embedding <=> CAST(:embedding AS vector) LIMIT :k"
                ),
                {"embedding": embedding, "k": k},
            ).all()

    if not rows:
        logger.warning("No fewshot examples found; run `python -m backend.fewshot.seed`")

    return [{"input": row.input, "query": row.query} for row in rows]
