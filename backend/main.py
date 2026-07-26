from fastapi import FastAPI
from pydantic import BaseModel
from typing import Literal
from backend.engine.retrieval import retrieve_fewshot
from backend.engine.query_generator import get_query
from backend.engine.query_executor import run_query
from backend.utils.formatter import to_markdown_table

class Message(BaseModel):
    role: Literal["user", "assistant"]
    content: str

class Retrieval(BaseModel):
    prompt: list[Message]

app = FastAPI()

@app.get("/health-check")
def health_check():
    return {"status": "HEALTHY"}

@app.post("/retrieval")
def get_data(request: Retrieval):
    fewshot_examples = retrieve_fewshot(request.prompt) # fewshot ambil prompt terakhir
    query = get_query(request.prompt, fewshot_examples) # generate query pake seluruh prompt history agar LLM tau konteks dan buat query yang sesuai
    data = run_query(query)
    return {"table": to_markdown_table(data)}

