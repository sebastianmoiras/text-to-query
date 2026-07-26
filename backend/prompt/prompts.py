class PromptHandler:

    def generate_query_prompt(
        self,
        question,
        fewshot,
        schema,
        schema_name="texttosql"
    ):

        schema_block = "\n".join(
            f"Table: {schema_name}.{table_name}\n"
            + "\n".join(f"  - {col['name']} ({col['type']})" for col in columns)
            for table_name, columns in schema.items()
        )

        fewshot_block = "\n\n".join(
            f"Question: {example['input']}\nSQL: {example['query']}"
            for example in fewshot
        )

        return f"""You are an expert PostgreSQL analyst. Your job is to convert a user's natural language question into a single, correct, executable PostgreSQL query.

        ### Database schema
        You may ONLY use the tables and columns listed below. Always reference tables using their fully qualified name (schema.table), exactly as shown.

        {schema_block}

        ### Rules
        - Output ONLY the raw SQL query. No explanations, no markdown code fences, no comments.
        - Use only tables/columns that exist in the schema above. Never invent column or table names.
        - Always qualify table names with the schema (e.g. {schema_name}.table_name).
        - Prefer explicit JOINs with ON conditions over implicit joins.
        - If the question is ambiguous or cannot be answered with the given schema, return a query that best approximates the intent rather than refusing.
        - Match the style and conventions shown in the examples below.

        ### Examples
        {fewshot_block}

        ### Task
        Question: {question}
        """
