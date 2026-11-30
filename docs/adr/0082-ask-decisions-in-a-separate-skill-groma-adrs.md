---
status: proposed
date: 2026-11-30
decision-makers: Eugen Waldschmidt
evidence: [skills/groma-adrs/SKILL.md, skills/groma/SKILL.md, .claude-plugin/marketplace.json, scripts/shared-files.txt]
origin: c19-groma-adrs#D4
---

# Ask decisions in a separate skill `groma-adrs` that holds the format

## Context and Problem Statement

Someone has to ask the user about the decision candidates, after onboarding and as often as needed. Which skill asks, and which skill owns the open-questions format?

## Considered Options

* A new skill `groma-adrs` with SKILL.md, the format reference and `open-questions.sh`
* A section of groma-lay-out
* A mode of `/groma`
* The survey writing the open-questions file

## Decision Outcome

Chosen option: "A new skill `groma-adrs`", because it gives the user a command of its own (`/groma-adrs`) to run when they have time. It owns `references/open-questions.md` and `scripts/open-questions.sh`; groma-lay-out reads and runs vendored copies (`scripts/shared-files.txt`). The survey's findings template replaces "Proposed ADRs" with "Decision candidates", so the survey stays a reader. The skill joins the `groma-docs` bundle; `/groma` names it in its summary as a command for the user, not as a hand-off it follows.

A section of groma-lay-out lost because lay-out runs inside `/groma` and has no command of its own. A mode of `/groma` lost because re-running the orchestrator to answer five questions is heavy. The survey writing the file lost because the survey may run as a subagent that writes no files (ADR 0069).

### Consequences

* Good, because the interview can be re-run at any time, five items at a time.
* Bad, because one more skill description counts against the always-loaded budget (ADR 0071).

### Confirmation

The structure checks `bundles`, `shared` and `adrs` pin the bundle entry, the vendored copies and the skill's files.
