import streamlit as st

from common import ensure_visitor

st.set_page_config(page_title="Text-to-SQL", page_icon="💬", layout="wide")
ensure_visitor()

pages = [
    st.Page("views/chat.py", title="Ask the sample data", icon=":material/chat:", default=True),
    st.Page("views/explore.py", title="Explore the data", icon=":material/table_view:", url_path="explore"),
    st.Page("views/byod.py", title="Bring your own data", icon=":material/upload_file:", url_path="your-data"),
]

st.navigation(pages, position="sidebar").run()
