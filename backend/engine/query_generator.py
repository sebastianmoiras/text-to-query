import logging

from backend.db.db_client import Database
from backend.engine.exceptions import (
    ColumnNotFoundError,
    InvalidQueryError,
    MaxRetriesExceededError,
    QueryExecutionError,
    QuerySyntaxError,
    QueryTimeoutError,
    TableNotFoundError,
)
from backend.engine.query_executor import clean_sql, run_query
from backend.llm.llm_client import LLM
from backend.prompt.prompts import PromptHandler, format_question

logger = logging.getLogger(__name__)

RETRIABLE_ERRORS = (
    InvalidQueryError,
    QuerySyntaxError,
    TableNotFoundError,
    ColumnNotFoundError,
    QueryExecutionError,
    QueryTimeoutError,
)


def retrieval(messages, fewshot, max_attempts: int = 3) -> dict:
    """Generate SQL, run it, and feed database errors back to the LLM (max_attempts times).

    Returns {"sql": str, "rows": list[dict], "truncated": bool}.
    """
    llm = LLM().get_llm()

    db = Database()
    schema = db.get_schema()
    schema_name = db.schema_name

    prompt_handler = PromptHandler()
    question = format_question(messages)

    previous_query = None
    error_message = None

    for attempt in range(1, max_attempts + 1):
        if error_message:
            prompt = prompt_handler.generate_retry_query_prompt(
                question=question,
                fewshot=fewshot,
                schema=schema,
                previous_query=previous_query,
                error_message=error_message,
                schema_name=schema_name,
            )
        else:
            prompt = prompt_handler.generate_query_prompt(
                question=question,
                fewshot=fewshot,
                schema=schema,
                schema_name=schema_name,
            )

        sql = clean_sql(llm.invoke(prompt).content)
        logger.info("Attempt %d SQL: %s", attempt, sql)

        try:
            rows, truncated = run_query(sql)
            return {"sql": sql, "rows": rows, "truncated": truncated}
        except RETRIABLE_ERRORS as e:
            previous_query = sql
            error_message = str(e)
            logger.warning("Attempt %d failed: %s", attempt, error_message)
            if attempt == max_attempts:
                raise MaxRetriesExceededError(
                    f"Query masih gagal setelah {max_attempts} percobaan. Error terakhir: {error_message}",
                    sql=sql,
                ) from e
