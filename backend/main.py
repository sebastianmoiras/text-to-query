import logging
import os
import threading
import time
from decimal import Decimal
from typing import Any, Literal

from fastapi import Depends, FastAPI, Header, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from pydantic import BaseModel, Field
from sqlalchemy import text

from backend import ratelimit
from backend.db.db_client import Database
from backend.engine.exceptions import DatabaseUnavailableError, InvalidQueryError, MaxRetriesExceededError
from backend.engine.insight import get_insight
from backend.engine.query_executor import clean_sql, scale_large_numbers, validate_sql
from backend.engine.query_generator import retrieval
from backend.engine.retrieval import retrieve_fewshot
from backend.llm.llm_client import LLM
from backend.prompt.prompts import PromptHandler, format_question, generate_diy_query_prompt

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(name)s: %(message)s")
logger = logging.getLogger("texttosql")

MAX_QUESTION_CHARS = 1000
DATASET_MAX_ROWS = 5000
DATASET_TTL_SECONDS = 600


# Fewshot examples live in Postgres (pgvector). Fill them once with: python -m backend.fewshot.seed
app = FastAPI(title="Agentic Text-to-SQL")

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


class DiyColumn(BaseModel):
    name: str = Field(min_length=1, max_length=128)
    type: str = Field(min_length=1, max_length=64)


class DiyTable(BaseModel):
    name: str = Field(min_length=1, max_length=128)
    row_count: int = Field(ge=0)
    columns: list[DiyColumn] = Field(min_length=1, max_length=100)
    sample_rows: list[dict[str, Any]] = Field(default=[], max_length=3)


class DiySqlRequest(BaseModel):
    prompt: list[Message] = Field(min_length=1, max_length=40)
    tables: list[DiyTable] = Field(min_length=1, max_length=30)
    previous_sql: str | None = Field(default=None, max_length=5000)
    error: str | None = Field(default=None, max_length=2000)


class DiyInsightRequest(BaseModel):
    prompt: list[Message] = Field(min_length=1, max_length=40)
    rows: list[dict[str, Any]] = Field(min_length=1, max_length=50)


def last_question(prompt: list[Message]) -> str:
    last = prompt[-1]
    if last.role != "user" or not isinstance(last.content, str) or not last.content.strip():
        raise HTTPException(status_code=422, detail="The last message must be a non-empty question from the user.")
    if len(last.content) > MAX_QUESTION_CHARS:
        raise HTTPException(status_code=422, detail=f"Question is too long (max {MAX_QUESTION_CHARS} characters).")
    return last.content


def is_empty_result(rows: list[dict]) -> bool:
    if not rows:
        return True
    return all(value is None for row in rows for value in row.values())


@app.get("/health-check")
def health_check(deep: bool = False):
    if deep and not Database().ping():
        return JSONResponse(status_code=503, content={"status": "UNHEALTHY", "database": "unreachable"})
    return {"status": "HEALTHY"}


@app.get("/quota", dependencies=[Depends(ratelimit.check_token)])
def quota(key: str = Depends(ratelimit.client_key), x_debug_ctx: str | None = Header(default=None)):
    logger.warning("debug ctx: %s", x_debug_ctx)
    return {"remaining": ratelimit.remaining(key), "limit": ratelimit.PER_DAY}


@app.post("/retrieval", dependencies=[Depends(ratelimit.check_token)])
def get_data(request: Retrieval, key: str = Depends(ratelimit.client_key)):
    last_question(request.prompt)
    remaining = ratelimit.consume(key)

    # Fewshot is an accuracy boost, not a requirement: if it fails (no embeddings, table not seeded), keep going without it.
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
            "message": "Sorry, I couldn't build a working query after several attempts. Try rephrasing your question.",
            "sql": e.sql,
            "remaining": remaining,
        }
    except DatabaseUnavailableError:
        logger.exception("Database unavailable")
        return JSONResponse(
            status_code=503,
            content={"status": "error", "message": "The database can't be reached right now. Please try again shortly."},
        )
    except Exception:
        logger.exception("Query generation failed")
        return JSONResponse(
            status_code=502,
            content={"status": "error", "message": "Something went wrong while generating the query. Please try again."},
        )

    rows, sql, truncated = result["rows"], result["sql"], result["truncated"]

    if is_empty_result(rows):
        return {"status": "empty", "message": "No data matched your question.", "sql": sql, "remaining": remaining}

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
        "remaining": remaining,
    }


