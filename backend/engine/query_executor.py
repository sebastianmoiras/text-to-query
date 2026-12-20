import logging
import re
from decimal import Decimal

from sqlalchemy import text
from sqlalchemy.exc import DBAPIError, InterfaceError, OperationalError

from backend.db.db_client import Database
from backend.engine.exceptions import (
    ColumnNotFoundError,
    DatabaseUnavailableError,
    InvalidQueryError,
    QueryExecutionError,
    QuerySyntaxError,
    QueryTimeoutError,
    TableNotFoundError,
)

logger = logging.getLogger(__name__)

MAX_ROWS = 500
STATEMENT_TIMEOUT_MS = 15_000

PG_UNDEFINED_TABLE = "42P01"
PG_UNDEFINED_COLUMN = "42703"
PG_QUERY_CANCELED = "57014"
PG_READ_ONLY_VIOLATION = "25006"

_FENCE_RE = re.compile(r"^```(?:sql)?\s*|\s*```$", re.IGNORECASE)
_LINE_COMMENT_RE = re.compile(r"--[^\n]*")
_BLOCK_COMMENT_RE = re.compile(r"/\*.*?\*/", re.DOTALL)
_STRING_LITERAL_RE = re.compile(r"'(?:[^']|'')*'")
_FORBIDDEN_RE = re.compile(
    r"\b(insert|update|delete|drop|alter|truncate|create|grant|revoke|copy|call|"
    r"execute|vacuum|merge|pg_sleep|pg_read_file|lo_import|dblink|"
    # DuckDB (bring-your-own-data mode): no file, URL or extension access
    r"attach|detach|install|load|pragma|export|import|read_\w+|glob|httpfs|sniff_csv)\b",
    re.IGNORECASE,
)


def clean_sql(raw: str) -> str:
    """Strip markdown fences, comments and the trailing semicolon the LLM may add."""
    sql = (raw or "").strip()
    sql = _FENCE_RE.sub("", sql).strip()
    sql = _BLOCK_COMMENT_RE.sub(" ", sql)
    sql = _LINE_COMMENT_RE.sub("", sql)
    return sql.strip().rstrip(";").strip()


def validate_sql(sql: str) -> None:
    """Application-level guard. The read-only transaction below is the real safety net."""
    if not sql:
        raise InvalidQueryError("Empty query")

    lowered = sql.lower()
    if not (lowered.startswith("select") or lowered.startswith("with")):
        raise InvalidQueryError("Only SELECT queries are allowed")

    without_strings = _STRING_LITERAL_RE.sub("''", sql)

    if ";" in without_strings:
        raise InvalidQueryError("Only a single SQL statement is allowed")

    forbidden = _FORBIDDEN_RE.search(without_strings)
    if forbidden:
        raise InvalidQueryError(f"Keyword '{forbidden.group(1)}' is not allowed in a read-only query")


def _translate_db_error(error: DBAPIError) -> Exception:
    original = error.orig
    pgcode = getattr(original, "pgcode", None)
    message = str(original).strip() if original else str(error)

    if pgcode == PG_UNDEFINED_TABLE:
        return TableNotFoundError(message)
    if pgcode == PG_UNDEFINED_COLUMN:
        return ColumnNotFoundError(message)
    if pgcode == PG_QUERY_CANCELED:
        return QueryTimeoutError(
            f"Query exceeded the {STATEMENT_TIMEOUT_MS // 1000}-second time limit. Make the query simpler."
        )
    if pgcode == PG_READ_ONLY_VIOLATION:
        return InvalidQueryError(message)
    if pgcode and pgcode.startswith("42"):
        return QuerySyntaxError(message)
    if pgcode and pgcode.startswith("22"):
        return QueryExecutionError(message)
    if isinstance(error, (OperationalError, InterfaceError)):
        return DatabaseUnavailableError(message)
    return QueryExecutionError(message)


def run_query(sql: str) -> tuple[list[dict], bool]:
    """Run a read-only query. Returns (rows, truncated)."""
    validate_sql(sql)

    engine = Database().get_engine()

    try:
        with engine.connect() as conn:
            with conn.begin():
                # Must be the first statements of the transaction. Works with Supabase's
                # transaction pooler, unlike passing options=-c ... at connection time.
                conn.exec_driver_sql("SET TRANSACTION READ ONLY")
                conn.exec_driver_sql(f"SET LOCAL statement_timeout = {STATEMENT_TIMEOUT_MS}")

                result = conn.execute(text(sql))
                columns = list(result.keys())
                fetched = result.fetchmany(MAX_ROWS + 1)
    except DBAPIError as e:
        raise _translate_db_error(e) from e

    truncated = len(fetched) > MAX_ROWS
    fetched = fetched[:MAX_ROWS]

    rows = [
        {
            col: float(value) if isinstance(value, Decimal) else value
            for col, value in zip(columns, row)
        }
        for row in fetched
    ]
    return rows, truncated


NUMBER_SCALES = [
    (1_000_000_000_000, "trillion"),
    (1_000_000_000, "billion"),
    (1_000_000, "million"),
]


def scale_large_numbers(rows: list[dict], currency: str = "IDR") -> list[dict]:
    """Add helper columns like "amount (IDR billion)" so big amounts are readable in the table."""
    if not rows:
        return rows

    numeric_columns = [
        col for col in rows[0]
        if all(
            isinstance(row.get(col), (int, float)) and not isinstance(row.get(col), bool)
            for row in rows
        )
    ]

    for col in numeric_columns:
        max_val = max(abs(row[col]) for row in rows)
        for threshold, unit in NUMBER_SCALES:
            if max_val >= threshold:
                scaled_key = f"{col} ({currency} {unit})"
                for row in rows:
                    row[scaled_key] = round(row[col] / threshold, 2)
                break

    return rows
