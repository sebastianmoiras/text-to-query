from backend.db.db_client import Database
from backend.engine.exceptions import (
    ColumnNotFoundError,
    InvalidQueryError,
    QuerySyntaxError,
    TableNotFoundError,
)
from sqlalchemy import text
from sqlalchemy.exc import ProgrammingError

PG_SYNTAX_ERROR = "42601"
PG_UNDEFINED_TABLE = "42P01"
PG_UNDEFINED_COLUMN = "42703"


def run_query(sql: str) -> list[dict]:

    if not sql.strip().lower().startswith("select"):
        raise InvalidQueryError("Only SELECT queries are allowed")

    db = Database()
    engine = db.get_engine()

    with engine.connect() as conn:
        try:
            result = conn.execute(text(sql))
        except ProgrammingError as e:
            pgcode = getattr(e.orig, "pgcode", None)
            message = str(e.orig) if e.orig else str(e)

            if pgcode == PG_UNDEFINED_TABLE:
                raise TableNotFoundError(message) from e
            if pgcode == PG_UNDEFINED_COLUMN:
                raise ColumnNotFoundError(message) from e
            raise QuerySyntaxError(message) from e

        columns = result.keys()
        return [dict(zip(columns, row)) for row in result.fetchall()]
