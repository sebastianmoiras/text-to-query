import os
from functools import lru_cache

from dotenv import load_dotenv
from langchain_openai import ChatOpenAI

load_dotenv()


class LLM:

    def __init__(self):
        api_key = os.getenv("OPENAI_API_KEY")
        if not api_key:
            raise RuntimeError("OPENAI_API_KEY belum diset di environment / .env")

        self.llm = _build_llm(api_key, os.getenv("OPENAI_MODEL", "gpt-4o"))

    def get_llm(self):
        return self.llm


@lru_cache(maxsize=2)
def _build_llm(api_key: str, model: str) -> ChatOpenAI:
    # temperature=0 so the same question yields the same SQL; timeout/retries so a slow
    # upstream call fails clearly instead of hanging the request.
    return ChatOpenAI(model=model, api_key=api_key, temperature=0, timeout=60, max_retries=2)
