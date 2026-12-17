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

    def generate_insight_prompt(self, question, data):
        shown = data[:MAX_INSIGHT_ROWS]
        note = (
            f"\n(Only the first {MAX_INSIGHT_ROWS} of {len(data)} rows are shown.)"
            if len(data) > MAX_INSIGHT_ROWS
            else ""
        )
        data_json = json.dumps(shown, default=str, ensure_ascii=False)

        return f"""You are a helpful data analyst. Today is {datetime.now():%Y-%m-%d}. A user asked a question,
a SQL query was run against the database, and the result is shown below as a list of rows.
Your job is to explain the result in plain, natural language in a brief 1-3 sentences.

### Question
{question}

### Query result
{data_json}{note}

### Rules
- Answer in Bahasa Indonesia.
- Base your answer only on the data shown above. Never invent numbers or rows that aren't there.
- Summarize the key finding first, then add relevant details (trends, comparisons, standout values) if the data supports it.
- Keep the answer concise and conversational, not a raw data dump.
- Do not mention SQL, queries, or that you were given a table - just answer as if you looked up the information yourself.
- When stating large numbers (especially monetary values), use Indonesian units instead of raw digits: ribu (thousand), juta (million), miliar (billion), triliun (trillion). Some columns already come pre-scaled, named like "{{column}} (IDR Miliar)" or "{{column}} (IDR Juta)" - if one exists for the value you're describing, use that number directly instead of recomputing from the raw column. Otherwise convert the raw number yourself, e.g. "Rp 2,5 miliar" instead of "Rp 2500000000". Round to at most 1-2 decimal places.
"""
