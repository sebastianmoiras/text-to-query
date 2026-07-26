from langchain_openai import ChatOpenAI
from dotenv import load_dotenv
import os

load_dotenv()

class LLM:
    
    def __init__(self):
        
        self.llm = ChatOpenAI(
            model="gpt-4o",
            api_key=os.getenv("OPENAI_API_KEY")
        )
        
    def get_llm(self):
        
        return self.llm