"""
Basic unit tests for the ingest loader utilities.
Nicholas Hidalgo
"""

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent.parent))

from ingest.loader import sha256_of_bytes, apply_record_cap, REQUEST_BODY, SNAPSHOT_PIN


def test_sha256_deterministic():
    data = b"test data"
    assert sha256_of_bytes(data) == sha256_of_bytes(data)


def test_sha256_known_value():
    data = b""
    expected = "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"
    assert sha256_of_bytes(data) == expected


def test_apply_record_cap_truncates():
    csv = b"header\nrow1\nrow2\nrow3\n"
    capped, total, retained = apply_record_cap(csv, 2)
    assert total == 3
    assert retained == 2
    assert b"header" in capped


def test_apply_record_cap_no_truncation_needed():
    csv = b"header\nrow1\n"
    capped, total, retained = apply_record_cap(csv, 100)
    assert total == 1
    assert retained == 1


def test_request_body_has_required_filters():
    filters = REQUEST_BODY["filters"]
    assert set(filters["prime_award_types"]) == {"A", "B", "C", "D"}
    assert filters["date_range"]["start_date"] == "2022-10-01"
    assert filters["date_range"]["end_date"] == "2023-09-30"
    assert filters["agencies"][0]["name"] == SNAPSHOT_PIN["agency_name"]


def test_snapshot_pin_correct():
    assert SNAPSHOT_PIN["agency_code"] == "036"
    assert SNAPSHOT_PIN["fiscal_year"] == 2023
