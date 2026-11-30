# open-questions Specification

## Purpose
Collects everything groma could only guess about a project in one structured file, `docs/_groma/open-questions.md`, so that guesses become questions for the people on the project instead of content in its docs.
## Requirements
### Requirement: Collected open-questions file
groma SHALL record each statement it could only guess, and that a person must confirm, as an entry in `docs/_groma/open-questions.md` instead of writing it into a doc or ADR. The file SHALL start with frontmatter (`generated_by: groma`, `updated: <date>`), a title, a two-sentence explanation of what the file is and which skills answer it (`/groma-adrs` for decisions, `/groma-docs` for doc questions), and a counts table with one row per group and the columns Open, Answered and Dismissed. One section per group SHALL follow, in the order Decisions, Vision, Concept, Glossary, Architecture, each only when it has an entry, then a "Resolved" section.

#### Scenario: First brownfield run with candidates
- **WHEN** the survey of a project without ADRs finds four decision candidates and no doc question is created
- **THEN** `docs/_groma/open-questions.md` exists with the counts row "Decisions | 4 | 0 | 0", a "Decisions" section with four entries, and an empty "Resolved" section that reads "None yet."

#### Scenario: Decisions and doc questions
- **WHEN** a run records two decision candidates and questions for vision goals and the concept strategy
- **THEN** the counts table has rows Decisions, Vision and Concept in that order, and the sections follow in the same order

#### Scenario: Nothing to ask
- **WHEN** a run finds no candidate, creates no doc question and the file does not exist
- **THEN** groma does not create the file

### Requirement: Entry structure
Each entry SHALL be a level-3 heading `<id> · <title>` followed by its status in backticks (`open`, `answered` or `dismissed`), and the fields `Key`, `Evidence`, `Ask` and `Becomes`, one per line in this order. The id SHALL be `<group prefix>-<n>`, unique in the file and never reused, with the prefixes `adr` (Decisions), `vision`, `concept`, `glossary` and `architecture`. `Key` SHALL identify the subject: for decisions `adr:<area>`, with area one of runtime, framework, persistence, api-style, build-deploy, test, or a kebab-case name for other areas; for doc questions the keys of the doc-provenance "Doc questions" table. `Evidence` SHALL list project paths, with a line number where one construct shows it, or `none` when a doc question has no file to point at. `Becomes` SHALL name the target: an ADR in `docs/adr/` for decisions, `<doc path> › <section>` for doc questions.

#### Scenario: Decision entry
- **WHEN** the survey finds PostgreSQL configured in `prisma/schema.prisma` line 3
- **THEN** the file holds an entry `### adr-1 · PostgreSQL for persistence` with status `open`, `Key: adr:persistence`, `Evidence:` naming `prisma/schema.prisma:3`, an `Ask:` line and `Becomes:` naming an ADR in `docs/adr/`

#### Scenario: Glossary entry
- **WHEN** lay-out finds `Item` in `src/models/item.ts` and `Product` in `src/models/product.ts` without a stated difference
- **THEN** the file holds `### glossary-1 · Item vs. Product` with `Key: glossary:item-vs-product`, both paths as evidence, an `Ask:` line asking whether they are different things and `Becomes: docs/glossary.md › Item, Product`

### Requirement: Re-runs keep answers
A later groma run SHALL add an entry only when no entry with the same `Key` exists, whatever its status, and SHALL give it the next free number of its group. It SHALL NOT change, renumber or remove existing entries, and SHALL recompute the counts table and `updated`. When an entry is answered or dismissed, its status SHALL change in place and a row `| <id> | <result> | <date> |` SHALL be added to "Resolved", where the result names the ADR path or the reason for dismissal.

#### Scenario: Re-run after a dismissal
- **WHEN** `adr-2` (`Key: adr:framework`) was dismissed as "grown, not decided" and `/groma` runs again on the unchanged project
- **THEN** no new framework entry is added, `adr-2` stays `dismissed`, and the user is not asked about it again

#### Scenario: New candidate later
- **WHEN** entries `adr-1` to `adr-4` exist and a re-run finds a new candidate with `Key: adr:api-style`
- **THEN** it is added as `adr-5` with status `open` and the Decisions row counts one more open entry

### Requirement: Format check
groma SHALL ship a POSIX shell script that reads the file and prints one line per entry (`<id><TAB><status><TAB><key><TAB><title>`), and with `--check` exits non-zero naming the line when an id repeats, a key repeats, a status is unknown, a field is missing, the counts table disagrees with the entries, an answered or dismissed entry has no "Resolved" row, or a "Resolved" row names an id that matches no entry exactly or whose entry is still `open`.

#### Scenario: Duplicate key
- **WHEN** two entries carry `Key: adr:persistence`
- **THEN** the check exits non-zero and names both ids

#### Scenario: Resolved row for an open entry
- **WHEN** "Resolved" has a row for `adr-1` while `adr-1` is `open` and `adr-10` is `answered`
- **THEN** the check exits non-zero, names the row's line, and reports that `adr-10` has no "Resolved" row

