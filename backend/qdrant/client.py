import logging
import os
import threading

from dotenv import load_dotenv
from qdrant_client import QdrantClient, models

load_dotenv()

logger = logging.getLogger(__name__)

COLLECTION_NAME = "fewshot_data"
EMBEDDING_MODEL = "intfloat/multilingual-e5-small"
EMBEDDING_SIZE = 384


class Qdrant:
    """Process-wide singleton so we do not open a client and check the collection on every request."""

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
        url = os.getenv("QDRANT_CLUSTER_ENDPOINT")
        if not url:
            raise RuntimeError("QDRANT_CLUSTER_ENDPOINT belum diset di environment / .env")

        self.client = QdrantClient(
            url=url,
            api_key=os.getenv("QDRANT_API_KEY"),
            cloud_inference=True,
        )

        self.COLLECTION_NAME = COLLECTION_NAME
        self.EMBEDDING_MODEL = EMBEDDING_MODEL
        self.EMBEDDING_SIZE = EMBEDDING_SIZE

        if not self.client.collection_exists(self.COLLECTION_NAME):
            self.client.create_collection(
                collection_name=self.COLLECTION_NAME,
                vectors_config=models.VectorParams(size=self.EMBEDDING_SIZE, distance=models.Distance.COSINE),
            )

    def get_qdrant_client(self):
        return self.client, self.COLLECTION_NAME, self.EMBEDDING_MODEL
