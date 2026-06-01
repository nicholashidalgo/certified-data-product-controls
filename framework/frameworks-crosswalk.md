# Governance Frameworks Crosswalk
# Nicholas Hidalgo

Maps this control plane's operating-model components to four external governance frameworks.

| Component | DAMA-DMBOK Knowledge Area | DCAM Capability Area | ISO 8000 | NIST AI RMF Function |
|---|---|---|---|---|
| Control library (`control-library.yaml`) | Data Quality Management | Data Quality Management | Data quality requirements (Part 8) | MEASURE — quantify data quality risk |
| Data contracts (`contracts/`) | Data Architecture, Data Modeling & Design | Data Architecture | Data exchange (Part 110) | GOVERN — establish accountability and expectations |
| Business glossary (`governance/glossary/`) | Data Governance, Metadata Management | Metadata Management | Master data concepts (Part 2) | GOVERN — shared vocabulary for AI risk communication |
| Critical data elements (`governance/cde/`) | Data Governance, Reference & Master Data Mgmt | Data Governance | Master data portability (Part 115) | GOVERN — identify high-risk data assets |
| Ownership registry (`governance/ownership/`) | Data Governance | Data Governance | Provenance (Part 2) | GOVERN — accountability assignments |
| Classification policy (`governance/classification/`) | Data Security | Data Security Management | — | GOVERN — access and sensitivity controls |
| Retention policy (`governance/retention/`) | Data Storage & Operations | Data Lifecycle Management | — | GOVERN — lifecycle risk management |
| Access policy (`governance/policies/access.yml`) | Data Security | Data Security Management | — | GOVERN — access control |
| AI usage policy (`governance/policies/ai_usage.yml`) | Data Governance | Data Governance | — | GOVERN — AI use boundaries and approved cases |
| Data quality policy (`governance/policies/data_quality.yml`) | Data Quality Management | Data Quality Management | Data quality measurement (Part 61) | MEASURE — DQ thresholds and SLAs |
| Lineage map (`governance/lineage/`) | Data Architecture, Metadata Management | Metadata Management | Provenance (Part 2) | MAP — document data origin and flow |
| SQL control patterns (`reference-implementation/sql/`) | Data Quality Management | Data Quality Management | Data quality rules (Part 8) | MEASURE — operationalize controls |
| DQ results (`reference-implementation/dq_results/`) | Data Quality Management | Data Quality Management | Data quality measurement results (Part 61) | MEASURE — evidence of control execution |
| Issue log (`issues/governance_issue_log.csv`) | Data Quality Management | Data Governance | — | RESPOND — track and remediate data quality failures |
| Audit log (`audits/audit_log.jsonl`) | Data Governance | Data Governance | Traceability (Part 2) | GOVERN + RESPOND — tamper-evident evidence chain |
| Maturity model (`framework/maturity-model.md`) | Data Governance | Data Governance Maturity | — | GOVERN — organizational capability assessment |
| AI readiness review (`reports/`) | Data Governance | Data Quality Management | — | MAP + MEASURE — fitness for AI/analytics use |
| CIO briefing (`reports/`) | Data Governance | Data Governance | — | GOVERN — executive accountability |

---

## Framework notes

**DAMA-DMBOK** (Data Management Body of Knowledge, v2): 11 knowledge areas covering the full data management lifecycle. This control plane most directly addresses Data Governance, Data Quality Management, Metadata Management, and Data Architecture.

**DCAM** (Data Management Capability Assessment Model, EDM Council): Capability-area model for financial-industry data management maturity. Key areas addressed here: Data Governance, Data Quality Management, Metadata Management, Data Architecture, Data Lifecycle Management.

**ISO 8000** (Data Quality — Master Data): International standard for master data portability, quality characteristics, and exchange. Relevant parts: Part 2 (vocabulary), Part 8 (information quality), Part 61 (exchange of characteristic data), Part 110 (syntax, semantic encoding), Part 115 (master data portability).

**NIST AI RMF** (AI Risk Management Framework, 2023): Four core functions — GOVERN, MAP, MEASURE, RESPOND. This control plane operationalizes all four: GOVERN through policies and ownership, MAP through lineage and contracts, MEASURE through DQ controls and results, RESPOND through issue tracking and remediation.
