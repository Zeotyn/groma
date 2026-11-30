---
status: accepted
date: 2026-11-30
decision-makers: Eugen Waldschmidt
evidence: [skills/groma-lay-out/references/provenance.md, skills/groma-lay-out/SKILL.md, skills/groma-adrs/references/open-questions.md]
origin: c20-doc-provenance#D2
---

# Ask a fixed, capped set of doc questions

## Context and Problem Statement

Open sections need a way to reach the user later. Which sections create a question, and how many?

## Considered Options

* A fixed set of sections with per-run caps
* A question for every `Not yet documented.` section
* No caps on glossary and architecture

## Decision Outcome

Chosen option: "A fixed set of sections with per-run caps". Only these sections create questions: vision Problem, Target users, Goals, Non-goals; concept Solution strategy; glossary terms (at most three per run, entity names first, `<a>-vs-<b>` for two terms the code uses side by side); architecture boundaries (at most three per run). Keys are fixed (`vision:goals`, `concept:strategy`) or derived from the term or topic, so the key-based re-run rule of ADR 0081 applies unchanged. The worst case is eleven doc questions on a first brownfield run. Questions are created only for docs groma created in that run.

A question for every `Not yet documented.` section lost because deployment, runtime view, success measures and constraints would add dozens of questions the user skips, and the file would stop being a list one works through. No caps on glossary and architecture lost because a large code base yields one question per entity.

### Consequences

Not yet documented.

### Confirmation

Not yet documented.
