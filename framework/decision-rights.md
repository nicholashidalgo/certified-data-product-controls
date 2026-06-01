# Decision Rights, RACI, and Governance Structure
# Nicholas Hidalgo

---

## RACI Matrix

R = Responsible (does the work), A = Accountable (owns the outcome),
C = Consulted (provides input), I = Informed (receives output).

| Activity | Data Owner | Data Steward | Data Engineer | Analytics Lead | CIO/Executive |
|---|---|---|---|---|---|
| Define data contract | A/R | R | C | C | I |
| Approve data contract | A | C | I | I | I |
| Maintain business glossary | C | A/R | I | C | I |
| Classify data fields | A | R | C | C | I |
| Define DQ thresholds | A | R | C | C | I |
| Run DQ controls | I | C | A/R | C | I |
| Triage DQ issues (P1/P2) | A | R | R | C | I |
| Triage DQ issues (P3/P4) | C | A/R | R | C | I |
| Approve AI use cases | A | C | I | R | A |
| Publish CIO governance briefing | I | C | I | C | A/R |
| Conduct maturity assessment | C | R | C | C | A |
| Approve schema changes | A | C | R | C | I |
| Grant data access | A | R | C | I | I |
| Audit log review | C | A/R | C | I | I |

---

## Governance Council

**Purpose:** Oversee the governance program, resolve cross-domain disputes, approve
policy changes, and review maturity and DQ trends.

**Members:**
- CIO or delegate (chair)
- Domain data owners (one per domain)
- Analytics Lead
- Data Engineering Lead

**Cadence:** Monthly standing meeting. Emergency convening within 48 hours for P1 issues.

**Quorum:** CIO + at least two domain owners.

**Outputs:** Meeting minutes → `audits/audit_log.jsonl`; approved decisions → policy files.

---

## Stewardship Forum

**Purpose:** Operational governance — triage issues, review control results, update glossary,
coordinate cross-domain lineage changes.

**Members:** All data stewards, data engineering representative.

**Cadence:** Bi-weekly. Ad hoc for P2 issues requiring cross-steward coordination.

**Outputs:** Updated `issues/governance_issue_log.csv`; updated governance artifacts.

---

## Escalation Paths

```
P4 / Low severity issue
  → Data Steward owns and resolves within 30 days
  → No council escalation required

P3 / Medium severity issue
  → Data Steward triages within 5 days
  → Escalate to Stewardship Forum if unresolved after 14 days
  → SLA: resolved within 30 days

P2 / High severity issue
  → Data Owner notified within 24 hours
  → Data Steward triages within 2 business days
  → Stewardship Forum reviews at next scheduled meeting
  → Escalate to Governance Council if unresolved after 14 days
  → SLA: resolved within 14 days

P1 / Critical severity issue
  → CIO notified within 4 hours
  → Data Owner and Steward engaged immediately
  → Emergency Governance Council convened within 48 hours
  → SLA: mitigation within 3 days; resolution within 7 days
  → Post-incident review required within 30 days
```

---

## Policy Change Process

1. Steward or owner proposes change (edit to governance YAML or markdown).
2. Stewardship Forum reviews at next scheduled meeting.
3. If policy affects AI use, Analytics Lead is consulted.
4. Data Owner approves.
5. Governance Council notified (or approves for major changes).
6. Change committed by human committer; audit log entry appended.

---

## Data Contract Lifecycle

| Stage | Trigger | Owner | Review frequency |
|---|---|---|---|
| Draft | New data source or domain | Data Steward | At creation |
| Active | Owner approval | Data Owner | Quarterly |
| Under review | Schema change or SLA breach | Data Steward | As needed |
| Deprecated | Source decommissioned | Data Owner | At decommission |
