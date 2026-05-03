import base64
import io
import json
import logging
import shlex

import pandas as pd
import paramiko

log = logging.getLogger(__name__)

ILAB_HOST = "ilab.cs.rutgers.edu"
DB_HOST = "postgres.cs.rutgers.edu"
DB_PORT = 5432
HMDA_URL = (
    "https://files.consumerfinance.gov/hmda-historic-loan-data"
    "/hmda_2017_nj_all-records_labels.zip"
)
LOCAL_SCRIPT = "ilab_script.py"
REMOTE_PYTHON = "$HOME/myenv/bin/python3"
REMOTE_SCRIPT = "$HOME/ilab_script.py"
_PACKAGES = "pandas sqlalchemy psycopg2-binary"


# ---------------------------------------------------------------------------
# Alec's task: clean up raw LLM output before it reaches the database
# ---------------------------------------------------------------------------

def filter(s: str) -> str:
    return s


# ---------------------------------------------------------------------------
# iLab setup helpers
# ---------------------------------------------------------------------------

def _ensure_venv(client: paramiko.SSHClient) -> None:
    log.info("Checking Python venv (~myenv)...")
    _, out, _ = client.exec_command(
        "test -x $HOME/myenv/bin/python3 && echo OK || echo MISSING"
    )
    status = out.read().decode().strip()
    if status == "OK":
        log.info("  venv exists — skipping")
        return
    log.info("  venv not found — creating and installing packages (%s)", _PACKAGES)
    _, _, err = client.exec_command(
        f"python3 -m venv $HOME/myenv"
        f" && $HOME/myenv/bin/pip install -q {_PACKAGES}"
    )
    err.read()
    log.info("  venv ready")


def _build_check_script(netid: str, password: str, table: str) -> str:
    """Return a script that prints EXISTS or MISSING for the given table."""
    pw_b64 = base64.b64encode(password.encode()).decode()
    return (
        "import base64, sys\n"
        "from sqlalchemy import create_engine, text\n"
        "from urllib.parse import quote_plus\n"
        f"netid    = {repr(netid)}\n"
        f"password = base64.b64decode({repr(pw_b64)}).decode()\n"
        f"url = ("
        f"    f'postgresql://{{quote_plus(netid)}}:{{quote_plus(password)}}'\n"
        f"    f'@{DB_HOST}:{DB_PORT}/{{netid}}'\n"
        f")\n"
        "engine = create_engine(url)\n"
        "with engine.connect() as conn:\n"
        "    exists = conn.execute(text(\n"
        f"        \"SELECT EXISTS (SELECT 1 FROM information_schema.tables\"\n"
        f"        \" WHERE table_name = {repr(table)})\"\n"
        "    )).scalar()\n"
        "print('EXISTS' if exists else 'MISSING')\n"
    )


def _table_exists(client: paramiko.SSHClient, netid: str, password: str, table: str) -> bool:
    """Return True if table exists in the user's Postgres database."""
    script = _build_check_script(netid, password, table)
    stdin, stdout, _ = client.exec_command(f"{REMOTE_PYTHON} -")
    stdin.write(script.encode())
    stdin.channel.shutdown_write()
    return stdout.read().decode().strip() == "EXISTS"


def _build_import_script(netid: str, password: str) -> str:
    pw_b64 = base64.b64encode(password.encode()).decode()
    return (
        "import base64, glob, os, sys\n"
        "import pandas as pd\n"
        "from sqlalchemy import create_engine, text\n"
        "from urllib.parse import quote_plus\n"
        f"netid   = {repr(netid)}\n"
        f"password = base64.b64decode({repr(pw_b64)}).decode()\n"
        "csv_files = sorted(glob.glob(os.path.expanduser('~/hmda_data/*.csv')))\n"
        "if not csv_files:\n"
        "    print('No CSV found in ~/hmda_data/', file=sys.stderr); sys.exit(1)\n"
        f"url = ("
        f"    f'postgresql://{{quote_plus(netid)}}:{{quote_plus(password)}}'\n"
        f"    f'@{DB_HOST}:{DB_PORT}/{{netid}}'\n"
        f")\n"
        "engine = create_engine(url)\n"
        
        "with engine.begin() as conn:\n"
        "    conn.execute(text('CREATE SCHEMA IF NOT EXISTS public'))\n"
        "    conn.execute(text('SET search_path TO public'))\n"
        
        "df = pd.read_csv(csv_files[0], dtype=str, keep_default_na=True)\n"
        f"df.to_sql('preliminary', engine, schema={repr(netid)}, if_exists='replace', index=True,\n"
        f"          index_label='id', method='multi', chunksize=500)\n"
        "print(str(len(df)))\n"
    )


