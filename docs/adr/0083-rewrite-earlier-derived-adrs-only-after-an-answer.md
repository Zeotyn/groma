---
status: proposed
date: 2026-11-30
decision-makers: Eugen Waldschmidt
evidence: [skills/groma-adrs/SKILL.md, skills/groma/references/upgrades.md]
origin: c19-groma-adrs#D5
---

# Rewrite earlier derived ADRs only after an answer

## Context and Problem Statement

Projects set up with groma 0.4.0 or earlier hold ADRs derived from code (`status: proposed`, no `origin`, a "Derived by groma" line). What happens to them?

## Considered Options

* Ask about them in `/groma-adrs` and rewrite or reject each one only after an answer
* Leave them and write new ADRs next to them
* Delete them
* Convert them into open-questions entries on `/groma update`

## Decision Outcome

Chosen option: "Ask about them in `/groma-adrs`", because the user's answer turns them into real decisions without a second ADR for the same subject. They are the interview's second source. On yes the skill rewrites the file in place from the answers (same number and file name, `status: accepted`); on "grown" it sets `status: rejected` with the reason in "More Information"; on "don't know" or "skip" the file stays unchanged. This is authored work the user asks for in the interview, the same kind of exception as ADR edits inside a change (ADR 0025).

New ADRs next to them lost because one decision would have two ADRs. Deleting lost because groma never deletes project files. Converting on update lost because it rewrites files the user may have edited, without asking.

### Consequences

* Good, because nothing changes in an existing project until the user answers.
* Bad, because groma-adrs edits an existing project file, which the additive-writes rule otherwise forbids.

### Confirmation

The decision-interview spec scenarios "Earlier derived ADR" and "Change ADR" describe which ADRs are asked about.
