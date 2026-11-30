# docs-interview Specification

## Purpose
TBD - created by archiving change c20-doc-provenance. Update Purpose after archive.
## Requirements
### Requirement: Interview sources
The `groma-docs` skill (`/groma-docs`) SHALL ask about the `open` entries of the groups Vision, Concept, Glossary and Architecture in `docs/_groma/open-questions.md`, in file order. With no such entry it SHALL say so in one line and stop.

#### Scenario: Only decisions open
- **WHEN** the file has open `adr-` entries and no open doc entry
- **THEN** `/groma-docs` says there are no open doc questions, names `/groma-adrs` for the decisions, and writes nothing

### Requirement: One question at a time
Before the first question of a run, the skill SHALL explain in at most three sentences that groma wrote only what a file or the user said and asks for the rest. Each message SHALL hold exactly one question: the entry's `Ask`, its evidence paths and the options answer, not applicable, don't know, skip. The skill SHALL NOT suggest an answer, example or candidate wording. Every entry asked SHALL count toward at most five per run; afterwards it SHALL print `<n> written, <n> dismissed, <n> open` and, while entries are left, ask whether to go on.

#### Scenario: Five per run
- **WHEN** eight doc questions are open and the user answers five
- **THEN** the skill prints "5 written, 0 dismissed, 3 open" and asks whether to go on

### Requirement: Answers become doc text only from the user's words
An answer SHALL replace the entry's open marker in the target section, the `Open question: <id> ...` line and in vision and concept the `Not yet documented.` line above it, with the user's words, rephrased without additions and translated into the doc's language, followed by `Source: interview, <date>`. For a glossary entry the words SHALL go into the `Not yet documented.` cells the entry marks, `interview, <date>` into those rows' Evidence cells, and the pointer line SHALL be removed. The frontmatter `last_reviewed` SHALL become today. The entry SHALL become `answered` with the doc path and section as the "Resolved" result. The skill SHALL change nothing else in the doc.

#### Scenario: Strategy answered
- **WHEN** the user answers `concept-1` with "We import bank CSVs and match them to open invoices"
- **THEN** concept.md's "Solution strategy" holds that sentence and `Source: interview, <date>` instead of the pointer line, `concept-1` is `answered`, and "Resolved" names `docs/concept.md › Solution strategy`

#### Scenario: Pointer line removed by hand
- **WHEN** the user has since edited concept.md and the pointer line for `concept-1` is gone
- **THEN** the skill does not edit concept.md, shows the answer as text to paste, and sets `concept-1` to `answered` with the result "not written: pointer line missing"

### Requirement: Not applicable, unknown and skipped
"Not applicable" SHALL set the entry to `dismissed` with the user's reason and replace the pointer line with `Not applicable: <reason>`. "Don't know" and "skip" SHALL change nothing; the entry stays open for the next run.

#### Scenario: No non-goals
- **WHEN** the user says the project has no non-goals yet
- **THEN** `vision-4` is `dismissed` with that reason and vision.md's "Non-goals" reads `Not applicable: <reason>`

### Requirement: Write scope
The skill SHALL write only `docs/_groma/open-questions.md` and the target section of the docs named in the answered entries' `Becomes` field, and SHALL run `open-questions.sh --check` and `doc-provenance.sh` on the files it changed at the end of the run.

#### Scenario: Other sections untouched
- **WHEN** the user answers `vision-3` (Goals)
- **THEN** only the Goals section and `last_reviewed` of vision.md change, and both checks pass

