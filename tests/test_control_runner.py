"""
Tests for the DQ control runner — Phase 1.
Nicholas Hidalgo

Covers: control library parsing, grain enforcement, result record structure,
threshold evaluation, and writer behavior. Integration tests require a live
PostgreSQL connection and are skipped when env vars are absent.
"""

import json
import os
import sys
import tempfile
from pathlib import Path
from unittest.mock import MagicMock, patch, call

import pytest
import yaml

REPO_ROOT = Path(__file__).parent.parent
sys.path.insert(0, str(REPO_ROOT))

from tools.control_runner import (
    CONTROL_GRAIN_MAP,
    evaluate_threshold,
    load_control_library,
    load_sql_for_control,
    run_control,
    write_results,
    append_audit_log,
)


# ── Control library ──────────────────────────────────────────────────────────

def test_control_library_loads():
    controls = load_control_library()
    assert isinstance(controls, list)
    assert len(controls) == 25


def test_every_control_has_required_fields():
    controls = load_control_library()
    required = {"id", "name", "domain", "dimension", "severity", "owner_role", "rule_ref", "description", "threshold"}
    for c in controls:
        missing = required - set(c.keys())
        assert not missing, f"Control {c.get('id')} missing fields: {missing}"


def test_control_ids_are_unique():
    controls = load_control_library()
    ids = [c["id"] for c in controls]
    assert len(ids) == len(set(ids)), "Duplicate control IDs found"


def test_every_control_has_grain_mapping():
    controls = load_control_library()
    for c in controls:
        assert c["id"] in CONTROL_GRAIN_MAP, f"Control {c['id']} has no grain mapping"


def test_grain_values_are_valid():
    valid_grains = {"transaction", "award"}
    for control_id, grain in CONTROL_GRAIN_MAP.items():
        assert grain in valid_grains, f"Control {control_id} has invalid grain '{grain}'"


def test_ou_u001_is_award_grain():
    """OU-U-001 MUST run at award grain — not transaction grain."""
    assert CONTROL_GRAIN_MAP["OU-U-001"] == "award", (
        "OU-U-001 must be award grain to avoid false-flagging multi-transaction awards as duplicates"
    )


def test_award_grain_controls_use_award_view():
    """All award-grain controls must reference governed.v_award_grain in their SQL file."""
    controls = load_control_library()
    award_controls = [c for c in controls if CONTROL_GRAIN_MAP.get(c["id"]) == "award"]
    for control in award_controls:
        sql = load_sql_for_control(control)
        assert sql is not None, f"Award-grain control {control['id']} has no SQL file at {control.get('rule_ref')}"
        assert "governed.v_award_grain" in sql, (
            f"Award-grain control {control['id']} SQL must query governed.v_award_grain, not raw table"
        )


def test_transaction_grain_controls_use_raw_table():
    """All transaction-grain controls must reference raw.va_fy2023_contracts in their SQL file."""
    controls = load_control_library()
    tx_controls = [c for c in controls if CONTROL_GRAIN_MAP.get(c["id"]) == "transaction"]
    for control in tx_controls:
        sql = load_sql_for_control(control)
        assert sql is not None, f"Transaction-grain control {control['id']} has no SQL file at {control.get('rule_ref')}"
        assert "raw.va_fy2023_contracts" in sql, (
            f"Transaction-grain control {control['id']} SQL must query raw.va_fy2023_contracts"
        )


# ── Threshold evaluation ──────────────────────────────────────────────────────

@pytest.mark.parametrize("control_id,threshold_metric,threshold_op,threshold_val,fail_rate_pct,expected_status", [
    ("PM-C-001", "null_rate",         "lte", 0.0,   0.0,   "pass"),
    ("PM-C-001", "null_rate",         "lte", 0.0,   0.001, "fail"),
    ("PM-V-001", "nonconforming_rate","lte", 0.005, 0.4,   "pass"),   # 0.4% < 0.5%
    ("PM-V-001", "nonconforming_rate","lte", 0.005, 0.6,   "fail"),   # 0.6% > 0.5%
    ("RD-C-001", "null_rate",         "lte", 0.01,  0.9,   "pass"),   # 0.9% < 1.0%
    ("RD-C-001", "null_rate",         "lte", 0.01,  1.1,   "fail"),   # 1.1% > 1.0%
])
def test_threshold_evaluation(control_id, threshold_metric, threshold_op, threshold_val, fail_rate_pct, expected_status):
    control = {
        "id": control_id,
        "threshold": {"metric": threshold_metric, "operator": threshold_op, "value": threshold_val},
    }
    assert evaluate_threshold(control, fail_rate_pct) == expected_status


def test_fl_t001_always_passes():
    """FL-T-001 timeliness always passes for a pinned historical snapshot."""
    control = {
        "id": "FL-T-001",
        "threshold": {"metric": "max_data_age_days", "operator": "lte", "value": 60},
    }
    # Even with a very high fail_rate_pct, FL-T-001 must pass
    assert evaluate_threshold(control, 99999.0) == "pass"


