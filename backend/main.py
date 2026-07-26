from fastapi import FastAPI
from pydantic import BaseModel
from typing import Literal, Any

class Message(BaseModel):
    role: Literal["system", "user", "assistant"]
    content: str

class Retrieval(BaseModel):
    prompt: list[Message]

app = FastAPI()

@app.get("/health-check")
def health_check():
    return {"status": "HEALTHY"}

@app.post("/retrieval")
def read_item(request: Retrieval):
    return f"{request.prompt}"

