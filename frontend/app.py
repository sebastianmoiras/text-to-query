import streamlit as st
import requests

API_URL = "http://127.0.0.1:8000/retrieval"

st.title("Text-to-SQL Chat")

if "messages" not in st.session_state:
    st.session_state.messages = []

for message in st.session_state.messages:
    with st.chat_message(message["role"]):
        st.markdown(message["content"])

if question := st.chat_input("Ask some question..."):
    st.session_state.messages.append({"role": "user", "content": question})
    with st.chat_message("user"):
        st.markdown(question)

    response = requests.post(API_URL, json={"prompt": st.session_state.messages})
    table = response.json()["table"]

    st.session_state.messages.append({"role": "assistant", "content": table})
    with st.chat_message("assistant"):
        st.markdown(table)
