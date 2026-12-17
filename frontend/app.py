import os

import pandas as pd
import requests
import streamlit as st

API_BASE_URL = os.getenv("API_BASE_URL", "http://127.0.0.1:8000").rstrip("/")
REQUEST_TIMEOUT = 120
MAX_HISTORY = 10

EXAMPLE_QUESTIONS = [
    "Berapa revenue kita tahun 2023?",
    "Alokasi budget divisi Marketing Q4 2024 berapa?",
    "Pengeluaran departemen Engineering tahun 2024 sudah berapa?",
]

st.set_page_config(page_title="Text-to-SQL Chat", page_icon="💬", layout="wide")
st.title("Text-to-SQL Chat")
st.caption("Tanya data keuangan dengan bahasa sehari-hari. Query SQL dibuat otomatis dan hanya membaca data.")

if "messages" not in st.session_state:
    st.session_state.messages = []


@st.cache_data(ttl=30, show_spinner=False)
def backend_healthy() -> bool:
    try:
        return requests.get(f"{API_BASE_URL}/health-check", timeout=5).ok
    except requests.RequestException:
        return False


def history_payload() -> list[dict]:
    """Only send text to the backend. Tables stay in the UI and out of the LLM prompt."""
    messages = st.session_state.messages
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


def ask_backend(question: str) -> dict:
    payload = history_payload()
    try:
        response = requests.post(
            f"{API_BASE_URL}/retrieval", json={"prompt": payload}, timeout=REQUEST_TIMEOUT
        )
    except requests.Timeout:
        return {"status": "error", "message": "Server terlalu lama merespons. Coba lagi atau sederhanakan pertanyaan."}
    except requests.RequestException:
        return {"status": "error", "message": f"Tidak bisa terhubung ke backend di {API_BASE_URL}. Pastikan backend sudah jalan."}

    try:
        body = response.json()
    except ValueError:
        return {"status": "error", "message": f"Respons backend tidak valid (HTTP {response.status_code})."}

    if response.status_code == 422:
        return {"status": "error", "message": str(body.get("detail", "Input tidak valid."))}
    if not response.ok:
        return {"status": "error", "message": body.get("message") or body.get("detail") or f"Error HTTP {response.status_code}"}
    return body


def chart_columns(df: pd.DataFrame):
    """A simple bar chart is only offered for 'one label column + numeric columns' results."""
    if not 2 <= len(df) <= 40:
        return None
    numeric = [c for c in df.columns if pd.api.types.is_numeric_dtype(df[c])]
    labels = [c for c in df.columns if c not in numeric]
    if len(labels) < 1 or not numeric:
        return None
    # Prefer the raw value over the auto-scaled "(IDR Miliar)" helper column's sibling, keep both out of the way.
    return labels[0], [c for c in numeric if "(IDR" not in c][:3] or numeric[:1]


def render_assistant(message: dict, index: int):
    if message.get("status") in ("error", "failed", "empty"):
        (st.error if message["status"] == "error" else st.warning)(message["content"])
    elif message.get("content"):
        st.markdown(message["content"])

    rows = message.get("table")
    if rows:
        df = pd.DataFrame(rows)
        df.index = df.index + 1
        chart = chart_columns(df)

        if chart:
            tab_table, tab_chart = st.tabs(["Tabel", "Grafik"])
            with tab_table:
                st.dataframe(df, width="stretch")
            with tab_chart:
                label, values = chart
                st.bar_chart(df.set_index(label)[values])
        else:
            st.dataframe(df, width="stretch")

        if message.get("truncated"):
            st.info("Hasil dipotong: hanya 500 baris pertama yang ditampilkan.")

        st.download_button(
            "Unduh CSV",
            df.to_csv(index=False).encode("utf-8"),
            file_name="hasil_query.csv",
            mime="text/csv",
            key=f"download_{index}",
        )

    if message.get("sql"):
        with st.expander("Lihat query SQL"):
            st.code(message["sql"], language="sql")


with st.sidebar:
    st.subheader("Status")
    if backend_healthy():
        st.success("Backend terhubung")
    else:
        st.error("Backend tidak terjangkau")
        st.caption(f"Mencoba: {API_BASE_URL}")
        if st.button("Cek ulang"):
            backend_healthy.clear()
            st.rerun()

    st.subheader("Contoh pertanyaan")
    for example in EXAMPLE_QUESTIONS:
        if st.button(example, key=f"ex_{example}"):
            st.session_state.pending_question = example

    st.divider()
    if st.button("Hapus percakapan", disabled=not st.session_state.messages):
        st.session_state.messages = []
        st.rerun()


for i, message in enumerate(st.session_state.messages):
    with st.chat_message(message["role"]):
        if message["role"] == "assistant":
            render_assistant(message, i)
        else:
            st.markdown(message["content"])

question = st.chat_input("Tanyakan sesuatu tentang data...")
if not question:
    question = st.session_state.pop("pending_question", None)

if question:
    question = question.strip()

    st.session_state.messages.append({"role": "user", "content": question})
    with st.chat_message("user"):
        st.markdown(question)

    with st.chat_message("assistant"):
        with st.spinner("Membuat dan menjalankan query..."):
            result = ask_backend(question)

        status = result.get("status", "error")
        if status == "ok":
            content = result.get("insight") or "Berikut hasilnya."
        else:
            content = result.get("message", "Terjadi kesalahan.")

        assistant_message = {
            "role": "assistant",
            "content": content,
            "status": status,
            "table": result.get("table") if status == "ok" else None,
            "sql": result.get("sql"),
            "truncated": result.get("truncated", False),
        }
        render_assistant(assistant_message, len(st.session_state.messages))

    # Failed turns stay visible in the UI; history_payload() keeps them out of the LLM context.
    st.session_state.messages.append(assistant_message)
