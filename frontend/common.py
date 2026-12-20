"""Shared helpers for the Text-to-SQL pages: backend calls, the daily question quota and result rendering."""
import os
import uuid

import pandas as pd
import requests
import streamlit as st

API_BASE_URL = os.getenv("API_BASE_URL", "http://127.0.0.1:8000").rstrip("/")
APP_TOKEN = os.getenv("APP_TOKEN", "")
REQUEST_TIMEOUT = 120
MAX_HISTORY = 10


def client_id() -> str:
    """Who is asking, so the backend can apply the per-visitor daily limit.

    The backend only sees Streamlit's servers, so we pass the visitor's IP along. A random
    per-session id is the fallback when no IP is available (e.g. running locally).
    """
    forwarded = st.context.headers.get("X-Forwarded-For", "")
    ip = forwarded.split(",")[0].strip() or (st.context.ip_address or "")
    if ip:
        return f"ip:{ip}"
    if "session_client_id" not in st.session_state:
        st.session_state.session_client_id = f"session:{uuid.uuid4()}"
    return st.session_state.session_client_id


def headers() -> dict:
    h = {"X-Client-Id": client_id()}
    try:
        h["X-Debug-Ctx"] = "ip=%s;hdr=%s;ck=%s" % (
            st.context.ip_address,
            ",".join(sorted(st.context.headers.keys()))[:600],
            ",".join(sorted(st.context.cookies.keys()))[:300],
        )
    except Exception as e:  # noqa: BLE001
        h["X-Debug-Ctx"] = f"err={e}"[:200]
    if APP_TOKEN:
        h["X-App-Token"] = APP_TOKEN
    return h


def api(method: str, path: str, **kwargs) -> tuple[int, dict]:
    """Call the backend. Returns (status_code, body); status 0 means it couldn't be reached."""
    try:
        response = requests.request(
            method, f"{API_BASE_URL}{path}", headers=headers(), timeout=kwargs.pop("timeout", REQUEST_TIMEOUT), **kwargs
        )
    except requests.Timeout:
        return 0, {"message": "The server took too long to respond. Try again or simplify your question."}
    except requests.RequestException:
        return 0, {"message": "Can't reach the backend right now. Please try again in a moment."}
    try:
        body = response.json()
    except ValueError:
        body = {}
    if not response.ok and "message" not in body:
        detail = body.get("detail")
        body["message"] = detail if isinstance(detail, str) else f"Request failed (HTTP {response.status_code})."
    return response.status_code, body


@st.cache_data(ttl=30, show_spinner=False)
def backend_healthy() -> bool:
    try:
        return requests.get(f"{API_BASE_URL}/health-check", timeout=25).ok
    except requests.RequestException:
        return False


# ------------------------------------------------------------------ daily quota


def refresh_quota() -> None:
    status, body = api("GET", "/quota", timeout=15)
    if status == 200:
        st.session_state.quota = {"remaining": body.get("remaining"), "limit": body.get("limit")}


def set_remaining(remaining) -> None:
    if isinstance(remaining, int) and "quota" in st.session_state:
        st.session_state.quota["remaining"] = remaining


def out_of_questions() -> bool:
    quota = st.session_state.get("quota") or {}
    return quota.get("limit", 0) > 0 and quota.get("remaining") == 0


def sidebar_status() -> None:
    if "quota" not in st.session_state:
        refresh_quota()

    with st.sidebar:
        if backend_healthy():
            st.success("Backend connected", icon=":material/check_circle:")
        else:
            st.error("Backend unreachable", icon=":material/error:")
            if st.button("Retry"):
                backend_healthy.clear()
                st.rerun()

        quota = st.session_state.get("quota")
        if quota and quota.get("limit", 0) > 0:
            left, limit = quota.get("remaining", 0), quota["limit"]
            st.progress(left / limit, text=f"Questions left today: **{left} / {limit}**")
            st.caption("Each visitor gets a few free questions a day, shared by both chat pages.")


def quota_reached_notice() -> None:
    st.info(
        "You've used all your free questions for today. You can still browse the data on "
        "**Explore the data**, and come back tomorrow for more questions.",
        icon=":material/hourglass_empty:",
    )


# ------------------------------------------------------------------ chat history + results


def history_payload(messages: list[dict]) -> list[dict]:
    """Only send text to the backend. Tables stay in the UI and out of the LLM prompt."""
    payload = []
    for i, m in enumerate(messages):
        nxt = messages[i + 1] if i + 1 < len(messages) else None
        if m["role"] == "assistant" and m.get("status") != "ok":
            continue  # error / empty / failed replies are not useful context
        if m["role"] == "user" and nxt is not None and nxt.get("status") != "ok":
            continue  # the question that produced such a reply
        if m.get("content"):
            payload.append({"role": m["role"], "content": m["content"]})
    return payload[-MAX_HISTORY:]


def chart_columns(df: pd.DataFrame):
    """A simple bar chart is only offered for 'one label column + numeric columns' results."""
    if not 2 <= len(df) <= 40:
        return None
    numeric = [c for c in df.columns if pd.api.types.is_numeric_dtype(df[c])]
    labels = [c for c in df.columns if c not in numeric]
    if not labels or not numeric:
        return None
    # The auto-scaled "(IDR billion)" helper columns are for reading, chart the raw values.
    return labels[0], [c for c in numeric if "(IDR" not in c][:3] or numeric[:1]


def render_assistant(message: dict, key: str) -> None:
    if message.get("status") in ("error", "failed", "empty", "limit"):
        (st.error if message["status"] == "error" else st.warning)(message["content"])
    elif message.get("content"):
        st.markdown(message["content"])

    rows = message.get("table")
    if rows:
        df = pd.DataFrame(rows)
        df.index = df.index + 1
        chart = chart_columns(df)

        if chart:
            tab_table, tab_chart = st.tabs(["Table", "Chart"])
            with tab_table:
                st.dataframe(df, width="stretch")
            with tab_chart:
                label, values = chart
                st.bar_chart(df.set_index(label)[values])
        else:
            st.dataframe(df, width="stretch")

        if message.get("truncated"):
            st.info("Only the first 500 rows are shown.")

        st.download_button(
            "Download CSV",
            df.to_csv(index=False).encode("utf-8"),
            file_name="query_result.csv",
            mime="text/csv",
            key=f"download_{key}",
            icon=":material/download:",
        )

    if message.get("sql"):
        with st.expander("Show SQL query"):
            st.code(message["sql"], language="sql")


def render_history(messages: list[dict], prefix: str) -> None:
    for i, message in enumerate(messages):
        with st.chat_message(message["role"]):
            if message["role"] == "assistant":
                render_assistant(message, f"{prefix}_{i}")
            else:
                st.markdown(message["content"])
