from backend.llm.llm_client import LLM
from backend.prompt.prompts import PromptHandler


def get_insight(prompt, data):
    llm = LLM().get_llm()

    question = prompt[-1].content

    insight_prompt = PromptHandler().generate_insight_prompt(
        question=question,
        data=data,
        currency="IDR",
    )

    return llm.invoke(insight_prompt).content
