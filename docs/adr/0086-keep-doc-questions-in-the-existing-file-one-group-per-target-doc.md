---
status: accepted
date: 2026-11-30
decision-makers: Eugen Waldschmidt
evidence: [skills/groma-adrs/references/open-questions.md, skills/groma-adrs/scripts/open-questions.sh, skills/groma-lay-out/SKILL.md]
origin: c20-doc-provenance#D3
---

# Keep doc questions in the existing file, one group per target doc

## Context and Problem Statement

Doc questions need a home. Where do they live, and how does a doc point at one?

## Considered Options

* Four groups in `docs/_groma/open-questions.md`, one per target doc, with a plain pointer line
* A second file for doc questions
* One group "Docs"
* Markdown anchors

## Decision Outcome

Chosen option: "Four groups in `docs/_groma/open-questions.md`, one per target doc, with a plain pointer line". Four groups join Decisions: Vision (`vision-`), Concept (`concept-`), Glossary (`glossary-`), Architecture (`architecture-`), in that order, each only when it has an entry. `Becomes` names `<doc> › <section>`; `Evidence` may read `none` for a question no file points at (vision goals in an empty README). The format reference in groma-adrs stays the single source and is vendored to groma-lay-out and groma-docs; `open-questions.sh` already treats groups generically, so only its tests and the reference change. Docs point at an entry with a plain line `Open question: <id> in docs/_groma/open-questions.md`, not a Markdown anchor: the heading `adr-1 · Title` has no stable slug across renderers.

A second file lost because the user chose one collected document in the c19 exploration. One group "Docs" lost because it loses per-doc counts and the order of working through a doc. Markdown anchors lost because they break when a title changes.

### Consequences

Not yet documented.

### Confirmation

Not yet documented.
