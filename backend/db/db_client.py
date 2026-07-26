from sqlalchemy import create_engine, inspect
from dotenv import load_dotenv
import os

load_dotenv()

class Database:

    def __init__(self):

        self.engine = create_engine(os.getenv("DATABASE_URL"))
        self.schema_name = os.getenv("DB_SCHEMA", "public")

    def get_engine(self):

        return self.engine

    def get_schema(self):

        inspector = inspect(self.engine)
        schema = {}

        for table_name in inspector.get_table_names(schema=self.schema_name):
            columns = inspector.get_columns(table_name, schema=self.schema_name)
            schema[table_name] = [
                {"name": col["name"], "type": str(col["type"])}
                for col in columns
            ]

        return schema