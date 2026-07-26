from backend.db.db_client import Database
from sqlalchemy import text

def run_query(sql: str):

    if not sql.strip().lower().startswith("select"):
        raise ValueError("Only SELECT queries are allowed")

    db = Database()
    engine = db.get_engine()

    with engine.connect() as conn:
        result = conn.execute(text(sql))
        columns = result.keys()
        return [
            dict(
                zip(columns, row)
            ) for row in result.fetchall()
        ]
