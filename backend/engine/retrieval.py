from ..qdrant.client import Qdrant
from qdrant_client import models

def retrieve_fewshot(
    prompt,
    k: int = 5
):
    
    qdrant = Qdrant()
    
    client, collection_name, embedding_model = qdrant.get_qdrant_client()
    
    fewshot = client.query_points(
        collection_name=collection_name,
        query=models.Document(
            text=prompt[-1].content,
            model=embedding_model
        ),
        limit=k,
    ).points

    return [
        {"input": point.payload["input"], "query": point.payload["query"]}
        for point in fewshot
    ]