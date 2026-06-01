# Governance Agents

This directory contains tool-neutral agent specifications for the six governance agents
that operate the data-governance-control-plane. Each specification defines the agent's
purpose, inputs, checks or logic, outputs, and hard boundaries.

These specifications are tool-neutral: they describe what each agent does and what
constraints it operates under, without referencing any specific AI tool, runtime, or
platform. Tool-specific runtime configuration (prompt frontmatter, tool grants, model
assignments) is intentionally excluded from the public repository. See [docs/agents.md](../docs/agents.md)
for the full design rationale.

## Agents

| Agent | Role |
|---|---|
| [data-governance-steward](data-governance-steward.md) | Orchestrator -- completeness review, routes to specialists |
| [data-quality-analyst](data-quality-analyst.md) | Runs and explains DQ controls; reads from `dq_results` |
| [metadata-curator](metadata-curator.md) | Maintains business glossary and metadata registry |
| [ai-readiness-reviewer](ai-readiness-reviewer.md) | Judges AI/analytics fitness, maps to NIST AI RMF |
| [remediation-manager](remediation-manager.md) | Turns failed checks into tracked governance issues |
| [cio-briefing-writer](cio-briefing-writer.md) | Converts evidence into executive language |

## Operating model

The steward is the entry point for any governance request. It performs a completeness
review and routes specialized work to the five domain agents. No agent fabricates data.
Every metric stated by any agent traces to a file in `reference-implementation/dq_results/`
or a generated report. If a required source is absent, the agent reports the gap.

See [AGENTS.md](../AGENTS.md) for the top-level operating model description.
