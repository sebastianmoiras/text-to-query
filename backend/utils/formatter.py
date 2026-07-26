def to_markdown_table(rows: list[dict]) -> str:

    if not rows:
        return "No results."

    headers = list(rows[0].keys())
    header_line = "| " + " | ".join(headers) + " |"
    separator_line = "| " + " | ".join("---" for _ in headers) + " |"
    row_lines = [
        "| " + " | ".join(str(row[h]) for h in headers) + " |"
        for row in rows
    ]

    return "\n".join([header_line, separator_line, *row_lines])
