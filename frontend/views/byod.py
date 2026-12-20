"""Bring your own data: the visitor's files are loaded into an in-memory DuckDB that lives only in
their session. The backend writes the SQL from table names, column types and 3 sample rows per
table; the query itself runs here, so the data is never stored anywhere."""
import io
import json
import os
import re
import sqlite3
import tempfile
import threading

import duckdb
import pandas as pd
import streamlit as st

from common import (
    api,
    history_payload,
    out_of_questions,
    quota_reached_notice,
    render_assistant,
    render_history,
    set_remaining,
    sidebar_status,
)

MAX_FILE_MB = 20
MAX_TABLES = 30
MAX_COLUMNS = 100
MAX_RESULT_ROWS = 500
QUERY_TIMEOUT_S = 15
MAX_FIX_ATTEMPTS = 2  # extra tries after a failed query; these don't use up the daily quota

KEY = "messages_diy"
if KEY not in st.session_state:
    st.session_state[KEY] = []

sidebar_status()

st.title("Bring your own data")
st.caption(
    "Upload CSV, Excel or SQLite files and ask questions about them. Every file (or Excel sheet, or "
    "SQLite table) becomes a table you can query together."
)


# ------------------------------------------------------------------ loading files


def table_name(raw: str, taken: set[str]) -> str:
    name = re.sub(r"[^0-9a-zA-Z_]+", "_", raw).strip("_").lower() or "table"
    if name[0].isdigit():
        name = f"t_{name}"
    name, base, n = name[:60], name[:60], 2
    while name in taken:
        name, n = f"{base}_{n}", n + 1
    taken.add(name)
    return name


def read_csv(data: bytes) -> pd.DataFrame:
    for encoding in ("utf-8-sig", "latin-1"):
        try:
            return pd.read_csv(io.BytesIO(data), sep=None, engine="python", encoding=encoding)
        except UnicodeDecodeError:
            continue
    raise ValueError("Couldn't read this CSV file.")


def read_sqlite(data: bytes) -> dict[str, pd.DataFrame]:
    fd, path = tempfile.mkstemp(suffix=".db")
    os.close(fd)
    try:
        with open(path, "wb") as f:
            f.write(data)
        conn = sqlite3.connect(f"file:{path}?mode=ro", uri=True)
        try:
            names = [
                r[0]
                for r in conn.execute(
                    "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%' ORDER BY name"
                )
            ]
            return {n: pd.read_sql_query(f'SELECT * FROM "{n}"', conn) for n in names}
        finally:
            conn.close()
    except sqlite3.DatabaseError as e:
        raise ValueError("This isn't a valid SQLite database.") from e
    finally:
        os.remove(path)


def frames_from_file(name: str, data) -> dict[str, pd.DataFrame]:
    if isinstance(data, pd.DataFrame):  # already loaded (the sample data)
        return {name: data}
    stem, ext = os.path.splitext(name)
    ext = ext.lower()
    if ext == ".csv":
        return {stem: read_csv(data)}
    if ext == ".xlsx":
        sheets = pd.read_excel(io.BytesIO(data), sheet_name=None, engine="openpyxl")
        sheets = {k: v for k, v in sheets.items() if not v.empty}
        if len(sheets) == 1:
            return {stem: next(iter(sheets.values()))}
        return sheets
    if ext in (".db", ".sqlite", ".sqlite3"):
        return read_sqlite(data)
    raise ValueError(f"{name}: unsupported file type.")


