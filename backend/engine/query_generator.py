from backend.llm.llm_client import LLM
from backend.db.db_client import Database
from backend.prompt.prompts import PromptHandler

def get_query(
    question,
    fewshot
):
    
    cls_llm = LLM()
    llm = cls_llm.get_llm()
    
    cls_db = Database()
    schema = cls_db.get_schema()
    
    prompt_handler = PromptHandler()
    prompt = prompt_handler.generate_query_prompt(
        question=question,
        fewshot=fewshot, 
        schema=schema
    )
    
    query = llm.invoke(prompt)
    
    return query.content