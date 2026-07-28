from fastapi import FastAPI
from pydantic import BaseModel
from typing import Literal
from backend.engine.exceptions import MaxRetriesExceededError
from backend.engine.retrieval import retrieve_fewshot
from backend.engine.query_generator import retrieval

class Message(BaseModel):
    role: Literal["user", "assistant"]
    content: str | list[dict]

class Retrieval(BaseModel):
    prompt: list[Message]

app = FastAPI()

def is_empty_result(rows: list[dict]) -> bool:
    if not rows:
        return True
    return all(value is None for row in rows for value in row.values())

@app.get("/health-check")
def health_check():
    return {"status": "HEALTHY"}

@app.post("/retrieval")
def get_data(request: Retrieval):
    fewshot_examples = retrieve_fewshot(request.prompt) # fewshot ambil prompt terakhir
    print(fewshot_examples)

    try:
        data = retrieval(request.prompt, fewshot_examples) # generate + eksekusi query, retry max 3x kalau query gagal dieksekusi
    except MaxRetriesExceededError:
        return {"table": "Maaf, query gagal diproses setelah beberapa percobaan. Coba ubah pertanyaan Anda."}

    print(data)

    if is_empty_result(data):
        return {"table": "Maaf, data yang Anda cari tidak ditemukan."}
    
    return {"table": data}

