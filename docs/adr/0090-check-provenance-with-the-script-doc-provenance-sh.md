---
status: proposed
date: 2026-11-30
decision-makers: Eugen Waldschmidt
evidence: [skills/groma-lay-out/scripts/doc-provenance.sh, skills/groma-lay-out/references/provenance.md, tests/scripts/doc-provenance.bats]
origin: c20-doc-provenance#D7
---

# Check provenance with the script `doc-provenance.sh`

## Context and Problem Statement

The provenance rule needs a check that runs without a paid model call. What checks it?

## Considered Options

* A script `doc-provenance.sh` in groma-lay-out
* Rely on the skill text alone
* An LLM judge in the evals only

## Decision Outcome

Chosen option: "A script `doc-provenance.sh` in groma-lay-out". `skills/groma-lay-out/scripts/doc-provenance.sh <open-questions file> <doc>...` checks the sections listed in `references/provenance.md` (the per-doc section table, also used by the skill): a prose section needs a `Source:` line, a tag with a path, `Not yet documented.` or `Not applicable: <reason>`; a table row needs an Evidence cell; every `Open question: <id>` must exist in the file. It prints `error<TAB><file>:<line><TAB><message>` and `summary<TAB>ok|errors=<n>`, like `open-questions.sh`. lay-out and groma-docs run it; bats tests and the evals call it. It cannot judge whether a stated sentence adds content; that stays in the skill rules and the eval review.

Relying on the skill text alone lost because c19 showed that a script check is what makes the rule testable without paid runs. An LLM judge in the evals only lost because it costs tokens on every run and does not help the skill fix its own output.

### Consequences

Not yet documented.

### Confirmation

Not yet documented.
