# CS336 Project 3 — Text-to-SQL with Local LLM

Ask a question in plain English, get a PostgreSQL query run against the Rutgers HMDA mortgage database.

## Setup

Requires [uv](https://docs.astral.sh/uv/).

```bash
uv sync
```

### Run `get_model.sh` to get model file
```bash
chmod +x get_model.sh
./get_model.sh
```
The model file (`Qwen2.5-3B-Instruct-Q4_K_S.gguf`) must be in the project root.  
Download from HuggingFace: `Qwen/Qwen2.5-3B-Instruct` (GGUF Q4_K_S variant).

## Usage

### Generate SQL from a natural language question

```python
from generate_sql import generate_sql

sql = generate_sql("Which county has the highest total loan amount for refinancing?")
print(sql)
```

### Run a SQL query against the iLab database

```python
from ilab_script import query_database

df = query_database("SELECT 1;", netid="your_netid")
print(df)
```

Or from the command line (will prompt for password):

```bash
uv run python ilab_script.py "SELECT 1;" your_netid
```

### Quick test of ilab_script on its own

```bash
uv run python ilab_script.py "SELECT 1;" dc1707
```

## File Overview

| File | Purpose |
|------|---------|
| `generate_sql.py` | Loads Qwen model locally, translates English → SQL |
| `ilab_script.py` | Connects to Rutgers Postgres, runs a query, prints results |
| `schema_subset.sql` | Minimal schema fed to the LLM as context |
| `main.sql` | Full database creation script (from Project 1) |
| `pyproject.toml` | Project dependencies managed by `uv` |

## iLab Environment and Postgresql Data (first-time login on iLab server, Automatically setup)

```bash
python3 -m venv myenv
source myenv/bin/activate
pip install pandas sqlalchemy psycopg2-binary
deactivate
```

- Download zip file from website
- operate sql command in main.sql



