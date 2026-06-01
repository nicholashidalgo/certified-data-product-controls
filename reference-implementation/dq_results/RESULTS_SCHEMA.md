# DQ Results Schema
# Nicholas Hidalgo

Documents the layout of result files written to this directory by `tools/control_runner.py`.
Downstream agents (data-quality-analyst, ai-readiness-reviewer, cio-briefing-writer) and
the scorecard read exclusively from these files. Every number in a result file traces to
a real query against the loaded PostgreSQL data. Nothing is fabricated.

---

## File Layout

Each run produces two files:

| File | Description |
|---|---|
| `run_<YYYYMMDDTHHMMSSZ>.json` | Immutable timestamped result for that run |
| `latest.json` | Overwritten on every run — always reflects the most recent run |

Both files contain identical JSON content for the run that generated them.

---

## Top-Level Result Object

```json
{
  "run_id": "20260601T144525Z",
  "run_timestamp": "2026-06-01T14:45:25.180490+00:00",
  "source_table": "raw.va_fy2023_contracts",
  "award_view": "governed.v_award_grain",
  "controls_run": 25,
  "controls_passed": 25,
  "controls_failed": 0,
  "controls_not_run": 0,
  "results": [ ... ]
}
```

| Field | Type | Description |
|---|---|---|
| `run_id` | string | Timestamp-based unique run identifier (`YYYYMMDDTHHMMSSZ`) |
| `run_timestamp` | ISO 8601 | UTC timestamp of the run |
| `source_table` | string | PostgreSQL table the controls ran against |
| `award_view` | string | Award-grain view used for award-level controls |
| `controls_run` | integer | Count of controls that executed (pass + fail) |
| `controls_passed` | integer | Count with status = "pass" |
| `controls_failed` | integer | Count with status = "fail" |
| `controls_not_run` | integer | Count with status = "not_run" |
| `results` | array | One result record per control (see below) |

---

## Per-Control Result Record

```json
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
  "not_run_reason": null,
  "run_timestamp": "2026-06-01T14:45:19.127000+00:00",
  "note": null
}
```

| Field | Type | Description |
|---|---|---|
| `control_id` | string | Control identifier from control-library.yaml (e.g., "PM-C-001") |
| `control_name` | string | Human-readable name from control-library.yaml |
| `domain` | string | One of: party_master, operational_unit, financial_ledger, org_hierarchy, reference_data, geography |
| `dimension` | string | One of the 7 DQ dimensions |
| `severity` | string | high, medium, or low |
| `grain` | string | "transaction" (raw.va_fy2023_contracts) or "award" (governed.v_award_grain) |
| `records_evaluated` | integer | Row count of the population checked by this control |
| `records_failed` | integer | Row count that violated the control rule |
| `fail_rate_pct` | float | `records_failed / records_evaluated * 100` — percentage (0–100) |
| `threshold_metric` | string | Metric name from control-library.yaml threshold block |
| `threshold_value` | float | Threshold value from control-library.yaml (fraction, 0.0–1.0) |
| `status` | string | "pass", "fail", or "not_run" |
| `not_run_reason` | string or null | Populated when status = "not_run"; null otherwise |
| `run_timestamp` | ISO 8601 | UTC timestamp of this specific control's execution |
| `note` | string or null | Optional annotation (e.g., snapshot timeliness note) |

---

## Grain Definitions

| Grain label | PostgreSQL object | Description |
|---|---|---|
| `transaction` | `raw.va_fy2023_contracts` | One row per USAspending transaction (50,000 rows in Phase 1) |
| `award` | `governed.v_award_grain` | One row per distinct `contract_award_unique_key` (44,141 rows in Phase 1) |

The award-grain view is defined in `reference-implementation/sql/views/v_award_grain.sql`.
Collapse rules: `total_dollars_obligated` = MAX across transactions (running total),
`sum_federal_action_obligation` = SUM of `federal_action_obligation`, `first_action_date` = MIN(`action_date`).

---

## Threshold Evaluation

The `threshold_value` in the control library is a **fraction** (0.0 = 0%, 0.001 = 0.1%).
The runner converts it to a percentage for comparison against `fail_rate_pct` (0–100 scale).

Example: threshold `{metric: null_rate, operator: lte, value: 0.001}` passes when
`fail_rate_pct <= 0.1`.

---

## Special Cases

**FL-T-001 (data_timeliness):** This control always returns `status: pass` for a pinned
historical snapshot. The data is expected to be older than 60 days. The `note` field
documents this. No threshold enforcement applies to historical snapshots.

**PM-U-001 (recipient_uei_uniqueness):** Runs at a derived grain: one row per distinct
`recipient_uei`. The metric counts UEIs with more than one distinct `recipient_name`,
not the same UEI appearing on multiple transactions (which is expected and correct).

**OU-U-001 (award_id_uniqueness):** Runs at `award` grain against `governed.v_award_grain`,
which collapses transactions to one row per `contract_award_unique_key`. This control
correctly does NOT flag the same award appearing on multiple transactions as a duplicate.
