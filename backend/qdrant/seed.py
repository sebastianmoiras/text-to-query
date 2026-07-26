import csv
from pathlib import Path

from qdrant_client import models

from client import client, COLLECTION_NAME, EMBEDDING_MODEL

CSV_PATH = "../../fewshot_500.csv"
BATCH_SIZE = 50

def load_rows():
    with open(CSV_PATH, encoding="utf-8") as f:
        return list(csv.DictReader(f))

def seed():
    rows = load_rows()

    for start in range(0, len(rows), BATCH_SIZE):
        batch = rows[start:start + BATCH_SIZE]
        points = [
            models.PointStruct(
                id=start + i,
                vector=models.Document(text=row["input"], model=EMBEDDING_MODEL),
                payload={"input": row["input"], "query": row["query"]},
            )
            for i, row in enumerate(batch)
        ]
        client.upsert(collection_name=COLLECTION_NAME, points=points)
        print(f"upserted {start + len(batch)}/{len(rows)}")

seed()