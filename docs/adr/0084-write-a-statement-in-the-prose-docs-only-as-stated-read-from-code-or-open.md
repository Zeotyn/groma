---
status: proposed
date: 2026-11-30
decision-makers: Eugen Waldschmidt
evidence: [skills/groma-lay-out/references/provenance.md, skills/groma-lay-out/SKILL.md, skills/groma-lay-out/templates/docs/concept.md]
origin: c20-doc-provenance#D1
---

# Write a statement in the prose docs only as stated, read from code or open

## Context and Problem Statement

groma-lay-out filled vision, concept, glossary and architecture with plausible readings that look like knowledge, and agents later treat them as fact. What counts as a valid statement in these docs, and how is it marked?

## Considered Options

* Three provenances: stated, read from code, open (not written)
* Tag every sentence
* Allow `INFERRED` for intent and goals
* Leave sections empty without a pointer

## Decision Outcome

Chosen option: "Three provenances: stated, read from code, open (not written)". A statement is *stated* (an interview answer or a project file sentence, rephrased without additions, closed by a `Source:` line), *read from code* (`EXTRACTED` literally from a file, `INFERRED` derived by reading code, each with a path), or *open* (`Not yet documented.`, plus a question pointer for the sections of ADR 0085). The dividing line is what versus why and what for: the code shows what exists and how parts connect; intent, goals, meanings, distinctions and boundaries come only from people or their files. A `Source:` line closes each prose section instead of a citation per sentence, so the docs stay readable; tables get an Evidence column.

Tagging every sentence lost because it makes the prose unreadable and stated sentences have no `EXTRACTED` or `INFERRED` meaning. Allowing `INFERRED` for intent and goals lost because that is the invention this change removes, with a label people skim past. Leaving sections empty without a pointer lost because the gap is invisible to the reader and nothing asks the user later.

### Consequences

Not yet documented.

### Confirmation

Not yet documented.
