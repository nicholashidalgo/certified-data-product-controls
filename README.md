<div align="center">
<img src="docs/assets/banner.svg" alt="Data Governance Control Plane" width="100%" />
</div>

<div align="center">

# data-governance-control-plane

**Governance-as-code reference implementation for federal spending data. Real data, declarative controls, committed evidence, zero synthetic rows.**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Python](https://img.shields.io/badge/Python-3.11%2B-3776AB?logo=python&logoColor=white)](pyproject.toml)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-336791?logo=postgresql&logoColor=white)](reference-implementation/config/)
[![dbt](https://img.shields.io/badge/dbt-core-FF694B?logo=dbt&logoColor=white)](reference-implementation/dbt/)
[![Data: USAspending](https://img.shields.io/badge/Data-USAspending.gov-003366)](https://api.usaspending.gov)
[![Version](https://img.shields.io/badge/version-0.1.0-green)](CHANGELOG.md)
[![Tests](https://img.shields.io/badge/tests-33%20passing-brightgreen)](tests/)

</div>

---

An industry-neutral, declarative governance engine that runs machine-readable data quality controls against real federal spending data, produces committed evidence artifacts, tracks issues, and is operated by six tool-neutral governance agents. The reference implementation is pinned to a 50,000-row snapshot of VA contract awards, FY2023, sourced from USAspending.gov. This is a governance-as-code reference implementation demonstrating declarative control design, grain-aware SQL patterns, and evidence-first architecture, not an enterprise-wide or full-production deployment.

---

## Why a control plane

| Concern | Without a control plane | With this control plane | Evidence in this repo |
|---|---|---|---|
| Source trust | Data arrives with no recorded origin or integrity check | Pinned source with recorded endpoint, pull date, and SHA-256 checksums | [DATA_CONTRACT.md](DATA_CONTRACT.md) |
| Data quality | Defects surface downstream, often in a report | 25 declarative controls run before use, results recorded | [framework/control-library.yaml](framework/control-library.yaml), [run_20260601T152809Z.json](reference-implementation/dq_results/run_20260601T152809Z.json) |
| Grain control | Aggregations silently double count on multi-row keys | Award controls run on a governed view, transaction controls on raw, grain is explicit | governed.v_award_grain in [lineage_map.yml](governance/lineage/lineage_map.yml) |
| Issue remediation | Problems are found ad hoc and lost | Failed checks become tracked issues with owner and severity | [audits/audit_log.jsonl](audits/audit_log.jsonl) |
| Auditability | No record of what ran or what it found | Append-only run log and committed result evidence | [audits/audit_log.jsonl](audits/audit_log.jsonl), [summary_20260601T152809Z.md](reference-implementation/dq_results/summary_20260601T152809Z.md) |
| AI readiness | Data fed to models with no screening or policy | Readiness controls and usage policy mapped to NIST AI RMF, not a certification | [governance/policies/ai_usage.yml](governance/policies/ai_usage.yml), [data_classification_policy.yml](governance/classification/data_classification_policy.yml) |
| Executive confidence | Trust is asserted | Trust is shown with reproducible evidence | [summary_20260601T152809Z.md](reference-implementation/dq_results/summary_20260601T152809Z.md) |

The controls catch real defects. Control FL-CON-001 found 32 real period-of-performance date inversions in the VA FY2023 snapshot, a 0.064 percent fail rate below the 0.1 percent threshold, status pass.

---

## Architecture

```mermaid
flowchart TD
    A["USAspending.gov<br/>Bulk Download API"] --> B["ingest/loader.py<br/>pull plus SHA-256 checksum"]
    B --> C["PostgreSQL<br/>raw.va_fy2023_contracts<br/>50,000 transactions"]
    C --> D["governed.v_award_grain<br/>44,141 awards"]
    E["framework/control-library.yaml<br/>25 declarative controls"] --> F["tools/control_runner.py"]
    G["reference-implementation/sql/<br/>SQL control patterns"] --> F
    C --> F
    D --> F
    F --> H["reference-implementation/dq_results/<br/>committed evidence"]
    F --> I["audits/audit_log.jsonl<br/>append-only log"]
    H --> J["issues/governance_issue_log.csv<br/>remediation ledger"]
    K["agents/<br/>six governance agents"] -. operate .-> F
    K -. operate .-> H
    K -. operate .-> J
```

---

## How it works

The loader pulls VA FY2023 contract award transactions from the USAspending.gov bulk download API, checksums the file, and writes 50,000 rows to a local PostgreSQL table (`raw.va_fy2023_contracts`) with all 297 columns loaded as TEXT. A dbt model then collapses those rows into a governed award-grain view (`governed.v_award_grain`) with 44,141 distinct awards keyed on `contract_award_unique_key`.

The control runner reads `framework/control-library.yaml`, which declares 25 controls across six domains and seven data quality dimensions. For each control, the runner loads the SQL file referenced by `rule_ref`, executes it at the declared grain, reads the three-column result (`records_evaluated`, `records_failed`, `fail_rate_pct`), and evaluates the result against the control's threshold. Results are written to `reference-implementation/dq_results/` as committed JSON evidence and appended to the append-only JSONL audit log.

### Transaction grain versus award grain

The raw table is transaction grain: one row per USAspending transaction, so a single contract award with three modification transactions appears as three separate rows. Running award-uniqueness checks against the raw table would falsely flag every multi-transaction award as a duplicate, since the same `contract_award_unique_key` legitimately repeats. Transaction-level controls (completeness, validity, consistency, timeliness) run against `raw.va_fy2023_contracts`. Award-level controls (award-key completeness, PIID completeness, award-type validity, obligation completeness, award uniqueness) run against `governed.v_award_grain`, which collapses all transactions for a given award to a single row. This grain separation is the key correctness property of the design: `OU-U-001` (award uniqueness) runs at award grain and correctly reports zero duplicates; running it at transaction grain would produce a false 100% failure rate.

---

## Control execution

```mermaid
sequenceDiagram
    participant L as control-library.yaml
    participant R as control_runner.py
    participant S as SQL control file
    participant P as PostgreSQL
    participant E as dq_results JSON
    participant I as issue ledger
    L->>R: control id, dimension, grain, rule_ref, threshold
    R->>S: load SQL referenced by rule_ref
    R->>P: execute at the declared grain
    P-->>R: records_evaluated, records_failed, fail_rate
    R->>E: write result record, status against threshold
    alt fail_rate exceeds threshold
        R->>I: open remediation issue
    end
```

---

## Evidence summary

<div align="center">

![Transactions](https://img.shields.io/badge/VA_FY2023_transactions-50%2C000-555555?style=flat-square)
![Awards](https://img.shields.io/badge/distinct_awards-44%2C141-555555?style=flat-square)
![Controls](https://img.shields.io/badge/controls_passed-25%20of%2025-2e7d32?style=flat-square)
![Defects](https://img.shields.io/badge/FL--CON--001_date_inversions_caught-32-b35900?style=flat-square)
![Raw data](https://img.shields.io/badge/raw_data-gitignored%20%2F%20reproducible-555555?style=flat-square)
![Evidence](https://img.shields.io/badge/DQ_evidence-committed-555555?style=flat-square)

</div>

Latest run: `20260601T152809Z`. All numbers below trace to committed files in `reference-implementation/dq_results/`.

| Metric | Value | Source |
|---|---|---|
| Controls executed | 25 of 25 | [run_20260601T152809Z.json](reference-implementation/dq_results/run_20260601T152809Z.json) |
| Controls passed | 25 | [run_20260601T152809Z.json](reference-implementation/dq_results/run_20260601T152809Z.json) |
| Controls failed | 0 | [run_20260601T152809Z.json](reference-implementation/dq_results/run_20260601T152809Z.json) |
| Transaction rows evaluated | 50,000 | [DATA_CONTRACT.md](DATA_CONTRACT.md) |
| Distinct awards evaluated | 44,141 | [DATA_CONTRACT.md](DATA_CONTRACT.md) |

**FL-CON-001 (date_period_consistency):** This control found 32 real period-of-performance date inversions (end date before start date) in the VA FY2023 snapshot, a 0.064% fail rate against a 0.1% threshold, status pass. These are real source-data defects in FPDS reporting caught by the control plane, not fabricated. The finding is preserved in full in:

- [reference-implementation/dq_results/latest.json](reference-implementation/dq_results/latest.json)
- [reference-implementation/dq_results/run_20260601T152809Z.json](reference-implementation/dq_results/run_20260601T152809Z.json)
- [reference-implementation/dq_results/summary_20260601T152809Z.md](reference-implementation/dq_results/summary_20260601T152809Z.md)

---

## Tech stack

| Layer | Technology |
|---|---|
| Ingest | Python 3.11 |
| Warehouse | PostgreSQL 16 (local) |
| Modeling | dbt Core |
| Governance engine | YAML-declared controls plus SQL patterns |
| Governance agents | Six tool-neutral specifications in [agents/](agents/) |
| Consumer layer | Planned future phase |

---

## Quick start

```bash
# 1. Clone and install
pip install -e ".[dev]"

# 2. Configure warehouse connection
cp .env.example .env
# edit .env with your PostgreSQL credentials (PGHOST, PGPORT, PGDATABASE, PGUSER, PGPASSWORD)

# 3. Pull the reference data slice
python ingest/loader.py

# 4. Load into PostgreSQL
python ingest/pg_loader.py

# 5. Run dbt to create the governed view
cd reference-implementation/dbt && dbt run

# 6. Run all 25 DQ controls
python tools/control_runner.py

# 7. Review results
cat reference-implementation/dq_results/latest.json
```

---

## Repository layout

```
agents/             Tool-neutral governance agent specifications
framework/          Control library, DQ dimensions, framework crosswalk, maturity model
contracts/          Per-domain data contracts
governance/         Glossary, CDEs, ownership, classification, retention, policies, lineage
reference-implementation/  Config, raw data (gitignored), dbt models, SQL controls, DQ results
ingest/             USAspending loader
issues/             Governance issue ledger
audits/             Append-only audit log
reports/            Generated governance, risk, AI-readiness, and CIO reports
scorecard/          Governance and maturity dashboard
tools/              Control runner and utility scripts
tests/              Test suite (33 tests; live integration tests skip without a database)
docs/               Reader-facing documentation
prompts/            Tool-neutral invocation prompts
```

---

## Governance agents

The `agents/` directory holds tool-neutral agent specifications: each file describes what an agent does, what inputs it consumes, what outputs it produces, and what hard boundaries it operates within, without referencing any specific AI tool or runtime platform. Tool-specific runtime configuration is intentionally excluded from the public repository for portability and tool-neutrality. See [AGENTS.md](AGENTS.md) for the operating model and [docs/agents.md](docs/agents.md) for the design rationale.

| Agent | Role |
|---|---|
| `data-governance-steward` | Orchestrator: completeness review, routes to specialists |
| `data-quality-analyst` | Runs and explains DQ controls |
| `metadata-curator` | Maintains glossary and metadata |
| `ai-readiness-reviewer` | Reviews AI/analytics fitness criteria, maps to NIST AI RMF |
| `remediation-manager` | Turns failed checks into tracked issues |
| `cio-briefing-writer` | Converts evidence into executive language |

The repo includes AI-readiness controls and review criteria mapped to NIST AI RMF (Govern, Map, Measure, Manage). These provide a structured fitness assessment for any domain in the control plane; they do not certify any dataset as fully AI-ready.

---

## Data provenance and reproducibility

All data is sourced from [USAspending.gov](https://www.usaspending.gov) (public domain, U.S. federal government). Reference slice: Department of Veterans Affairs, FY2023, contract awards, 50,000-row pinned snapshot. No synthetic rows exist anywhere in this repository.

The raw CSV is gitignored and reproducible from the loader. Checksums and full pull provenance are in [DATA_CONTRACT.md](DATA_CONTRACT.md). The 50,000-row and 44,141-award counts are verified by a live local run and reproducible by re-running the loader and control runner against a configured PostgreSQL instance. They are not proven by the test suite; the live PostgreSQL integration tests skip without a database.

---

<div align="center">

**Nicholas Hidalgo**

[github.com/nicholashidalgo](https://github.com/nicholashidalgo) · [nicholashidalgo.com](https://nicholashidalgo.com) · [nicholas@nicholashidalgo.com](mailto:nicholas@nicholashidalgo.com)

</div>