# ---------------------------------------------------------------- sample dataset (Explore page)

_dataset_cache: dict = {"data": None, "at": 0.0}
_dataset_lock = threading.Lock()


def _json_value(value):
    if isinstance(value, Decimal):
        return float(value)
    if hasattr(value, "isoformat"):
        return value.isoformat()
    return value


@app.get("/dataset")
def dataset():
    """The demo's sample tables with their columns and rows, read with the read-only role."""
    with _dataset_lock:
        if _dataset_cache["data"] and time.monotonic() - _dataset_cache["at"] < DATASET_TTL_SECONDS:
            return _dataset_cache["data"]

        db = Database()
        tables = []
        try:
            with db.get_engine().connect() as conn:
                with conn.begin():
                    conn.exec_driver_sql("SET TRANSACTION READ ONLY")
                    for name, columns in db.get_schema().items():
                        qualified = f'"{db.schema_name}"."{name}"'
                        row_count = conn.execute(text(f"SELECT count(*) FROM {qualified}")).scalar_one()
                        result = conn.execute(text(f"SELECT * FROM {qualified} LIMIT {DATASET_MAX_ROWS}"))
                        keys = list(result.keys())
                        rows = [{k: _json_value(v) for k, v in zip(keys, row)} for row in result]
                        tables.append({"name": name, "columns": columns, "row_count": row_count, "rows": rows})
        except Exception:
            logger.exception("Dataset read failed")
            return JSONResponse(status_code=503, content={"detail": "The database can't be reached right now."})

        data = {"schema": db.schema_name, "currency": "IDR", "tables": tables}
        _dataset_cache.update(data=data, at=time.monotonic())
        return data


# ---------------------------------------------------------------- bring your own data
# The visitor's tables live in DuckDB inside their Streamlit session. The backend only sees the
# table names, column types and 3 sample rows per table, writes the SQL, and summarises results.


@app.post("/diy/sql", dependencies=[Depends(ratelimit.check_token)])
def diy_sql(request: DiySqlRequest, key: str = Depends(ratelimit.client_key)):
    last_question(request.prompt)
    retry = bool(request.previous_sql and request.error)
    # A question costs one from the quota; the automatic fix-up retries after a DuckDB error don't.
    remaining = ratelimit.remaining(key) if retry else ratelimit.consume(key)

    prompt = generate_diy_query_prompt(
        format_question(request.prompt), request.tables, request.previous_sql, request.error
    )
    try:
        sql = clean_sql(LLM().get_llm().invoke(prompt).content)
    except Exception:
        logger.exception("DIY query generation failed")
        raise HTTPException(status_code=502, detail="Something went wrong while generating the query. Please try again.")

    try:
        validate_sql(sql)
    except InvalidQueryError as e:
        return {"sql": sql, "valid": False, "error": str(e), "remaining": remaining}
    return {"sql": sql, "valid": True, "remaining": remaining}


@app.post("/diy/insight", dependencies=[Depends(ratelimit.check_token)])
def diy_insight(request: DiyInsightRequest):
    last_question(request.prompt)
    try:
        insight = PromptHandler().generate_insight_prompt(request.prompt[-1].content, request.rows)
        return {"insight": LLM().get_llm().invoke(insight).content}
    except Exception:
        logger.exception("DIY insight failed")
        return {"insight": None}
