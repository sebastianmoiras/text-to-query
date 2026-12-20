import io
import os
import sqlite3
import tempfile

import pandas as pd
import streamlit as st

from common import api, sidebar_status

sidebar_status()

st.title("Explore the data")
st.caption(
    "This is the made-up financial data of a sample company that the chat answers questions about. "
    "Browse the tables to see what you can ask, sort and search them yourself, or download the whole "
    "database and try it on **Bring your own data**."
)


@st.cache_data(ttl=600, show_spinner="Loading the sample database...")
def load_dataset() -> dict | None:
    status, body = api("GET", "/dataset", timeout=60)
    return body if status == 200 else None


def to_frame(table: dict) -> pd.DataFrame:
    df = pd.DataFrame(table["rows"], columns=[c["name"] for c in table["columns"]])
    for col in table["columns"]:
        kind = col["type"].upper()
        if kind.startswith(("DATE", "TIMESTAMP")):
            df[col["name"]] = pd.to_datetime(df[col["name"]], errors="coerce")
    return df


@st.cache_data(show_spinner=False)
def excel_bytes(frames: dict[str, pd.DataFrame]) -> bytes:
    buffer = io.BytesIO()
    with pd.ExcelWriter(buffer, engine="openpyxl") as writer:
        for name, df in frames.items():
            df.to_excel(writer, sheet_name=name[:31], index=False)
    return buffer.getvalue()


@st.cache_data(show_spinner=False)
def sqlite_bytes(frames: dict[str, pd.DataFrame]) -> bytes:
    fd, path = tempfile.mkstemp(suffix=".db")
    os.close(fd)
    try:
        with sqlite3.connect(path) as conn:
            for name, df in frames.items():
                df.to_sql(name, conn, index=False)
        conn.close()
        with open(path, "rb") as f:
            return f.read()
    finally:
        os.remove(path)


data = load_dataset()
if not data:
    st.error("Couldn't load the sample database right now. Please try again in a moment.")
    if st.button("Retry"):
        load_dataset.clear()
        st.rerun()
    st.stop()

tables = data["tables"]
frames = {t["name"]: to_frame(t) for t in tables}

c1, c2, c3 = st.columns(3)
c1.metric("Tables", len(tables))
c2.metric("Rows", f"{sum(t['row_count'] for t in tables):,}")
c3.metric("Currency", data.get("currency", "IDR"))

st.markdown("**Download the whole database**")

d1, d2, _ = st.columns([1, 1, 1])
d1.download_button(
    "Excel (.xlsx)",
    excel_bytes(frames),
    file_name="sample_finance.xlsx",
    mime="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
    icon=":material/download:",
    width="stretch",
)
d2.download_button(
    "SQLite (.db)",
    sqlite_bytes(frames),
    file_name="sample_finance.db",
    mime="application/vnd.sqlite3",
    icon=":material/download:",
    width="stretch",
)

st.divider()

for tab, table in zip(st.tabs([t["name"] for t in tables]), tables):
    with tab:
        df = frames[table["name"]]
        shown = f"all {table['row_count']:,} rows" if len(df) == table["row_count"] else f"the first {len(df):,} of {table['row_count']:,} rows"
        st.caption(f"`{data['schema']}.{table['name']}`: showing {shown}. Click a column header to sort, or use the search icon above the table.")

        left, right = st.columns([1, 3])
        with left:
            st.markdown("**Columns**")
            st.dataframe(
                pd.DataFrame(table["columns"]).rename(columns={"name": "Column", "type": "Type"}),
                hide_index=True,
                width="stretch",
            )
        with right:
            st.markdown("**Data**")
            st.dataframe(df, hide_index=True, width="stretch", height=420)
