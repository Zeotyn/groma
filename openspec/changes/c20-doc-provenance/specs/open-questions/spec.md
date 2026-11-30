## MODIFIED Requirements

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
