# Entrypoint for Vercel, which looks for a FastAPI `app` in a root-level app.py.
# Locally you can still run: uvicorn backend.main:app --reload
from backend.main import app  # noqa: F401
