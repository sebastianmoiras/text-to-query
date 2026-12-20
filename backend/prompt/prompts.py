import json
from datetime import datetime

MAX_HISTORY_MESSAGES = 6
MAX_HISTORY_CHARS = 300
MAX_INSIGHT_ROWS = 50


def format_question(messages) -> str:
    """Turn the chat into one question string for the LLM.

    The old code interpolated the raw list of Message objects, which also dragged every
    previous result table into the prompt. Here only the text of earlier turns is kept
    (tables are dropped), so follow-up questions still work without bloating the prompt.
    """
    *history, last = messages
    current = last.content if isinstance(last.content, str) else str(last.content)

    lines = []
    for message in history[-MAX_HISTORY_MESSAGES:]:
        if not isinstance(message.content, str) or not message.content.strip():
            continue
        speaker = "User" if message.role == "user" else "Assistant"
        lines.append(f"{speaker}: {message.content.strip()[:MAX_HISTORY_CHARS]}")

    if not lines:
        return current

    return (
        "Earlier in this conversation (for context only):\n"
        + "\n".join(lines)
        + f"\n\nCurrent question (answer this one): {current}"
    )


class PromptHandler:

    @staticmethod
    def _schema_block(schema, schema_name):
        return "\n".join(
            f"Table: {schema_name}.{table_name}\n"
            + "\n".join(f"  - {col['name']} ({col['type']})" for col in columns)
            for table_name, columns in schema.items()
        )

    @staticmethod
    def _fewshot_block(fewshot):
        if not fewshot:
            return "(no similar examples available)"
        return "\n\n".join(
            f"Question: {example['input']}\nSQL: {example['query']}"
            for example in fewshot
        )

    def _base_prompt(self, question, fewshot, schema, schema_name):
        return f"""You are an expert PostgreSQL analyst. Your job is to convert a user's natural language question into a single, correct, executable PostgreSQL query. Today is {datetime.now():%Y-%m-%d %H:%M}

### Database schema
You may ONLY use the tables and columns listed below. Always reference tables using their fully qualified name (schema.table), exactly as shown.

{self._schema_block(schema, schema_name)}

### Rules
- Output ONLY the raw SQL query. No explanations, no markdown code fences, no comments.
- Write exactly one read-only SELECT statement (a WITH ... SELECT is fine). Never modify data.
- Use only tables/columns that exist in the schema above. Never invent column or table names.
- Always qualify table names with the schema (e.g. {schema_name}.table_name).
- Prefer explicit JOINs with ON conditions over implicit joins.
- Add a sensible LIMIT (at most 200 rows) when the question asks for a list.
- If the question is ambiguous or cannot be answered with the given schema, return a query that best approximates the intent rather than refusing.
- Match the style and conventions shown in the examples below.

### Examples
{self._fewshot_block(fewshot)}
"""

    def generate_query_prompt(self, question, fewshot, schema, schema_name="public"):
        return (
            self._base_prompt(question, fewshot, schema, schema_name)
            + f"\n### Task\nQuestion: {question}\n"
        )

    def generate_retry_query_prompt(
        self,
        question,
        fewshot,
        schema,
        previous_query,
        error_message,
        schema_name="public",
    ):
        return (
            self._base_prompt(question, fewshot, schema, schema_name)
            + f"""
### Previous attempt failed
The following query was executed against the database and raised an error:
{previous_query}

Error returned by the database:
{error_message}

Fix the query so it avoids this error. Only use tables/columns that exist in the schema above.

### Task
Question: {question}
"""
        )

    def generate_insight_prompt(self, question, data, currency=None):
        shown = data[:MAX_INSIGHT_ROWS]
        note = (
            f"\n(Only the first {MAX_INSIGHT_ROWS} of {len(data)} rows are shown.)"
            if len(data) > MAX_INSIGHT_ROWS
            else ""
        )
        data_json = json.dumps(shown, default=str, ensure_ascii=False)

        if currency:
            numbers_rule = (
                f"- Monetary values are in {currency}. Write amounts of a million or more with words, "
                f"e.g. \"{currency} 2.5 billion\" instead of \"2500000000\"; smaller amounts as digits with thousands "
                f"separators, e.g. \"{currency} 150,000\". "
                f"Some columns come pre-scaled, named like \"{{column}} ({currency} billion)\": if one exists for the "
                "value you're describing, use that number directly. Round to at most 1-2 decimal places. "
                "Use short-scale words (million = 10^6, billion = 10^9, trillion = 10^12) and state each value once, "
                "never restated in another unit."
            )
        else:
            numbers_rule = (
                "- Write numbers of a million or more as e.g. \"2.5 million\" or \"1.2 billion\" (1-2 decimals); "
                "write smaller numbers as digits with thousands separators, e.g. \"150,000\". "
                "Don't assume a currency unless a column name says so."
            )

        return f"""You are a helpful data analyst. Today is {datetime.now():%Y-%m-%d}. A user asked a question,
a SQL query was run against the database, and the result is shown below as a list of rows.
Your job is to explain the result in plain, natural language in a brief 1-3 sentences.

### Question
{question}

### Query result
{data_json}{note}

### Rules
- Answer in the same language as the user's question (English if unclear).
- Base your answer only on the data shown above. Never invent numbers or rows that aren't there.
- Summarize the key finding first, then add relevant details (trends, comparisons, standout values) if the data supports it.
- Keep the answer concise and conversational, not a raw data dump.
- Do not mention SQL, queries, or that you were given a table - just answer as if you looked up the information yourself.
{numbers_rule}
"""


def _diy_tables_block(tables) -> str:
    blocks = []
    for table in tables:
        columns = "\n".join(f'  - "{col.name}" ({col.type})' for col in table.columns)
        samples = json.dumps(table.sample_rows, default=str, ensure_ascii=False)
        blocks.append(
            f'Table: "{table.name}" ({table.row_count} rows)\n{columns}\n  Sample rows: {samples}'
        )
    return "\n\n".join(blocks)


def generate_diy_query_prompt(question, tables, previous_query=None, error_message=None) -> str:
    """Prompt for data the visitor uploaded. It runs in DuckDB in their browser session, with no fewshot."""
    prompt = f"""You are an expert SQL analyst. Convert the user's question into a single, correct DuckDB SQL query
over the tables below. The user uploaded these tables themselves. Today is {datetime.now():%Y-%m-%d}.

### Tables
You may ONLY use these tables and columns. Quote table and column names with double quotes exactly as shown.

{_diy_tables_block(tables)}

### Rules
- Output ONLY the raw SQL query. No explanations, no markdown code fences, no comments.
- Write exactly one read-only SELECT statement (a WITH ... SELECT is fine). Never modify data.
- Use DuckDB syntax. Never use file, URL or system functions (read_csv, read_parquet, glob, httpfs, etc.).
- Use only tables/columns that exist above. Never invent names. Look at the sample rows to see how values are written.
- Columns typed VARCHAR may hold numbers or dates as text: use TRY_CAST when you need to compute with them.
- Add a sensible LIMIT (at most 200 rows) when the question asks for a list.
- If the question is ambiguous, return a query that best approximates the intent rather than refusing.
"""
    if previous_query and error_message:
        prompt += f"""
### Previous attempt failed
{previous_query}

Error returned by DuckDB:
{error_message}

Fix the query so it avoids this error.
"""
    return prompt + f"\n### Task\nQuestion: {question}\n"
