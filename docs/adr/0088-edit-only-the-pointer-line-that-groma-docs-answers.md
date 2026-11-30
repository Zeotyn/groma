---
status: proposed
date: 2026-11-30
decision-makers: Eugen Waldschmidt
evidence: [skills/groma-docs/SKILL.md, AGENTS.md, skills/groma-lay-out/references/provenance.md]
origin: c20-doc-provenance#D5
---

# Edit only the open marker that `groma-docs` answers

## Context and Problem Statement

An answer has to reach the doc. What may `/groma-docs` change in a doc groma created?

## Considered Options

* Replace only the answered open marker
* Write answers to a snippet in the findings report
* Regenerate the section from all answers

## Decision Outcome

Chosen option: "Replace only the answered open marker". An answer replaces exactly the open marker of the entry: the `Open question: <id> ...` line in the target section, with the `Not yet documented.` line above it in vision and concept, by the user's words and a `Source: interview, <date>` line. In the glossary the words go into the marked meaning or "Not to be confused with" cells, `interview, <date>` into those rows' Evidence cells, and the pointer line is removed. The skill also sets `last_reviewed`. Nothing else in the doc changes. When the pointer line is gone (the user edited the doc), the skill writes nothing to the doc, shows the answer to paste, and resolves the entry as "not written: pointer line missing". This is an edit to an existing project file, so AGENTS.md gets an exception next to the one of ADR 0083.

Writing answers to a snippet in the findings report lost because the user would copy each answer by hand and the docs stay empty. Regenerating the section from all answers lost because it overwrites edits the user made since.

### Consequences

Not yet documented.

### Confirmation

Not yet documented.
