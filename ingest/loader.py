"""
USAspending.gov bulk download loader — VA FY2023 contract awards.
Nicholas Hidalgo

Pulls a pinned slice (Department of Veterans Affairs, FY2023, award types A/B/C/D)
via the USAspending bulk download API, writes raw CSV to data/raw/, computes SHA-256
checksums, and optionally loads into PostgreSQL raw schema.

Verified endpoints (2025):
  POST https://api.usaspending.gov/api/v2/bulk_download/awards/
  GET  https://api.usaspending.gov/api/v2/bulk_download/status/?file_name=<name>

No authentication required. Public domain data.
"""

import hashlib
import io
import json
import logging
import os
import time
import zipfile
from pathlib import Path

import requests
from dotenv import load_dotenv

load_dotenv()

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(levelname)s %(message)s",
)
log = logging.getLogger(__name__)

BASE_URL = "https://api.usaspending.gov"
BULK_DOWNLOAD_ENDPOINT = f"{BASE_URL}/api/v2/bulk_download/awards/"
STATUS_ENDPOINT = f"{BASE_URL}/api/v2/bulk_download/status/"

SNAPSHOT_PIN = {
    "agency_name": "Department of Veterans Affairs",
    "agency_code": "036",
    "fiscal_year": 2023,
    "date_range": {"start_date": "2022-10-01", "end_date": "2023-09-30"},
    "award_types": ["A", "B", "C", "D"],
}

# Maximum rows to load; set to None for no cap. Cap documented in DATA_CONTRACT.md.
RECORD_CAP: int | None = 50_000

RAW_DIR = Path(__file__).parent.parent / "reference-implementation" / "data" / "raw"

REQUEST_BODY = {
    "filters": {
        "prime_award_types": SNAPSHOT_PIN["award_types"],
        "date_type": "action_date",
        "date_range": SNAPSHOT_PIN["date_range"],
        "agencies": [
            {
                "type": "awarding",
                "tier": "toptier",
                "name": SNAPSHOT_PIN["agency_name"],
            }
        ],
    },
    "file_format": "csv",
}


def initiate_bulk_download() -> dict:
    log.info("Initiating bulk download request for VA FY2023 contracts.")
    log.info("Request body: %s", json.dumps(REQUEST_BODY, indent=2))
    resp = requests.post(BULK_DOWNLOAD_ENDPOINT, json=REQUEST_BODY, timeout=60)
    resp.raise_for_status()
    result = resp.json()
    log.info("Download initiated. file_name=%s", result.get("file_name"))
    return result


def poll_until_ready(file_name: str, poll_interval: int = 15, timeout_seconds: int = 1800) -> str:
    """Poll the status endpoint until the download is ready. Returns the file_url."""
    deadline = time.monotonic() + timeout_seconds
    while time.monotonic() < deadline:
        resp = requests.get(STATUS_ENDPOINT, params={"file_name": file_name}, timeout=30)
        resp.raise_for_status()
        status_data = resp.json()
        status = status_data.get("status")
        log.info(
            "Poll status=%s rows=%s size=%s",
            status,
            status_data.get("total_rows"),
            status_data.get("total_size"),
        )
        if status == "finished":
            return status_data["file_url"]
        if status == "failed":
            raise RuntimeError(f"Bulk download failed: {status_data.get('message')}")
        time.sleep(poll_interval)
    raise TimeoutError(f"Download did not finish within {timeout_seconds}s.")


def download_zip(file_url: str) -> bytes:
    log.info("Downloading ZIP from %s", file_url)
    resp = requests.get(file_url, timeout=300, stream=True)
    resp.raise_for_status()
    content = b"".join(resp.iter_content(chunk_size=1024 * 1024))
    log.info("Downloaded %d bytes.", len(content))
    return content


def extract_csv(zip_bytes: bytes) -> tuple[str, bytes]:
    """Return (filename, csv_bytes) for the first contracts CSV in the archive."""
    with zipfile.ZipFile(io.BytesIO(zip_bytes)) as zf:
        names = zf.namelist()
        log.info("ZIP contents: %s", names)
        csv_names = [n for n in names if n.endswith(".csv")]
        if not csv_names:
            raise ValueError(f"No CSV found in ZIP. Contents: {names}")
        target = csv_names[0]
        log.info("Extracting %s", target)
        return target, zf.read(target)


def sha256_of_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def apply_record_cap(csv_bytes: bytes, cap: int) -> tuple[bytes, int, int]:
    """Return (capped_csv_bytes, total_rows, retained_rows)."""
    lines = csv_bytes.decode("utf-8", errors="replace").splitlines(keepends=True)
    header = lines[0] if lines else b""
    data_lines = lines[1:]
    total = len(data_lines)
    retained = data_lines[:cap]
    capped = header + "".join(retained)
    return capped.encode("utf-8"), total, len(retained)


def write_raw_csv(csv_bytes: bytes, output_filename: str) -> Path:
    RAW_DIR.mkdir(parents=True, exist_ok=True)
    out_path = RAW_DIR / output_filename
    out_path.write_bytes(csv_bytes)
    log.info("Wrote raw CSV to %s (%d bytes)", out_path, len(csv_bytes))
    return out_path


def write_manifest(manifest: dict, output_filename: str = "load_manifest.json") -> Path:
    out_path = RAW_DIR / output_filename
    out_path.write_text(json.dumps(manifest, indent=2))
    log.info("Wrote load manifest to %s", out_path)
    return out_path


