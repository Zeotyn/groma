---
status: proposed
date: 2026-11-30
decision-makers: Eugen Waldschmidt
evidence: [skills/groma-adrs/references/open-questions.md, skills/groma-lay-out/SKILL.md]
origin: c19-groma-adrs#D2
---

# Collect guesses in one file `docs/_groma/open-questions.md`, owned by groma

## Context and Problem Statement

Decision candidates need a place where the user finds them after onboarding and where answers carry over between runs. Where do the things groma could only guess live?

## Considered Options

* One collected file `docs/_groma/open-questions.md` that groma updates in place
* An "Open questions" section in each doc
* A dated file per run, like the findings report
* A file under `.groma/`

## Decision Outcome

Chosen option: "One collected file `docs/_groma/open-questions.md`", because the user works through one list instead of questions spread over seven docs. groma appends entries, changes an entry's status and recomputes the counts table, and never rewrites an answer. Structure: frontmatter, title, a two-sentence explanation, a counts table (group × Open/Answered/Dismissed), one section per group, a "Resolved" table. groma-lay-out writes it from the survey's candidates; `/groma-adrs` updates it.

Sections per doc lost because the questions would be scattered. A dated file per run lost because answers would not carry over. `.groma/` lost because the file is meant to be read by people.

### Consequences

* Good, because later changes can add groups (vision, glossary, ...) to the same file.
* Bad, because `docs/_groma/` now holds a file groma edits in place, not only output.

### Confirmation

`tests/scripts/open-questions.bats` checks the format through `open-questions.sh --check`.
