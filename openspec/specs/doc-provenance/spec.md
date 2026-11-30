# doc-provenance Specification

## Purpose
TBD - created by archiving change c20-doc-provenance. Update Purpose after archive.
## Requirements
### Requirement: Every statement has a provenance
In `docs/vision.md`, `docs/concept.md`, `docs/glossary.md`, `docs/architecture.md` and `docs/risks.md` created by groma, every statement SHALL have one of three provenances, and groma SHALL NOT write a statement without one:
- **stated**: from the user's interview answer or a sentence in a project file (README, existing docs, docstrings). groma SHALL rephrase it without adding content and SHALL end the prose section with a line `Source: <path>:<line>` or `Source: interview, <date>`.
- **read from code**: what the code or configuration shows (paths, entry points, dependencies, configured external systems, module edges). groma SHALL tag it `EXTRACTED` (read literally from a file) or `INFERRED` (derived from reading code) with at least one path.
- **open**: intent, goals, meanings, distinctions and boundaries that no file states and the user did not say. The section SHALL read `Not yet documented.`, and for the sections listed under "Doc questions" it SHALL add the line `Open question: <id> in docs/_groma/open-questions.md`.

#### Scenario: Brownfield concept without a strategy in the README
- **WHEN** the README says only "API for invoices" and the user confirmed that purpose sentence
- **THEN** "Solution strategy" in `docs/concept.md` reads `Not yet documented.` and `Open question: concept-1 in docs/_groma/open-questions.md`, and no strategy sentence appears

#### Scenario: Greenfield answer with an addition
- **WHEN** the user said "affiliate links provided by me" and nothing about revenue
- **THEN** concept.md states the affiliate links with `Source: interview, <date>` and contains no sentence about how the operator earns money

#### Scenario: Capabilities read from code
- **WHEN** `src/routes/invoices.ts` registers `POST /invoices`
- **THEN** the "Key capabilities" table lists the capability with that path and the tag `EXTRACTED`, and its "What it gives the user" cell reads `Not yet documented.` unless a file or the user states it

### Requirement: Doc questions
groma SHALL create open-questions entries only for these sections, and only in a doc it created in the same run:

| Doc | Section | Key | Created when |
|---|---|---|---|
| vision | Problem | `vision:problem` | no stated problem |
| vision | Target users | `vision:users` | no stated users |
| vision | Goals | `vision:goals` | no stated goal |
| vision | Non-goals | `vision:non-goals` | no stated non-goal |
| concept | Solution strategy | `concept:strategy` | no stated strategy |
| glossary | a term row | `glossary:<term>` or `glossary:<a>-vs-<b>` | a term from the code without a stated meaning, or two terms the code uses side by side without a stated difference; at most three per run |
| architecture | Building blocks | `architecture:<topic>` | a component boundary or responsibility the code does not show; at most three per run |

Every other section without content SHALL read `Not yet documented.` without a question.

#### Scenario: Two similar entities
- **WHEN** the code defines `Item` and `Product` and no file states how they differ
- **THEN** the glossary has rows for both with the tag `EXTRACTED` and their paths, neither row names the other under "Not to be confused with", and an entry `glossary:item-vs-product` asks whether they are different things

#### Scenario: Cap on glossary questions
- **WHEN** the code shows seven terms without a stated meaning
- **THEN** at most three `glossary:` entries are created in that run, and the other terms' meaning cells read `Not yet documented.`

#### Scenario: Doc not created by groma
- **WHEN** `ARCHITECTURE.md` fills the architecture slot
- **THEN** groma creates no `architecture:` entry

### Requirement: Architecture keeps code-map tags
`docs/architecture.md` SHALL take modules, entry points, external systems and dependency edges from the survey's "Code map draft" with their tags and paths. The context diagram SHALL draw `INFERRED` edges dashed, and a table SHALL list every edge with its tag and evidence. An external system SHALL appear only when configuration or a dependency shows it.

#### Scenario: Inferred edge
- **WHEN** graphify reports `billing → invoices` as `INFERRED` from `src/billing/index.ts:12`
- **THEN** the diagram draws the edge dashed and the edge table lists it with `INFERRED` and that path

### Requirement: Traceable risks
Each row of `docs/risks.md` created by groma SHALL name its source finding (`docs/_groma/findings-<date>.md` and the finding's row number) and the finding's evidence. Impact SHALL be the finding's severity; likelihood SHALL read `not rated`; mitigation SHALL be the finding's suggested action; owner SHALL read `TBD`.

#### Scenario: Risk from a drift finding
- **WHEN** finding 3 of `findings-2026-11-30.md` is a high data-model drift in `db/migrations/0042.sql`
- **THEN** risks.md has a row with impact `high`, likelihood `not rated`, the finding's action as mitigation and evidence naming `findings-2026-11-30.md#3` and `db/migrations/0042.sql`

### Requirement: Provenance check
groma-lay-out SHALL ship a POSIX shell script `doc-provenance.sh` that reads the given docs and the open-questions file and, per problem, prints `error<TAB><file>:<line><TAB><message>`, then `summary<TAB>ok` or `summary<TAB>errors=<n>`, exiting non-zero on errors. It SHALL report a checked prose section with none of: a `Source:` line, an `EXTRACTED` or `INFERRED` tag with a path, `Not yet documented.`, `Not applicable: <reason>`; a table row without evidence; and an `Open question: <id>` line whose id is not in the open-questions file. groma-lay-out SHALL run it on every doc of the five it created and fix what it names.

#### Scenario: Unsourced sentence
- **WHEN** concept.md's "Solution strategy" holds a sentence and no `Source:` line, tag or `Not yet documented.`
- **THEN** the check prints an error naming that section's line and exits 1

#### Scenario: Dangling question pointer
- **WHEN** vision.md says `Open question: vision-4 in docs/_groma/open-questions.md` and the file has no `vision-4`
- **THEN** the check reports the dangling id

