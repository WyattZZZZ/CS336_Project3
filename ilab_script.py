import sys
import getpass
import pandas as pd
from sqlalchemy import create_engine

DEFAULT_NETID = "dc1707"
DB_HOST = "postgres.cs.rutgers.edu"
DB_PORT = "5432"


def get_password() -> str:
    if sys.stdin.isatty():
        return getpass.getpass(prompt="")
    return sys.stdin.readline().rstrip("\n")


def connect_to_db(netid: str, password: str):
    conn_str = f"postgresql://{netid}:{password}@{DB_HOST}:{DB_PORT}/{netid}"
    return create_engine(conn_str)


def run_query(engine, sql_query: str) -> pd.DataFrame:
    return pd.read_sql_query(sql_query, engine)


def print_results(df: pd.DataFrame):
    if df.empty:
        print("Query successful. No results found.")
    else:
        print(df.to_string(index=False))


def query_database(sql_query: str, netid: str = DEFAULT_NETID, password: str | None = None) -> pd.DataFrame:
    """Run sql_query against the iLab Postgres DB. Prompts for password if not provided."""
    if password is None:
        password = get_password()
    engine = connect_to_db(netid, password)
    return run_query(engine, sql_query)


def main():
    if len(sys.argv) < 3:
        print('Usage: python3 ilab_script.py "<sql_query>" <netid> [--json]')
        sys.exit(1)

    sql_query = sys.argv[1]
    target_netid = sys.argv[2]
    json_mode = "--json" in sys.argv

    try:
        df = query_database(sql_query, netid=target_netid)
        if json_mode:
            print(df.to_json(orient="records", date_format="iso"))
        else:
            print_results(df)
    except Exception as e:
        print(f"Error: {e}", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
