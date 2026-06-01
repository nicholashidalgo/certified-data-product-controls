<div align="center">

<img src="docs/assets/logo-placeholder.png" alt="data-governance-control-plane logo" width="120" />

# data-governance-control-plane

**Governance-as-code control plane for federal spending data — real data, auditable controls, zero synthetic rows.**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Python](https://img.shields.io/badge/Python-3.11%2B-3776AB?logo=python&logoColor=white)](pyproject.toml)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-336791?logo=postgresql&logoColor=white)](reference-implementation/config/)
[![dbt](https://img.shields.io/badge/dbt-core-FF694B?logo=dbt&logoColor=white)](reference-implementation/dbt/)
[![Data: USAspending](https://img.shields.io/badge/Data-USAspending.gov-003366)](https://api.usaspending.gov)
[![Version](https://img.shields.io/badge/version-0.1.0-green)](CHANGELOG.md)

</div>

---

An industry-neutral, declarative governance engine that runs machine-readable data quality controls
against real federal spending data, produces evidence artifacts, tracks issues, and is operated by
six specialized Claude Code subagents. The reference implementation is pinned to VA contract awards,
FY2023, sourced live from USAspending.gov.

---

## What this does

| Area | What ships |
|---|---|
| **Control library** | Machine-readable DQ controls across 6 domains and 7 dimensions |
| **Data contracts** | Per-domain contracts (party, ops unit, ledger, org, reference, geography) |
| **Governance artifacts** | Glossary, CDEs, ownership, classification, retention, policies, lineage |
| **Reference implementation** | Python loader → PostgreSQL → dbt → governed tables |
| **Evidence pipeline** | `dq_results/` as the single source of truth; never fabricated |
| **Issue tracking** | `issues/governance_issue_log.csv` — remediation workflow ledger |
| **Audit trail** | `audits/audit_log.jsonl` — append-only, tamper-evident |
| **AI readiness** | Controls mapped to NIST AI RMF; ai-readiness-reviewer subagent |
| **Executive reporting** | CIO briefing writer converts evidence into business language |

---

## Tech stack

| Layer | Technology |
|---|---|
| Ingest | Python 3.11 + requests |
| Warehouse | PostgreSQL 16 (local) |
| Modeling | dbt Core |
| Governance engine | YAML-declared controls + SQL patterns |
| Subagents | Claude Code (6 specialized agents) |
| Consumer layer | Cloudflare Pages (future phase) |

---

## Quick start

```bash
# 1. Clone and install
pip install -e ".[dev]"

# 2. Configure warehouse connection
cp .env.example .env
# edit .env with your local PostgreSQL credentials

# 3. Pull the reference data slice
python ingest/loader.py

# 4. Run dbt (Phase 1+)
cd reference-implementation/dbt && dbt run

# 5. Invoke governance steward
# Use the data-governance-steward subagent to run a full governance review
```

---

## Repository layout

```
framework/          Control library, DQ dimensions, framework crosswalk, maturity model
contracts/          Per-domain data contracts
governance/         Glossary, CDEs, ownership, classification, retention, policies, lineage
reference-implementation/  Config, raw data (gitignored), dbt models, SQL controls, DQ results
ingest/             USAspending loader
issues/             Governance issue ledger
audits/             Append-only audit log
reports/            Generated governance, risk, AI-readiness, and CIO reports
scorecard/          Governance and maturity dashboard
tools/              Utility scripts
tests/              Test suite
```

---

## Data provenance

All data is sourced from [USAspending.gov](https://www.usaspending.gov) (public domain, U.S. federal government).
Reference slice: **Department of Veterans Affairs, FY2023, contract awards**.
No synthetic rows exist anywhere in this repository. See [DATA_CONTRACT.md](DATA_CONTRACT.md) for checksums and full provenance.

---

## Governance subagents

| Agent | Role |
|---|---|
| `data-governance-steward` | Orchestrator — completeness review, routes to specialists |
| `data-quality-analyst` | Runs and explains DQ controls |
| `metadata-curator` | Maintains glossary and metadata |
| `ai-readiness-reviewer` | Judges AI/analytics fitness, maps to NIST AI RMF |
| `remediation-manager` | Turns failed checks into tracked issues |
| `cio-briefing-writer` | Converts evidence into executive language |

---

<div align="center">

Built by **Nicholas Hidalgo**

[LinkedIn](https://linkedin.com/in/nickhidalgo) · [Website](https://nickhidalgo.com) · [nickhidalgo07@gmail.com](mailto:nickhidalgo07@gmail.com)

</div>