# ── run_control unit tests (mocked DB) ───────────────────────────────────────

def _make_control(cid: str) -> dict:
    controls = load_control_library()
    return next(c for c in controls if c["id"] == cid)


def test_run_control_returns_correct_structure():
    """run_control returns a dict with all required result fields."""
    mock_conn = MagicMock()
    mock_cursor = MagicMock()
    mock_conn.cursor.return_value.__enter__ = lambda s: mock_cursor
    mock_conn.cursor.return_value.__exit__ = MagicMock(return_value=False)
    mock_cursor.fetchone.return_value = (50000, 0, 0.0)

    control = _make_control("PM-C-001")
    result = run_control(control, mock_conn)

    required_keys = {
        "control_id", "control_name", "domain", "dimension", "severity",
        "grain", "records_evaluated", "records_failed", "fail_rate_pct",
        "threshold_metric", "threshold_value", "status", "not_run_reason", "run_timestamp",
    }
    assert required_keys.issubset(set(result.keys())), f"Missing keys: {required_keys - set(result.keys())}"


def test_run_control_pass_when_no_failures():
    mock_conn = MagicMock()
    mock_cursor = MagicMock()
    mock_conn.cursor.return_value.__enter__ = lambda s: mock_cursor
    mock_conn.cursor.return_value.__exit__ = MagicMock(return_value=False)
    mock_cursor.fetchone.return_value = (50000, 0, 0.0)

    control = _make_control("PM-C-001")
    result = run_control(control, mock_conn)

    assert result["status"] == "pass"
    assert result["records_evaluated"] == 50000
    assert result["records_failed"] == 0
    assert result["fail_rate_pct"] == 0.0


def test_run_control_fail_when_exceeds_threshold():
    """A control with fail_rate_pct > threshold should return status='fail'."""
    mock_conn = MagicMock()
    mock_cursor = MagicMock()
    mock_conn.cursor.return_value.__enter__ = lambda s: mock_cursor
    mock_conn.cursor.return_value.__exit__ = MagicMock(return_value=False)
    # PM-C-001 threshold: null_rate <= 0.0% → any failure rate > 0 = fail
    mock_cursor.fetchone.return_value = (50000, 100, 0.2)

    control = _make_control("PM-C-001")
    result = run_control(control, mock_conn)

    assert result["status"] == "fail"
    assert result["records_failed"] == 100


def test_run_control_not_run_on_db_error():
    """DB errors produce status='not_run' with a reason, not an exception."""
    mock_conn = MagicMock()
    mock_cursor = MagicMock()
    mock_conn.cursor.return_value.__enter__ = lambda s: mock_cursor
    mock_conn.cursor.return_value.__exit__ = MagicMock(return_value=False)
    mock_cursor.execute.side_effect = Exception("relation does not exist")

    control = _make_control("PM-C-001")
    result = run_control(control, mock_conn)

    assert result["status"] == "not_run"
    assert result["not_run_reason"] is not None
    assert "relation does not exist" in result["not_run_reason"]


def test_run_control_grain_preserved():
    """Grain in the result record must match CONTROL_GRAIN_MAP."""
    mock_conn = MagicMock()
    mock_cursor = MagicMock()
    mock_conn.cursor.return_value.__enter__ = lambda s: mock_cursor
    mock_conn.cursor.return_value.__exit__ = MagicMock(return_value=False)
    mock_cursor.fetchone.return_value = (44141, 0, 0.0)

    control = _make_control("OU-U-001")
    result = run_control(control, mock_conn)

    assert result["grain"] == "award", "OU-U-001 must run at award grain"


# ── write_results ────────────────────────────────────────────────────────────

def test_write_results_creates_files():
    sample_results = [
        {
            "control_id": "PM-C-001",
            "control_name": "recipient_uei_completeness",
            "domain": "party_master",
            "dimension": "completeness",
            "severity": "high",
            "grain": "transaction",
            "records_evaluated": 50000,
            "records_failed": 0,
            "fail_rate_pct": 0.0,
            "threshold_metric": "null_rate",
            "threshold_value": 0.0,
            "status": "pass",
            "not_run_reason": None,
            "run_timestamp": "2026-06-01T14:45:19+00:00",
        }
    ]
    with tempfile.TemporaryDirectory() as tmpdir:
        with patch("tools.control_runner.DQ_RESULTS_DIR", Path(tmpdir)):
            out_path = write_results(sample_results, "20260601T000000Z")

        assert out_path.exists()
        payload = json.loads(out_path.read_text())
        assert payload["run_id"] == "20260601T000000Z"
        assert payload["controls_passed"] == 1
        assert payload["controls_failed"] == 0
        assert len(payload["results"]) == 1


