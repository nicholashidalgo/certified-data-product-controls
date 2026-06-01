# Governance Agents

## What is in `agents/`

The `agents/` directory contains tool-neutral agent specifications for the six
governance agents that operate this control plane. Each file defines an agent's
purpose, the inputs it consumes, the checks or logic it applies, the outputs it
produces, and the hard boundaries it operates within.

These specifications are deliberately tool-neutral. They describe the governance
behavior of each agent without referencing any specific AI tool, runtime platform,
model provider, or configuration format. This is a design choice, not an omission.

## Why tool-neutral specifications

Separating the governance logic from the runtime configuration serves two goals:

1. **Portability.** The agent layer can be re-implemented on any tool that supports
   autonomous agents -- a different AI provider, a different orchestration framework,
   or a custom runner -- without changing the governance contracts, the SQL controls,
   or the evidence artifacts. The specifications in `agents/` describe what each agent
   must do; how it is wired up to a specific runtime is a local concern.

2. **Auditability.** The public repository tracks the governance logic (what checks
   are run, what decisions are made, what outputs are required). Tool-specific
   configuration files -- which may contain model names, tool grants, or platform
   credentials -- belong in local configuration that is not committed. This keeps
   the public record clean and focused on governance substance.

Tool-specific runtime configuration is intentionally excluded from the public
repository. It lives in local files that are covered by `.gitignore`.

## The six agents

### data-governance-steward

The entry point for any governance request. Performs a completeness review of
governance artifacts across ownership, critical data elements, classification,
glossary, and contracts. Routes specialized work to the five domain agents.

### data-quality-analyst

Executes the data quality controls declared in `framework/control-library.yaml`
by running the SQL files they reference. Reads results from
`reference-implementation/dq_results/` and explains failures by control id and
data quality dimension.

### metadata-curator

Owns the business glossary at `governance/glossary/business_glossary.yml`. Enforces
that every business term has a definition, owner, and grain. Audits for undefined
acronyms, columns without descriptions, duplicate terms, and inconsistent definitions.

### ai-readiness-reviewer

Judges whether a dataset or domain is safe for analytics or AI use. Evaluates seven
readiness gates -- approved definitions, restricted-field screening, access policy, AI
usage policy, data quality score, lineage, and audit logging -- and maps the verdict to
the NIST AI RMF functions: Govern, Map, Measure, Manage.

### remediation-manager

Converts failed data quality controls into tracked governance issues in
`issues/governance_issue_log.csv`. Assigns severity, root cause category, owner role,
and SLA based on the control register and ownership registry.

### cio-briefing-writer

Translates governance evidence into executive-level summaries covering data trust score,
top risks, remediation progress, business impact, and next governance priorities.
Every figure it states traces to a source file.

## Operating rules

All six agents share these constraints:

- Real data only. No synthetic rows. Every metric traces to `dq_results/` or a
  generated report.
- No fabrication. If a required input is missing, the agent reports the gap.
- Read-only by default. Only the metadata-curator, remediation-manager, and the
  control runner write files, each only to their designated targets.
- No git. Agents do not stage, commit, push, branch, or tag.

See [AGENTS.md](../AGENTS.md) for the top-level operating model and
[agents/README.md](../agents/README.md) for the full agent index.
