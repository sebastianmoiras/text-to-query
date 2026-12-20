import os
from functools import lru_cache

from dotenv import load_dotenv
from langchain_openai import ChatOpenAI, OpenAIEmbeddings

load_dotenv()

# The fewshot table column is vector(EMBEDDING_DIMENSIONS): changing the model or the
# dimensions means re-running `python -m backend.fewshot.seed`.
EMBEDDING_MODEL = os.getenv("EMBEDDING_MODEL", "text-embedding-3-small")
EMBEDDING_DIMENSIONS = 1536


def _api_key() -> str:
    api_key = os.getenv("OPENAI_API_KEY")
    if not api_key:
        raise RuntimeError("OPENAI_API_KEY is not set in the environment / .env")
    return api_key


class LLM:

    def __init__(self):
        self.llm = _build_llm(_api_key(), os.getenv("OPENAI_MODEL", "gpt-4o"))

    def get_llm(self):
        return self.llm


def get_embeddings() -> OpenAIEmbeddings:
    return _build_embeddings(_api_key(), EMBEDDING_MODEL)


@lru_cache(maxsize=2)
def _build_embeddings(api_key: str, model: str) -> OpenAIEmbeddings:
    return OpenAIEmbeddings(
        model=model, api_key=api_key, dimensions=EMBEDDING_DIMENSIONS, timeout=30, max_retries=2
    )


@lru_cache(maxsize=2)
def _build_llm(api_key: str, model: str) -> ChatOpenAI:
    # temperature=0 so the same question yields the same SQL; timeout/retries so a slow
    # upstream call fails clearly instead of hanging the request.
    return ChatOpenAI(model=model, api_key=api_key, temperature=0, timeout=60, max_retries=2)
