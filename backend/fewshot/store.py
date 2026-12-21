import os
import re

FEWSHOT_SCHEMA = os.getenv("FEWSHOT_SCHEMA", "fewshot")
if not re.fullmatch(r"[a-z_][a-z0-9_]*", FEWSHOT_SCHEMA):
    raise RuntimeError("FEWSHOT_SCHEMA harus huruf kecil/angka/underscore")
FEWSHOT_TABLE = f"{FEWSHOT_SCHEMA}.examples"

# pgvector di supabase ada di schema extensions
VECTOR_SEARCH_PATH = f"{FEWSHOT_SCHEMA}, extensions, public"


def to_pgvector(values: list[float]) -> str:
    return "[" + ",".join(repr(float(v)) for v in values) + "]"
