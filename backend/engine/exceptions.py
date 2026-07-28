class QueryGenerationError(Exception):
    """Base exception for query generation/execution failures."""


class InvalidQueryError(QueryGenerationError):
    """Raised when the generated statement is not a SELECT query."""


class QuerySyntaxError(QueryGenerationError):
    """Raised when the database rejects the query due to a SQL syntax error."""


class TableNotFoundError(QueryGenerationError):
    """Raised when the query references a table that does not exist."""


class ColumnNotFoundError(QueryGenerationError):
    """Raised when the query references a column that does not exist."""


class MaxRetriesExceededError(QueryGenerationError):
    """Raised when the query still fails after exhausting all retry attempts."""
