class QueryGenerationError(Exception):
    """Base exception for query generation/execution failures."""


class InvalidQueryError(QueryGenerationError):
    """Raised when the generated statement is not a single read-only SELECT query."""


class QuerySyntaxError(QueryGenerationError):
    """Raised when the database rejects the query due to a SQL syntax error."""


class TableNotFoundError(QueryGenerationError):
    """Raised when the query references a table that does not exist."""


class ColumnNotFoundError(QueryGenerationError):
    """Raised when the query references a column that does not exist."""


class QueryExecutionError(QueryGenerationError):
    """Raised for runtime errors such as division by zero or invalid input values."""


class QueryTimeoutError(QueryGenerationError):
    """Raised when the query exceeds the statement timeout."""


class MaxRetriesExceededError(QueryGenerationError):
    """Raised when the query still fails after exhausting all retry attempts."""

    def __init__(self, message: str, sql: str | None = None):
        super().__init__(message)
        self.sql = sql


class DatabaseUnavailableError(Exception):
    """Raised when the database cannot be reached. Retrying with the LLM will not help."""
