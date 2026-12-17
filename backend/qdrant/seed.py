"""Load fewshot_500.csv into Qdrant.

Run from the project root:  python -m backend.qdrant.seed
The API also calls seed_if_empty() once at startup, so a fresh Qdrant cluster fills itself.
"""
import csv
import logging
from pathlib import Path

from qdrant_client import models

from backend.qdrant.client import Qdrant

logger = logging.getLogger(__name__)

CSV_PATH = Path(__file__).resolve().parents[2] / "fewshot_500.csv"
BATCH_SIZE = 50


def load_rows(csv_path: Path = CSV_PATH) -> list[dict]:
    with open(csv_path, encoding="utf-8") as f:
        return list(csv.DictReader(f))


def seed(force: bool = False) -> int:
    qdrant = Qdrant()
    client, collection_name, embedding_model = qdrant.get_qdrant_client()

    if force and client.collection_exists(collection_name):
        client.delete_collection(collection_name)
        client.create_collection(
            collection_name=collection_name,
            vectors_config=models.VectorParams(size=qdrant.EMBEDDING_SIZE, distance=models.Distance.COSINE),
        )

    rows = load_rows()

    for start in range(0, len(rows), BATCH_SIZE):
        batch = rows[start:start + BATCH_SIZE]
        points = [
            models.PointStruct(
                id=start + i,
                vector=models.Document(text=row["input"], model=embedding_model),
                payload={"input": row["input"], "query": row["query"]},
            )
            for i, row in enumerate(batch)
        ]
        client.upsert(collection_name=collection_name, points=points)
        logger.info("upserted %d/%d", start + len(batch), len(rows))

    return len(rows)


def seed_if_empty() -> bool:
    """Seed only when the collection has no points. Returns True if it seeded."""
    client, collection_name, _ = Qdrant().get_qdrant_client()
    if client.count(collection_name=collection_name).count > 0:
        return False
    logger.info("Qdrant collection '%s' is empty, seeding from %s", collection_name, CSV_PATH.name)
    seed()
    return True


if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO)
    total = seed(force=True)
    print(f"Seeded {total} examples")
