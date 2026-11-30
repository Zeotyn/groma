---
status: proposed
date: 2026-11-30
decision-makers: Eugen Waldschmidt
evidence: [skills/groma-survey/templates/findings.md, skills/groma-survey/SKILL.md, skills/groma-lay-out/templates/docs/architecture.md]
origin: c20-doc-provenance#D6
---

# Carry a code map draft from the survey to the architecture doc

## Context and Problem Statement

graphify tags its edges `EXTRACTED` or `INFERRED`, but the survey report has no code map section, so in subagent mode lay-out never sees the tags. How does the architecture doc get them?

## Considered Options

* A "Code map draft" section in the findings report
* lay-out reads `.groma/graphify-out/` itself
* A module list without edges

## Decision Outcome

Chosen option: "A "Code map draft" section in the findings report". The findings template gains a "Code map draft" section: modules, entry points and external systems with paths; dependency edges with `EXTRACTED`/`INFERRED` and paths (graphify's tag, `AMBIGUOUS` becoming `INFERRED`; `INFERRED` for edges read from imports in degraded mode). External systems appear only when configuration or a dependency names them. lay-out builds the architecture doc from this section; the diagram draws `INFERRED` edges dashed (`-.->`) and an edge table lists every edge. `report-check.sh` requires the section.

lay-out reading `.groma/graphify-out/` itself lost because it breaks with repomix and degraded maps and duplicates the survey's reading. A module list without edges lost because the architecture doc would lose its building-block view.

### Consequences

Not yet documented.

### Confirmation

Not yet documented.
