from llama_cpp import Llama
import os

MODEL_PATH = "./Qwen2.5-3B-Instruct-Q4_K_S.gguf"
llm = Llama(model_path=MODEL_PATH, n_ctx=2048, verbose=False)


def get_schema() -> str:
    if os.path.exists("schema_subset.sql"):
        with open("schema_subset.sql", "r") as f:
            return f.read()
    return "-- Schema file not found."


def _build_prompt(user_question: str) -> str:
    schema = get_schema()
    system_rules = """You are a PostgreSQL expert. Follow these rules strictly:
1. ALIASING: You MUST prefix every column with a table alias (e.g., A.ID, AD.ID, C.county_name).
2. AGGREGATION: If the question asks for a single 'Average' or 'Total', do NOT use GROUP BY.
3. MOST COMMON: Use: SELECT [name] FROM ... GROUP BY [name] ORDER BY COUNT(*) DESC LIMIT 1.
4. DENIALS: Link ApplicationDenial (AD) to Application (A) on AD.ID = A.ID.
5. AGENCY BRIDGE: To get Agency names, join: Application(A) -> Institution(I) -> Agency(AG).
6. COUNTY NAMES: 'county_name' is ONLY in the 'County' table. Join Application -> Location -> County.
7. NO EXTRA MATH: Do not add '* 0.75' or other logic unless explicitly asked.
8. OUTPUT: Raw SQL starting with SELECT.
9. Make sure all the tables and attributes are spelled correctly. Triple check always at least. Make sure for deny or denials, the column name is denial.
10. Generate two sql statements independently and make sure they are correct. This is how you check.
"""
    prompt = f"""<|im_start|>system
                {system_rules}

                SCHEMA:
                {schema}
                <|im_end|>
                <|im_start|>user
                {user_question}<|im_end|>
                <|im_start|>assistant
                SELECT"""
    return prompt


def _call_llm(prompt: str) -> tuple[str, str]:
    """Returns (raw_llm_output, cleaned_sql)."""
    response = llm(prompt, max_tokens=450, stop=[";", "<|im_end|>"], echo=False)
    raw = "SELECT " + response["choices"][0]["text"].strip()
    cleaned = raw.replace("```sql", "").replace("```", "").strip()
    if not cleaned.endswith(";"):
        cleaned += ";"
    return raw, cleaned


def generate_sql(user_question: str) -> str:
    _, sql = _call_llm(_build_prompt(user_question))
    return sql


def generate_sql_verbose(user_question: str) -> tuple[str, str]:
    """Returns (raw_llm_output, cleaned_sql)."""
    return _call_llm(_build_prompt(user_question))


if __name__ == "__main__":
    test_cases = [
        "Which county name has the highest total loan amount for 'Refinancing' purposes?",
        "What is the average applicant income for loans handled by the 'Department of Housing and Urban Development'?",
        "How many applications for 'Home improvement' were denied for 'Collateral'?",
        "What is the most common property type name for applicants who identify as 'Asian'?",
        "What is the average rate spread for applications that were 'Secured by a first lien'?",
        "List the top 5 counties by the number of 'FHA-insured' loan applications.",
        "How many 'Male' applicants were denied for 'Credit application incomplete'?",
        "What is the total loan value for properties categorized as 'One-to-four family dwelling'?",
        "Which agency handled the highest number of applications in 'Essex County'?",
        "What is the average income of applicants whose ethnicity is 'Not Hispanic or Latino'?",
        "How many applications were for 'Conventional' loans with a loan amount over 750?",
        "What is the most common denial reason name for 'Female' applicants in 'Hudson County'?",
        "What is the average loan amount for applications where the property was 'Not owner-occupied as a principal dwelling'?",
        "Which property type name has the lowest average rate spread?",
        "How many applications were handled by an agency with the abbreviation 'FDIC'?",
        "What is the total number of applications for 'Home purchase' that were 'Secured by a junior lien'?",
        "List the average applicant income for each agency name.",
        "What is the most common applicant sex name for 'VA-guaranteed' loans?",
        "Which county name has the highest average loan-to-income ratio?",
        "How many applications were denied where the primary denial reason was 'Unverifiable information'?",
    ]

    print("--- Tests ---")
    for q in test_cases:
        print(f"\nQ: {q}\nSQL: {generate_sql(q)}")