def _download_and_import_hmda(client: paramiko.SSHClient, netid: str, password: str) -> None:
    """
    Download the HMDA zip (skipped if already on disk), unzip, then import the
    CSV into Postgres as 'Preliminary'.  Skips entirely if the table already exists.
    """
    log.info("Checking if table 'Preliminary' exists in Postgres...")
    if _table_exists(client, netid, password, "preliminary"):
        log.info("  table exists — skipping download and import")
        return
    log.info("  table not found — proceeding with data setup")

    log.info("Checking if HMDA zip is cached on iLab...")
    _, out, _ = client.exec_command(
        "test -f $HOME/hmda_data/hmda_2017_nj.zip && echo OK || echo MISSING"
    )
    if out.read().decode().strip() == "MISSING":
        log.info("  not cached — downloading from CFPB (~200 MB, may take a minute)...")
        dl_cmd = (
            "mkdir -p $HOME/hmda_data"
            f" && wget -q {shlex.quote(HMDA_URL)}"
            "  -O $HOME/hmda_data/hmda_2017_nj.zip"
            " && unzip -q -o $HOME/hmda_data/hmda_2017_nj.zip -d $HOME/hmda_data/"
        )
        _, _, err = client.exec_command(dl_cmd)
        err.read()
        log.info("  download and unzip complete")
    else:
        log.info("  zip already cached — skipping download")

    log.info("Importing CSV into Postgres as 'Preliminary' (this may take a few minutes)...")
    script = _build_import_script(netid, password)
    stdin, stdout, stderr = client.exec_command(f"{REMOTE_PYTHON} -")
    stdin.write(script.encode())
    stdin.channel.shutdown_write()

    out = stdout.read().decode().strip()
    err_text = stderr.read().decode().strip()
    if not out:
        raise RuntimeError(
            f"HMDA import failed: {err_text}" if err_text else "No output from import script"
        )
    log.info("  imported %s rows", out)


def _run_main_sql(client: paramiko.SSHClient, netid: str, password: str) -> None:
    """Run main.sql on iLab to build the normalized schema from Preliminary.
    Skips if the Application table already exists."""
    log.info("Checking if schema tables exist (checking 'Application')...")
    if _table_exists(client, netid, password, "application"):
        log.info("  Application table exists — skipping main.sql")
        return
    log.info("  schema not found — uploading and running main.sql...")

    with open("main.sql", "r", encoding="utf-8") as f:
        sql_content = f.read()
    sql_content = sql_content.replace(
        "SET search_path TO public;",
        f"SET search_path TO {netid},public;",
        1,
    )

    sftp = client.open_sftp()
    try:
        sftp.putfo(io.BytesIO(sql_content.encode()), "main.sql")
    finally:
        sftp.close()

    cmd = (
        f"PGPASSWORD={shlex.quote(password)}"
        f" psql -h {DB_HOST} -U {shlex.quote(netid)} -d {shlex.quote(netid)}"
        f" --set ON_ERROR_STOP=1"
        f" -f $HOME/main.sql"
    )
    _, stdout, stderr = client.exec_command(cmd)
    out = stdout.read().decode()
    err = stderr.read().decode().strip()
    exit_code = stdout.channel.recv_exit_status()

    if exit_code != 0:
        raise RuntimeError(f"main.sql failed (exit {exit_code}):\n{err}")
    if err:
        log.warning("  main.sql warnings: %s", err[:300])
    log.info("  main.sql executed successfully")


