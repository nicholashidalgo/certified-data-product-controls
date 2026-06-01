# Data Governance Maturity Model
# Nicholas Hidalgo

Five-level maturity model for data governance programs, with a self-assessment instrument.

---

## The Five Levels

### Level 1 — Initial

Data governance exists informally or not at all. Data quality is managed reactively.
No documented ownership, no data contracts, no systematic quality controls.
Issues are discovered through downstream failures (broken reports, audit findings).

**Indicators:**
- No documented data owners or stewards
- No data quality checks in production pipelines
- No data dictionary or glossary
- Data issues resolved ad hoc, no tracking
- No lineage documentation

---

### Level 2 — Repeatable

Basic governance practices exist for critical data assets but are inconsistently applied.
Some domains have documented owners. Data quality is checked manually or inconsistently.
Issues are tracked informally. There is organizational awareness but no formal program.

**Indicators:**
- Key domains have identified owners
- Informal data quality checks exist for some pipelines
- A business glossary exists but is incomplete
- Some data contracts or SLAs documented
- Issue resolution is tracked but without SLAs or formal workflow

---

### Level 3 — Defined

A formal governance program is in place with documented policies, roles, and processes.
Data contracts cover all critical domains. Machine-readable quality controls run on a schedule.
Issues are tracked with ownership and SLAs. A governance council meets regularly.

**Indicators:**
- All critical domains have documented owners and stewards
- Data contracts exist for all domains with defined grain, keys, and quality thresholds
- Automated DQ controls run against production data on a schedule
- A complete, maintained business glossary and CDE register
- Issue log with severity, owner, and SLA tracking
- Governance council with defined cadence and escalation path
- Lineage maps documented from source to consumer

---

### Level 4 — Managed

Governance is quantitatively managed. DQ metrics are measured, trended, and reported.
SLA compliance is tracked. Governance effectiveness is assessed against targets.
The CIO and business leaders receive regular, evidence-based briefings.

**Indicators:**
- DQ scores tracked over time with trend analysis
- SLA compliance measured and reported for all controls
- AI/analytics readiness assessments completed for high-value domains
- Executive governance briefings produced from evidence (not manually assembled)
- Maturity self-assessments completed annually
- Issue resolution time tracked and improving

---

### Level 5 — Optimized

Governance is continuously improved based on measured outcomes. Predictive controls
identify data risks before they cause downstream failures. Governance is embedded
in product and engineering processes. Data quality is a first-class engineering
concern with automated enforcement at ingestion.

**Indicators:**
- Governance controls integrated into CI/CD pipelines
- Anomaly detection and predictive DQ alerting
- Data contracts enforced at the API/pipeline boundary (contract tests)
- Governance metrics drive investment decisions
- Cross-organization data sharing governed by formal exchange agreements
- Governance program benchmarked against industry standards annually

---

## Self-Assessment Instrument

Rate each dimension 1–5 using the level descriptions above. Honest answers only.

### Dimension 1: Ownership and Accountability

| Question | Score (1–5) |
|---|---|
| Are data owners assigned for all critical domains? | |
| Are steward responsibilities documented and accepted? | |
| Is there an escalation path for data disputes? | |
| Is a governance council meeting on a defined cadence? | |

**Dimension score (average):** ___

---

### Dimension 2: Data Contracts and Documentation

| Question | Score (1–5) |
|---|---|
| Do data contracts exist for all critical domains? | |
| Do contracts define grain, primary keys, and required fields? | |
| Are contracts version-controlled and reviewed on a schedule? | |
| Are contracts consumed by downstream users? | |

**Dimension score (average):** ___

---

### Dimension 3: Data Quality Controls

| Question | Score (1–5) |
|---|---|
| Are DQ controls machine-readable and version-controlled? | |
| Do controls run automatically on a schedule? | |
| Are results stored and traceable (never fabricated)? | |
| Do controls cover all seven DQ dimensions? | |

**Dimension score (average):** ___

---

### Dimension 4: Metadata and Glossary

| Question | Score (1–5) |
|---|---|
| Does a maintained business glossary exist? | |
| Are critical data elements (CDEs) identified and documented? | |
| Is lineage documented from source to consumer for all domains? | |
| Are metadata artifacts reviewed and updated regularly? | |

**Dimension score (average):** ___

---

### Dimension 5: Issue Management and Remediation

| Question | Score (1–5) |
|---|---|
| Are data quality issues tracked in a formal ledger? | |
| Do issues have assigned owners and SLAs? | |
| Is SLA compliance measured and reported? | |
| Are root causes analyzed and controls updated after remediation? | |

**Dimension score (average):** ___

---

### Dimension 6: AI and Analytics Readiness

| Question | Score (1–5) |
|---|---|
| Is AI/analytics readiness assessed per domain? | |
| Are approved and restricted AI use cases documented? | |
| Is lineage and provenance documented for AI training data? | |
| Are data quality thresholds defined for AI use? | |

**Dimension score (average):** ___

---

### Overall Maturity Score

| Dimension | Score |
|---|---|
| Ownership and Accountability | |
| Data Contracts and Documentation | |
| Data Quality Controls | |
| Metadata and Glossary | |
| Issue Management and Remediation | |
| AI and Analytics Readiness | |
| **Overall Average** | |

**Target maturity level:** Level 3 (Defined) for all dimensions within 12 months.
**Aspirational level:** Level 4 (Managed) within 24 months.
