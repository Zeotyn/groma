---
status: accepted
date: 2026-11-30
decision-makers: Eugen Waldschmidt
evidence: [skills/groma-adrs/references/open-questions.md, skills/groma-adrs/scripts/open-questions.sh]
origin: c19-groma-adrs#D3
---

# Key open questions by subject, never reuse ids, keep resolved entries

## Context and Problem Statement

`/groma` runs again on the same project. How does a re-run avoid duplicates and avoid asking again about a decision the user already dismissed?

## Considered Options

* A stable `Key` per entry (`adr:<area>`), permanent ids, resolved entries kept
* Matching entries by title
* Deleting resolved entries
* YAML instead of Markdown

## Decision Outcome

Chosen option: "A stable `Key` per entry", because a key names the subject and does not change wording between runs. A re-run adds an entry only for a key not yet in the file, whatever its status; ids (`adr-<n>`) are never reused. Answered and dismissed entries stay, with a row in "Resolved", so a dismissal is final until the user edits the file. `open-questions.sh` lists the entries and, with `--check`, validates ids, keys, statuses, fields and counts.

Titles lost because they are prose and produce duplicates. Deleting resolved entries lost because the next run would ask again. YAML lost because the file is written for people reading the docs tree.

### Consequences

* Good, because a script can check the file and the evals can assert on it.
* Bad, because a free-form key outside the fixed area list can still duplicate a subject under another name.

### Confirmation

`tests/scripts/open-questions.bats`: a repeated key fails the check and names both ids.
