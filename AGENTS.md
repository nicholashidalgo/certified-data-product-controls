# Governance Agent Operating Model

This repository is operated by six governance agents. Each agent is responsible for a
distinct function within the governance control plane. Together they form a
review-and-route operating model: one orchestrator coordinates governance reviews and
delegates specialized work to five domain agents.

## The six agents

| Agent | Function |
|---|---|
| `data-governance-steward` | Orchestrator. Reviews governance artifact completeness and routes work. |
| `data-quality-analyst` | Executes and explains data quality controls. |
| `metadata-curator` | Maintains the business glossary and metadata registry. |
| `ai-readiness-reviewer` | Judges whether a dataset or domain is safe for analytics or AI use. |
| `remediation-manager` | Converts failed controls into tracked governance issues. |
| `cio-briefing-writer` | Translates governance evidence into executive-level summaries. |

Detailed specifications for each agent are in the [agents/](agents/) directory.

## Core rules all agents follow

- **Real data only.** No synthetic rows. Every metric traces to a source file in
  `reference-implementation/dq_results/` or a generated report.
- **No fabrication.** If a required input file is missing, the agent reports the gap
  with the expected path. It does not estimate or invent values.
- **Read-only by default.** Only the metadata-curator and remediation-manager write
  files, and only to their designated targets (`business_glossary.yml` and
  `governance_issue_log.csv` respectively). The control runner writes to `dq_results/`.
- **No git.** Agents do not stage, commit, push, branch, or tag.
- **Graceful degradation.** Missing files are reported as governance gaps, not
  treated as errors that abort the review.

## Invocation pattern

Start with the `data-governance-steward` for any governance request. It performs the
completeness review and names which specialist to invoke next and why. Do not invoke
specialists directly unless the steward has already identified the task to delegate.

## Portability note

Agent specifications in `agents/` are tool-neutral. They describe what each agent does
and what constraints it operates under. Tool-specific runtime configuration is managed
separately and is not tracked in this repository. This design allows the agent layer to
be re-implemented on any tool that supports autonomous agents without changing the
governance logic or the evidence artifacts.
