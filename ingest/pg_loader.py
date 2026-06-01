"""
PostgreSQL loader for va_fy2023_contracts raw CSV.
Nicholas Hidalgo

Reads the raw CSV, creates raw.va_fy2023_contracts with all columns as TEXT,
COPYs the data in, then confirms row count. Connection settings come exclusively
from environment variables.
"""

import csv
import json
import logging
import os
import sys
from pathlib import Path

log = logging.getLogger(__name__)

REPO_ROOT = Path(__file__).parent.parent
RAW_CSV = REPO_ROOT / "reference-implementation" / "data" / "raw" / "va_fy2023_contracts.csv"
MANIFEST_PATH = REPO_ROOT / "reference-implementation" / "data" / "raw" / "load_manifest.json"


def _conn_kwargs() -> dict:
    missing = []
    kwargs = {}
    for var, key, default in [
        ("PGHOST",     "host",   None),
        ("PGPORT",     "port",   "5432"),
        ("PGDATABASE", "dbname", None),
        ("PGUSER",     "user",   None),
        ("PGPASSWORD", "password", ""),
    ]:
        val = os.environ.get(var, default)
        if val is None:
            missing.append(var)
        else:
            kwargs[key] = val
    if missing:
        msg = (
            f"Missing required environment variables: {', '.join(missing)}\n"
            f"Set them with:\n"
            + "\n".join(f"  export {v}=<value>" for v in missing)
        )
        raise EnvironmentError(msg)
    if "port" in kwargs:
        kwargs["port"] = int(kwargs["port"])
    return kwargs


def get_csv_columns(csv_path: Path) -> list[str]:
    with open(csv_path, newline="", encoding="utf-8") as f:
        reader = csv.reader(f)
        return next(reader)


def load(csv_path: Path = RAW_CSV) -> int:
    """Load CSV into raw.va_fy2023_contracts. Returns loaded row count."""
    try:
        import psycopg2
    except ImportError:
        raise RuntimeError("psycopg2 is not installed. Run: pip install psycopg2-binary")

    conn_kwargs = _conn_kwargs()
    columns = get_csv_columns(csv_path)

    # Sanitize column names for PostgreSQL identifiers (replace hyphens with underscores)
    pg_cols = [c.replace("-", "_").replace(" ", "_") for c in columns]

    col_defs = ",\n    ".join(f'"{c}" TEXT' for c in pg_cols)
    col_list = ", ".join(f'"{c}"' for c in pg_cols)

    log.info("Connecting to PostgreSQL %s:%s/%s as %s",
             conn_kwargs["host"], conn_kwargs["port"], conn_kwargs["dbname"], conn_kwargs["user"])

    conn = psycopg2.connect(**conn_kwargs)
    try:
        with conn.cursor() as cur:
            cur.execute("CREATE SCHEMA IF NOT EXISTS raw;")
            cur.execute("DROP TABLE IF EXISTS raw.va_fy2023_contracts;")
            cur.execute(f"""
                CREATE TABLE raw.va_fy2023_contracts (
                    {col_defs}
                );
            """)
            log.info("Table created with %d columns.", len(pg_cols))

            with open(csv_path, encoding="utf-8") as f:
                cur.copy_expert(
                    f'COPY raw.va_fy2023_contracts ({col_list}) FROM STDIN WITH CSV HEADER NULL \'\'',
                    f,
                )
            conn.commit()

        with conn.cursor() as cur:
            cur.execute("SELECT COUNT(*) FROM raw.va_fy2023_contracts;")
            row_count = cur.fetchone()[0]
    finally:
        conn.close()

    log.info("Load complete. Rows in raw.va_fy2023_contracts: %d", row_count)
    return row_count


def update_manifest(row_count: int) -> None:
    manifest = {}
    if MANIFEST_PATH.exists():
        manifest = json.loads(MANIFEST_PATH.read_text())
    manifest["postgres_loaded"] = True
    manifest["postgres_row_count"] = row_count
    manifest["postgres_host"] = os.environ.get("PGHOST", "localhost")
    manifest["postgres_database"] = os.environ.get("PGDATABASE", "")
    MANIFEST_PATH.write_text(json.dumps(manifest, indent=2))
    log.info("Manifest updated with postgres_row_count=%d", row_count)


def run() -> int:
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
    try:
        row_count = load()
    except EnvironmentError as e:
        print(str(e), file=sys.stderr)
        sys.exit(1)
    update_manifest(row_count)
    return row_count


if __name__ == "__main__":
    run()
