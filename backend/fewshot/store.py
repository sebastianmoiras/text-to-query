"""Fewshot examples (question -> SQL) stored with pgvector in the same Postgres database.

They live in their own schema (FEWSHOT_SCHEMA, default "fewshot"), not in the data schema,
so the LLM never sees this table as something to query.
"""
import os
import re

FEWSHOT_SCHEMA = os.getenv("FEWSHOT_SCHEMA", "fewshot")
if not re.fullmatch(r"[a-z_][a-z0-9_]*", FEWSHOT_SCHEMA):
    raise RuntimeError("FEWSHOT_SCHEMA harus huruf kecil/angka/underscore")
FEWSHOT_TABLE = f"{FEWSHOT_SCHEMA}.examples"

# Supabase installs pgvector into the "extensions" schema; this makes the vector type and
# the <=> operator resolvable whichever schema it ended up in.
VECTOR_SEARCH_PATH = f"{FEWSHOT_SCHEMA}, extensions, public"


def to_pgvector(values: list[float]) -> str:
    """pgvector's text format, e.g. '[0.1,0.2]', so no extra driver adapter is needed."""
    return "[" + ",".join(repr(float(v)) for v in values) + "]"
