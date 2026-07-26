from qdrant_client import QdrantClient, models
from dotenv import load_dotenv
import os

load_dotenv()

client = QdrantClient(
    url=os.getenv("QDRANT_CLUSTER_ENDPOINT"),
    api_key=os.getenv("QDRANT_API_KEY"),
    cloud_inference=True
)

COLLECTION_NAME = "fewshot_data"
EMBEDDING_MODEL = "intfloat/multilingual-e5-small"
EMBEDDING_SIZE = 384

vectors_config = models.VectorParams(size=EMBEDDING_SIZE, distance=models.Distance.COSINE)

if not client.collection_exists(COLLECTION_NAME):
    client.create_collection(collection_name=COLLECTION_NAME, vectors_config=vectors_config)
elif client.get_collection(COLLECTION_NAME).config.params.vectors.size != EMBEDDING_SIZE:
    # leftover collection from the bge-m3 attempt (1024-dim) has to be recreated for e5-small (384-dim)
    client.delete_collection(COLLECTION_NAME)
    client.create_collection(collection_name=COLLECTION_NAME, vectors_config=vectors_config)