def build_database(sources: list[tuple[str, bytes | pd.DataFrame]]):
    """Load everything into a fresh in-memory DuckDB, then lock it down: no file or network access."""
    con = duckdb.connect(":memory:")
    taken: set[str] = set()
    errors = []
    for filename, data in sources:
        try:
            frames = frames_from_file(filename, data)
        except Exception as e:  # noqa: BLE001 - show the visitor which file failed
            errors.append(f"**{filename}**: {e}")
            continue
        for raw, df in frames.items():
            if len(taken) >= MAX_TABLES:
                errors.append(f"Only the first {MAX_TABLES} tables were loaded.")
                break
            if df.shape[1] > MAX_COLUMNS:
                errors.append(f"**{raw}** has more than {MAX_COLUMNS} columns and was skipped.")
                continue
            df.columns = [str(c).strip() or f"column_{i + 1}" for i, c in enumerate(df.columns)]
            name = table_name(raw, taken)
            con.register("_upload", df)
            con.execute(f'CREATE TABLE "{name}" AS SELECT * FROM _upload')
            con.unregister("_upload")
    con.execute("SET enable_external_access = false")
    con.execute("SET lock_configuration = true")
    return con, errors


def describe(con) -> list[dict]:
    tables = []
    for (name,) in con.execute("SELECT table_name FROM information_schema.tables ORDER BY table_name").fetchall():
        columns = [
            {"name": c, "type": t}
            for c, t in con.execute(
                "SELECT column_name, data_type FROM information_schema.columns WHERE table_name = ? ORDER BY ordinal_position",
                [name],
            ).fetchall()
        ]
        row_count = con.execute(f'SELECT count(*) FROM "{name}"').fetchone()[0]
        sample = con.execute(f'SELECT * FROM "{name}" LIMIT 3').df()
        sample_rows = [
            {k: None if pd.isna(v) else str(v)[:100] for k, v in row.items()} for row in sample.to_dict("records")
        ]
        tables.append({"name": name, "row_count": row_count, "columns": columns, "sample_rows": sample_rows})
    return tables


def load(sources: list[tuple[str, bytes | pd.DataFrame]], label: str) -> None:
    con, errors = build_database(sources)
    st.session_state.diy = {"con": con, "tables": describe(con), "errors": errors, "label": label}
    st.session_state[KEY] = []


def sample_sources() -> list[tuple[str, pd.DataFrame]]:
    status, body = api("GET", "/dataset", timeout=60)
    if status != 200:
        raise RuntimeError("Couldn't load the sample database right now.")
    sources = []
    for t in body["tables"]:
        df = pd.DataFrame(t["rows"], columns=[c["name"] for c in t["columns"]])
        for col in t["columns"]:
            if col["type"].upper().startswith(("DATE", "TIMESTAMP")):
                df[col["name"]] = pd.to_datetime(df[col["name"]], errors="coerce")
        sources.append((t["name"], df))
    return sources


# ------------------------------------------------------------------ running a question


def run_sql(con, sql: str) -> pd.DataFrame:
    """Run on a cursor with a time limit. DuckDB stops a running query when interrupted."""
    cursor = con.cursor()
    timer = threading.Timer(QUERY_TIMEOUT_S, cursor.interrupt)
    timer.start()
    try:
        return cursor.sql(sql).limit(MAX_RESULT_ROWS + 1).df()
    except duckdb.InterruptException as e:
        raise RuntimeError(f"Query took longer than {QUERY_TIMEOUT_S} seconds. Make it simpler.") from e
    finally:
        timer.cancel()
        cursor.close()


def json_rows(df: pd.DataFrame) -> list[dict]:
    return json.loads(df.to_json(orient="records", date_format="iso", default_handler=str))