def test_write_results_latest_json_matches_run():
    sample_results = [
        {
            "control_id": "OH-V-001",
            "control_name": "awarding_agency_code_validity",
            "domain": "org_hierarchy",
            "dimension": "validity",
            "severity": "high",
            "grain": "transaction",
            "records_evaluated": 50000,
            "records_failed": 0,
            "fail_rate_pct": 0.0,
            "threshold_metric": "invalid_rate",
            "threshold_value": 0.0,
            "status": "pass",
            "not_run_reason": None,
            "run_timestamp": "2026-06-01T14:45:24+00:00",
        }
    ]
    with tempfile.TemporaryDirectory() as tmpdir:
        tmppath = Path(tmpdir)
        with patch("tools.control_runner.DQ_RESULTS_DIR", tmppath):
            out_path = write_results(sample_results, "20260601T999999Z")
            latest_path = tmppath / "latest.json"
            assert latest_path.exists()
            run_payload = json.loads(out_path.read_text())
            latest_payload = json.loads(latest_path.read_text())
            assert run_payload["run_id"] == latest_payload["run_id"]


# ── append_audit_log ─────────────────────────────────────────────────────────

def test_append_audit_log_appends_not_overwrites():
    with tempfile.NamedTemporaryFile(suffix=".jsonl", mode="w", delete=False) as f:
        f.write('{"event": "existing_entry"}\n')
        existing_path = Path(f.name)

    with patch("tools.control_runner.AUDIT_LOG", existing_path):
        append_audit_log({"event": "new_entry", "controls_run": 25})

    lines = existing_path.read_text().strip().split("\n")
    assert len(lines) == 2, "Existing lines must not be overwritten"
    assert json.loads(lines[0])["event"] == "existing_entry"
    assert json.loads(lines[1])["event"] == "new_entry"
    existing_path.unlink()


# ── Integration tests (require live PostgreSQL) ───────────────────────────────

INTEGRATION = pytest.mark.skipif(
    not all(os.environ.get(v) for v in ["PGHOST", "PGDATABASE", "PGUSER"]),
    reason="Integration tests require PGHOST, PGDATABASE, PGUSER env vars",
)


@INTEGRATION
def test_ou_u001_does_not_false_flag_multi_transaction_awards():
    """OU-U-001 at award grain must return 0 failures — each award is unique in the view."""
    import psycopg2
    from tools.control_runner import _conn_kwargs_from_env

    conn_kwargs = _conn_kwargs_from_env()
    conn = psycopg2.connect(**conn_kwargs)
    conn.autocommit = True

    control = _make_control("OU-U-001")
    result = run_control(control, conn)
    conn.close()

    assert result["grain"] == "award"
    assert result["status"] != "not_run", f"OU-U-001 not_run: {result['not_run_reason']}"
    assert result["records_failed"] == 0, (
        f"OU-U-001 found {result['records_failed']} duplicates at award grain — "
        "this indicates a view definition error, not a data quality issue"
    )


@INTEGRATION
def test_all_controls_run_and_return_valid_status():
    """Every control must have status in {pass, fail, not_run} with non-null evaluated count."""
    import psycopg2
    from tools.control_runner import _conn_kwargs_from_env

    conn_kwargs = _conn_kwargs_from_env()
    conn = psycopg2.connect(**conn_kwargs)
    conn.autocommit = True

    controls = load_control_library()
    for control in controls:
        result = run_control(control, conn)
        assert result["status"] in {"pass", "fail", "not_run"}, (
            f"Control {control['id']} returned invalid status: {result['status']}"
        )
        if result["status"] != "not_run":
            assert result["records_evaluated"] is not None
            assert result["records_evaluated"] > 0, (
                f"Control {control['id']} evaluated 0 records — likely wrong table or empty result"
            )

    conn.close()


@INTEGRATION
def test_transaction_grain_controls_evaluate_50000_rows():
    """Transaction-grain controls must evaluate exactly 50,000 rows (the loaded count)."""
    import psycopg2
    from tools.control_runner import _conn_kwargs_from_env

    conn_kwargs = _conn_kwargs_from_env()
    conn = psycopg2.connect(**conn_kwargs)
    conn.autocommit = True

    # These controls evaluate the full transaction table with no filtering
    full_scan_controls = ["PM-C-001", "PM-C-002", "FL-C-001", "FL-C-001b", "OH-C-001", "RD-C-001", "RD-C-002"]
    for cid in full_scan_controls:
        control = _make_control(cid)
        result = run_control(control, conn)
        assert result["records_evaluated"] == 50000, (
            f"Control {cid} evaluated {result['records_evaluated']} rows; expected 50,000"
        )

    conn.close()


@INTEGRATION
def test_award_grain_controls_evaluate_44141_awards():
    """Award-grain controls must evaluate exactly 44,141 rows (distinct awards in view)."""
    import psycopg2
    from tools.control_runner import _conn_kwargs_from_env

    conn_kwargs = _conn_kwargs_from_env()
    conn = psycopg2.connect(**conn_kwargs)
    conn.autocommit = True

    award_grain_controls = ["OU-C-001", "OU-C-002", "OU-U-001", "OU-V-001", "OU-C-003"]
    for cid in award_grain_controls:
        control = _make_control(cid)
        result = run_control(control, conn)
        assert result["records_evaluated"] == 44141, (
            f"Control {cid} evaluated {result['records_evaluated']} awards; expected 44,141"
        )

    conn.close()