def load_to_postgres(csv_path: Path) -> None:
    """Load CSV into raw.va_fy2023_contracts using COPY. Requires psycopg2 and env vars."""
    try:
        import psycopg2
    except ImportError:
        log.warning("psycopg2 not installed — skipping PostgreSQL load.")
        return

    conn_kwargs = {
        "host": os.environ.get("PGHOST", "localhost"),
        "port": int(os.environ.get("PGPORT", 5432)),
        "dbname": os.environ.get("PGDATABASE", "governance"),
        "user": os.environ.get("PGUSER", "postgres"),
        "password": os.environ.get("PGPASSWORD", ""),
    }
    log.info("Connecting to PostgreSQL at %s:%s/%s", conn_kwargs["host"], conn_kwargs["port"], conn_kwargs["dbname"])

    with psycopg2.connect(**conn_kwargs) as conn, conn.cursor() as cur:
        cur.execute("CREATE SCHEMA IF NOT EXISTS raw;")
        cur.execute("""
            DROP TABLE IF EXISTS raw.va_fy2023_contracts;
            CREATE TABLE raw.va_fy2023_contracts (
                contract_award_unique_key           TEXT,
                award_id_piid                       TEXT,
                recipient_uei                       TEXT,
                recipient_duns                      TEXT,
                recipient_name                      TEXT,
                recipient_name_raw                  TEXT,
                awarding_agency_code                TEXT,
                awarding_agency_name                TEXT,
                awarding_sub_agency_code            TEXT,
                awarding_sub_agency_name            TEXT,
                awarding_office_code                TEXT,
                awarding_office_name                TEXT,
                funding_agency_code                 TEXT,
                funding_agency_name                 TEXT,
                funding_sub_agency_code             TEXT,
                funding_sub_agency_name             TEXT,
                primary_place_of_performance_country_code   TEXT,
                primary_place_of_performance_country_name   TEXT,
                primary_place_of_performance_state_code     TEXT,
                primary_place_of_performance_state_name     TEXT,
                primary_place_of_performance_city_name      TEXT,
                primary_place_of_performance_zip_4          TEXT,
                primary_place_of_performance_county_code    TEXT,
                primary_place_of_performance_county_name    TEXT,
                primary_place_of_performance_congressional_district TEXT,
                naics_code                          TEXT,
                naics_description                   TEXT,
                product_or_service_code             TEXT,
                product_or_service_code_description TEXT,
                contract_award_type                 TEXT,
                total_obligated_amount              TEXT,
                total_outlayed_amount               TEXT,
                award_base_action_date              TEXT,
                period_of_performance_start_date    TEXT,
                period_of_performance_current_end_date TEXT,
                recipient_parent_uei                TEXT,
                recipient_parent_name               TEXT
            );
        """)
        with open(csv_path) as f:
            cur.copy_expert("COPY raw.va_fy2023_contracts FROM STDIN WITH CSV HEADER NULL ''", f)
        conn.commit()

    row_count_result = None
    with psycopg2.connect(**conn_kwargs) as conn, conn.cursor() as cur:
        cur.execute("SELECT COUNT(*) FROM raw.va_fy2023_contracts;")
        row_count_result = cur.fetchone()[0]
    log.info("PostgreSQL load complete. Row count: %d", row_count_result)
    return row_count_result


def run() -> dict:
    """Execute the full load pipeline. Returns a manifest dict."""
    log.info("=== VA FY2023 Contracts Loader — Phase 0 ===")
    log.info("Snapshot pin: %s", SNAPSHOT_PIN)

    init_resp = initiate_bulk_download()
    file_name = init_resp["file_name"]
    file_url = poll_until_ready(file_name)
    zip_bytes = download_zip(file_url)
    zip_checksum = sha256_of_bytes(zip_bytes)

    original_csv_name, csv_bytes = extract_csv(zip_bytes)
    total_rows_in_source = None

    if RECORD_CAP:
        csv_bytes, total_rows_in_source, retained_rows = apply_record_cap(csv_bytes, RECORD_CAP)
        log.info(
            "Record cap applied: %d total rows in source, %d retained.",
            total_rows_in_source, retained_rows,
        )
    else:
        retained_rows = csv_bytes.decode("utf-8", errors="replace").count("\n") - 1

    csv_checksum = sha256_of_bytes(csv_bytes)
    output_filename = "va_fy2023_contracts.csv"
    csv_path = write_raw_csv(csv_bytes, output_filename)

    pg_row_count = None
    pg_loaded = False
    if os.environ.get("PGHOST"):
        pg_row_count = load_to_postgres(csv_path)
        pg_loaded = True
    else:
        log.info("PGHOST not set — skipping PostgreSQL load. Set env vars to enable.")

    manifest = {
        "snapshot_pin": SNAPSHOT_PIN,
        "api_endpoint": BULK_DOWNLOAD_ENDPOINT,
        "request_body": REQUEST_BODY,
        "source_file_name": file_name,
        "source_file_url": file_url,
        "zip_sha256": zip_checksum,
        "output_file": output_filename,
        "output_path": str(csv_path),
        "csv_sha256": csv_checksum,
        "record_cap_applied": RECORD_CAP is not None,
        "record_cap_value": RECORD_CAP,
        "total_rows_in_source": total_rows_in_source,
        "retained_rows": retained_rows,
        "postgres_loaded": pg_loaded,
        "postgres_row_count": pg_row_count,
    }
    write_manifest(manifest)
    log.info("=== Load complete. ===")
    log.info("Manifest: %s", json.dumps(manifest, indent=2))
    return manifest


if __name__ == "__main__":
    run()
