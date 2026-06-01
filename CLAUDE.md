# data-governance-control-plane

Governance-as-code control plane. An industry-neutral engine that runs declarative
governance controls against real data, produces evidence, tracks issues, and is
operated by six Claude Code subagents. The reference implementation runs on real
USAspending.gov federal spending data.

## Standing rules for every agent

- Real data only. No synthetic rows. If a slice cannot be sourced real, it is
  disclosed in DATA_CONTRACT.md and never appears as synthetic on the scorecard.
- Never run git. Only Nicholas commits. Do not stage, commit, push, branch, or tag.
- Never fabricate a number. Every metric an agent reports traces to a file in
  reference-implementation/dq_results/ or to a generated report. If the source file
  is absent, report the metric as not yet measured.
- Degrade gracefully. If a referenced file is missing, report it as a governance gap
  with the expected path. Do not invent its contents.
- Minimal code comments. At most a one-line file purpose plus author credit
  (Nicholas Hidalgo). No inline logic narration.
- Read-only database access for any connected tooling. No write or admin credentials.
- No Supabase. PostgreSQL local. dbt for the modeling layer. Cloudflare Pages for the
  consumer layer, never Vercel.

## Repository map

```
framework/control-library.yaml        machine-readable control register (source of truth for controls)
framework/dq-dimensions.md             completeness, validity, uniqueness, consistency, timeliness, integrity, conformity
framework/frameworks-crosswalk.md      DAMA-DMBOK, DCAM, ISO 8000, NIST AI RMF
framework/maturity-model.md            five-level model + self-assessment
contracts/                             per-domain data contracts (party, operational unit, financial ledger, org, reference, geography)
governance/glossary/business_glossary.yml
governance/cde/critical_data_elements.yml
governance/ownership/data_owners_stewards.yml
governance/classification/data_classification_policy.yml
governance/retention/retention_policy.yml
governance/policies/{access,ai_usage,data_quality}.yml
governance/lineage/lineage_map.yml
reference-implementation/config/       domain map and source connection for the USAspending instance
reference-implementation/data/         loaded real data (raw, processed, reference)
reference-implementation/dbt/          modeling layer
reference-implementation/sql/          domain check implementations
reference-implementation/dq_results/   control results, the only source of truth for DQ metrics
issues/governance_issue_log.csv        remediation workflow ledger
audits/audit_log.jsonl                 append-only audit evidence
reports/                               generated governance, risk, AI-readiness, and CIO reports
scorecard/                             governance + maturity dashboard
```

## Data quality dimensions

completeness, validity, uniqueness, consistency, timeliness, integrity, conformity.
Every control in control-library.yaml is tagged with one dimension.

## Reference substrate (0.1.0)

USAspending.gov, single source. Domains map as: party master to recipients (UEI,
parent recipient); operational unit to prime awards; financial ledger to award
transactions; organizational hierarchy to awarding and sub-agency; reference data to
NAICS, PSC, Assistance Listing, agency codes, FIPS; geography to place of performance.
SAM.gov verification and a second-industry instance are later phases, not 0.1.0.

## Reconciliation discipline

Do not assert any reconciliation result until a loader run confirms grain and award
identifiers support direct comparison, and the result exists in dq_results. Until then,
controls describe the pattern, not a measured outcome.

## The six governance subagents

- data-governance-steward: orchestrator and completeness reviewer, routes to specialists
- data-quality-analyst: runs and explains controls
- metadata-curator: maintains glossary and metadata
- ai-readiness-reviewer: judges analytics and AI fitness, mapped to NIST AI RMF
- remediation-manager: turns failed checks into governance issues
- cio-briefing-writer: converts evidence into executive language