def answer(question_messages: list[dict]) -> dict:
    diy = st.session_state.diy
    payload = {"prompt": history_payload(question_messages), "tables": diy["tables"]}
    sql = error = None

    for attempt in range(MAX_FIX_ATTEMPTS + 1):
        if attempt:
            payload.update(previous_sql=sql, error=error)
        status_code, body = api("POST", "/diy/sql", json=payload)
        if status_code == 429:
            set_remaining(0)
            return {"status": "limit", "content": body["message"]}
        if status_code != 200:
            return {"status": "error", "content": body.get("message", "Something went wrong.")}
        set_remaining(body.get("remaining"))

        sql = body["sql"]
        if not body.get("valid"):
            error = body.get("error", "Invalid query")
            continue
        try:
            df = run_sql(diy["con"], sql)
            break
        except Exception as e:  # noqa: BLE001 - DuckDB errors go back to the LLM
            error = str(e).splitlines()[0][:500]
    else:
        return {"status": "failed", "sql": sql, "content": "Sorry, I couldn't build a working query. Try rephrasing your question."}

    truncated = len(df) > MAX_RESULT_ROWS
    df = df.head(MAX_RESULT_ROWS)
    if df.empty or df.isna().all().all():
        return {"status": "empty", "sql": sql, "content": "No data matched your question."}

    rows = json_rows(df)
    _, insight = api("POST", "/diy/insight", json={"prompt": payload["prompt"], "rows": rows[:50]})
    return {
        "status": "ok",
        "sql": sql,
        "table": rows,
        "truncated": truncated,
        "content": insight.get("insight") or "Here's what I found.",
    }


# ------------------------------------------------------------------ page

with st.container(border=True):
    files = st.file_uploader(
        f"Upload files (max {MAX_FILE_MB} MB each)",
        type=["csv", "xlsx", "db", "sqlite", "sqlite3"],
        accept_multiple_files=True,
    )
    c1, c2 = st.columns([1, 1])
    use_files = c1.button("Load my files", type="primary", disabled=not files, icon=":material/upload:", width="stretch")
    use_sample = c2.button("Or try it with the sample finance data", icon=":material/dataset:", width="stretch")
    st.caption(
        ":material/lock: Your files stay in this browser session's memory and are gone when you close the tab. "
        "To write the SQL, the AI only sees table names, column types and 3 sample rows per table; "
        "to summarise an answer it sees up to 50 result rows."
    )

if use_files and files:
    too_big = [f.name for f in files if f.size > MAX_FILE_MB * 1024 * 1024]
    if too_big:
        st.error(f"Too big (max {MAX_FILE_MB} MB): {', '.join(too_big)}")
    else:
        with st.spinner("Loading your files..."):
            load([(f.name, f.getvalue()) for f in files], ", ".join(f.name for f in files))
if use_sample:
    with st.spinner("Loading the sample data..."):
        try:
            load(sample_sources(), "sample finance data")
        except RuntimeError as e:
            st.error(str(e))

diy = st.session_state.get("diy")
if not diy:
    st.info("Upload a file or load the sample data to start asking questions.", icon=":material/arrow_upward:")
    st.stop()

for message in diy["errors"]:
    st.warning(message)
if not diy["tables"]:
    st.error("No tables could be loaded from these files.")
    st.stop()

with st.expander(f"Your tables ({len(diy['tables'])}) from {diy['label']}", expanded=not st.session_state[KEY]):
    for tab, table in zip(st.tabs([t["name"] for t in diy["tables"]]), diy["tables"]):
        with tab:
            st.caption(f"{table['row_count']:,} rows, {len(table['columns'])} columns")
            preview = diy["con"].execute(f'SELECT * FROM "{table["name"]}" LIMIT 200').df()
            st.dataframe(preview, hide_index=True, width="stretch", height=260)

with st.sidebar:
    st.divider()
    if st.button("Clear conversation", disabled=not st.session_state[KEY], icon=":material/delete:", key="clear_diy"):
        st.session_state[KEY] = []
        st.rerun()

messages = st.session_state[KEY]
render_history(messages, "diy")

if out_of_questions():
    quota_reached_notice()

question = st.chat_input("Ask something about your data...", disabled=out_of_questions())
if question and not out_of_questions():
    question = question.strip()
    messages.append({"role": "user", "content": question})
    with st.chat_message("user"):
        st.markdown(question)
    with st.chat_message("assistant"):
        with st.spinner("Writing and running the query..."):
            reply = {"role": "assistant", **answer(messages)}
        render_assistant(reply, f"diy_{len(messages)}")
    messages.append(reply)
    st.rerun()

