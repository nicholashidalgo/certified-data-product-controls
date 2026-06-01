# Prompt: Full Governance Review

Use this prompt with the `data-governance-steward` agent to trigger a complete
governance review across all domains.

---

Run a full governance review of all six domains: party_master, operational_unit,
financial_ledger, org_hierarchy, reference_data, geography.

For each domain:
1. Check artifact completeness: ownership assigned, CDEs defined and classified,
   glossary terms complete, contract present with all required fields, controls
   have implementation references.
2. Report gaps with exact file paths.
3. Check the latest DQ results in reference-implementation/dq_results/latest.json
   and flag any controls not in pass status.
4. Rank the top governance gaps by severity.
5. Recommend which specialist agents to invoke next and why.

Do not fabricate any finding. If a file is missing, report the path as a gap.
