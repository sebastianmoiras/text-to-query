from qdrant_client import QdrantClient, models
from dotenv import load_dotenv
import os

load_dotenv()

class Qdrant:
    
    def __init__(self):
    
        self.client = QdrantClient(
            url=os.getenv("QDRANT_CLUSTER_ENDPOINT"),
            api_key=os.getenv("QDRANT_API_KEY"),
            cloud_inference=True
        )
        
        self.COLLECTION_NAME = "fewshot_data"
        self.EMBEDDING_MODEL = "intfloat/multilingual-e5-small"
        self.EMBEDDING_SIZE = 384
        
        vectors_config = models.VectorParams(size=self.EMBEDDING_SIZE, distance=models.Distance.COSINE)
        
        if not self.client.collection_exists(self.COLLECTION_NAME):
            self.client.create_collection(collection_name=self.COLLECTION_NAME, vectors_config=vectors_config)
        
    def get_qdrant_client(self):

        return self.client, self.COLLECTION_NAME, self.EMBEDDING_MODEL