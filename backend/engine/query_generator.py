from backend.db.db_client import Database
from backend.engine.exceptions import (
    ColumnNotFoundError,
    InvalidQueryError,
    MaxRetriesExceededError,
    QuerySyntaxError,
    TableNotFoundError,
)
from backend.engine.query_executor import run_query
from backend.llm.llm_client import LLM
from backend.prompt.prompts import PromptHandler

RETRIABLE_ERRORS = (InvalidQueryError, QuerySyntaxError, TableNotFoundError, ColumnNotFoundError)


def retrieval(question, fewshot, max_attempts: int = 3) -> list[dict]:

    cls_llm = LLM()
    llm = cls_llm.get_llm()

    cls_db = Database()
    schema = cls_db.get_schema()

    prompt_handler = PromptHandler()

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
            )
        else:
            prompt = prompt_handler.generate_query_prompt(
                question=question,
                fewshot=fewshot,
                schema=schema,
            )

        response = llm.invoke(prompt)
        sql = response.content
        print(sql)

        try:
            return run_query(sql)
        except RETRIABLE_ERRORS as e:
            previous_query = sql
            error_message = str(e)
            if attempt == max_attempts:
                raise MaxRetriesExceededError(
                    f"Query masih gagal setelah {max_attempts} percobaan. Error terakhir: {error_message}"
                ) from e
