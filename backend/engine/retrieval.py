import logging

from qdrant_client import models

from backend.qdrant.client import Qdrant

logger = logging.getLogger(__name__)


def retrieve_fewshot(prompt, k: int = 5) -> list[dict]:
    """Find the k most similar example questions (with their SQL) for the latest user message."""
    question = prompt[-1].content
    if not isinstance(question, str) or not question.strip():
        return []

    client, collection_name, embedding_model = Qdrant().get_qdrant_client()

    points = client.query_points(
        collection_name=collection_name,
        query=models.Document(text=question, model=embedding_model),
        limit=k,
    ).points

    if not points:
        logger.warning("Qdrant returned no fewshot examples; is the collection seeded?")

    return [
        {"input": point.payload["input"], "query": point.payload["query"]}
        for point in points
    ]