def _ensure_ilab_setup(client: paramiko.SSHClient, netid: str, password: str) -> None:
    log.info("Uploading ilab_script.py to iLab...")
    sftp = client.open_sftp()
    try:
        sftp.put(LOCAL_SCRIPT, "ilab_script.py")
    finally:
        sftp.close()
    log.info("  upload complete")

    _ensure_venv(client)
    _download_and_import_hmda(client, netid, password)
    _run_main_sql(client, netid, password)


# ---------------------------------------------------------------------------
# Public API
# ---------------------------------------------------------------------------

def setup_ilab(netid: str, password: str) -> None:
    """
    SSH to iLab, upload ilab_script.py, configure the Python venv,
    download + import the HMDA dataset, then verify Postgres connectivity.
    Called once at login.
    """
    log.info("Connecting to iLab as %s...", netid)
    client = paramiko.SSHClient()
    client.set_missing_host_key_policy(paramiko.AutoAddPolicy())
    client.connect(ILAB_HOST, username=netid, password=password)
    log.info("  SSH connection established")
    try:
        _ensure_ilab_setup(client, netid, password)

        log.info("Verifying Postgres connection...")
        cmd = (
            f"{REMOTE_PYTHON} {REMOTE_SCRIPT}"
            f" {shlex.quote('SELECT 1 AS ok;')}"
            f" {shlex.quote(netid)} --json"
        )
        stdin, stdout, stderr = client.exec_command(cmd)
        stdin.write((password + "\n").encode())
        stdin.channel.shutdown_write()

        out = stdout.read().decode().strip()
        err = stderr.read().decode().strip()
        if not out:
            raise RuntimeError(
                f"Postgres verification failed: {err}" if err else "No output from verification query"
            )
        log.info("  Postgres OK — login complete")
    finally:
        client.close()


def run_remote_query(sql: str, netid: str, password: str) -> pd.DataFrame:
    """
    SSH to iLab and execute sql via ilab_script.py, which connects directly
    to postgres.cs.rutgers.edu.  Returns results as a DataFrame.
    """
    log.info("Running query on iLab: %s", sql[:80].replace("\n", " "))
    client = paramiko.SSHClient()
    client.set_missing_host_key_policy(paramiko.AutoAddPolicy())
    client.connect(ILAB_HOST, username=netid, password=password)
    try:
        cmd = (
            f"{REMOTE_PYTHON} {REMOTE_SCRIPT}"
            f" {shlex.quote(sql)}"
            f" {shlex.quote(netid)} --json"
        )
        stdin, stdout, stderr = client.exec_command(cmd)
        stdin.write((password + "\n").encode())
        stdin.channel.shutdown_write()

        out = stdout.read().decode().strip()
        err = stderr.read().decode().strip()
    finally:
        client.close()

    if not out:
        raise RuntimeError(
            f"Remote error: {err}" if err else "No output from iLab script"
        )

    records = json.loads(out)
    df = pd.DataFrame(records) if records else pd.DataFrame()
    log.info("  query returned %d rows", len(df))
    return df


# ---------------------------------------------------------------------------
# Pipeline
# ---------------------------------------------------------------------------

def run_pipeline(
    question: str, netid: str, password: str
) -> tuple[str, str, str, pd.DataFrame]:
    """
    End-to-end pipeline: natural language -> SQL -> query result.

    Returns:
        question   - the original user question
        raw_sql    - unmodified LLM output
        sql        - filtered SQL sent to the database
        df         - query result as a DataFrame
    """
    from generate_sql import generate_sql_verbose

    raw_sql, sql = generate_sql_verbose(question)
    sql = filter(sql)
    df = run_remote_query(sql, netid, password)
    return question, raw_sql, sql, df
