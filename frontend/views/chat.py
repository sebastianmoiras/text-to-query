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

EXAMPLE_QUESTIONS = [
    "What was our total revenue in 2023?",
    "What's the Marketing budget for Q4 2024?",
    "How much has Engineering spent in 2024 so far?",
    "Which 5 departments spent the most last year?",
]

KEY = "messages_sample"
if KEY not in st.session_state:
    st.session_state[KEY] = []
messages = st.session_state[KEY]

sidebar_status()

st.title("Text-to-SQL Chat")
st.caption(
    "Ask questions about a sample company's finances in plain language. An AI writes the SQL, "
    "runs it read-only against a PostgreSQL database, and explains the result."
)
st.page_link("views/explore.py", label="Not sure what's in the data? Explore the tables first", icon=":material/table_view:")

with st.sidebar:
    st.subheader("Try asking")
    for example in EXAMPLE_QUESTIONS:
        if st.button(example, key=f"ex_{example}", disabled=out_of_questions(), width="stretch"):
            st.session_state.pending_question = example

    st.divider()
    if st.button("Clear conversation", disabled=not messages, icon=":material/delete:"):
        st.session_state[KEY] = []
        st.rerun()

render_history(messages, "sample")

if out_of_questions():
    quota_reached_notice()

question = st.chat_input("Ask something about the data...", disabled=out_of_questions())
if not question:
    question = st.session_state.pop("pending_question", None)

if question and not out_of_questions():
    question = question.strip()
    messages.append({"role": "user", "content": question})
    with st.chat_message("user"):
        st.markdown(question)

    with st.chat_message("assistant"):
        with st.spinner("Writing and running the query..."):
            status_code, result = api("POST", "/retrieval", json={"prompt": history_payload(messages)})

        if status_code == 429:
            set_remaining(0)
            reply = {"role": "assistant", "status": "limit", "content": result["message"]}
        elif status_code == 200 or result.get("status") in ("ok", "empty", "failed"):
            status = result.get("status", "error")
            reply = {
                "role": "assistant",
                "status": status,
                "content": (result.get("insight") or "Here's what I found.") if status == "ok" else result.get("message", "Something went wrong."),
                "table": result.get("table") if status == "ok" else None,
                "sql": result.get("sql"),
                "truncated": result.get("truncated", False),
            }
            set_remaining(result.get("remaining"))
        else:
            reply = {"role": "assistant", "status": "error", "content": result.get("message", "Something went wrong.")}

        render_assistant(reply, f"sample_{len(messages)}")

    # Failed turns stay visible in the UI; history_payload() keeps them out of the LLM context.
    messages.append(reply)
    st.rerun()
