import logging
import os
from contextlib import asynccontextmanager
from typing import Literal

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from pydantic import BaseModel, Field

from backend.db.db_client import Database
from backend.engine.exceptions import DatabaseUnavailableError, MaxRetriesExceededError
from backend.engine.insight import get_insight
from backend.engine.query_executor import scale_large_numbers
from backend.engine.query_generator import retrieval
from backend.engine.retrieval import retrieve_fewshot

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(name)s: %(message)s")
logger = logging.getLogger("texttosql")

MAX_QUESTION_CHARS = 1000


@asynccontextmanager
async def lifespan(app: FastAPI):
    # Fill the fewshot collection on a brand-new Qdrant cluster. Never block startup on it.
    if not os.getenv("VERCEL"):
        try:
            from backend.qdrant.seed import seed_if_empty

            seed_if_empty()
        except Exception:
            logger.exception("Could not check/seed the Qdrant fewshot collection")
    yield


app = FastAPI(title="Agentic Text-to-SQL", lifespan=lifespan)

_origins = [o.strip() for o in os.getenv("CORS_ORIGINS", "*").split(",") if o.strip()]
app.add_middleware(
    CORSMiddleware,
    allow_origins=_origins,
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)


class Message(BaseModel):
    role: Literal["user", "assistant"]
    content: str | list[dict]


class Retrieval(BaseModel):
    prompt: list[Message] = Field(min_length=1, max_length=40)


def is_empty_result(rows: list[dict]) -> bool:
    if not rows:
        return True
    return all(value is None for row in rows for value in row.values())


@app.get("/health-check")
def health_check(deep: bool = False):
    if deep and not Database().ping():
        return JSONResponse(status_code=503, content={"status": "UNHEALTHY", "database": "unreachable"})
    return {"status": "HEALTHY"}


@app.post("/retrieval")
def get_data(request: Retrieval):
    last = request.prompt[-1]
    if last.role != "user" or not isinstance(last.content, str) or not last.content.strip():
        raise HTTPException(status_code=422, detail="Pesan terakhir harus pertanyaan dari user (teks, tidak kosong).")
    if len(last.content) > MAX_QUESTION_CHARS:
        raise HTTPException(status_code=422, detail=f"Pertanyaan terlalu panjang (maks {MAX_QUESTION_CHARS} karakter).")

    # Fewshot is an accuracy boost, not a requirement: if Qdrant is down, keep going without it.
    try:
        fewshot_examples = retrieve_fewshot(request.prompt)
    except Exception:
        logger.exception("Fewshot retrieval failed, continuing without examples")
        fewshot_examples = []

    try:
        result = retrieval(request.prompt, fewshot_examples)
    except MaxRetriesExceededError as e:
        return {
            "status": "failed",
            "message": "Maaf, query gagal diproses setelah beberapa percobaan. Coba ubah pertanyaan Anda.",
            "sql": e.sql,
        }
    except DatabaseUnavailableError:
        logger.exception("Database unavailable")
        return JSONResponse(
            status_code=503,
            content={"status": "error", "message": "Database tidak dapat dihubungi. Coba lagi sebentar lagi."},
        )
    except Exception:
        logger.exception("Query generation failed")
        return JSONResponse(
            status_code=502,
            content={"status": "error", "message": "Terjadi kesalahan saat membuat query (LLM/konfigurasi). Cek log server."},
        )

    rows, sql, truncated = result["rows"], result["sql"], result["truncated"]

    if is_empty_result(rows):
        return {"status": "empty", "message": "Maaf, data yang Anda cari tidak ditemukan.", "sql": sql}

    rows = scale_large_numbers(rows)

    try:
        insight = get_insight(request.prompt, rows)
    except Exception:
        # The table is still useful even if the summary fails.
        logger.exception("Insight generation failed")
        insight = None

    return {
        "status": "ok",
        "sql": sql,
        "table": rows,
        "insight": insight,
        "truncated": truncated,
    }
