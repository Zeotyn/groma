# decision-interview Specification

## Purpose
The `groma-adrs` skill asks the people on a project why the decisions visible in its code were made, and records only their answers as ADRs, so that no ADR carries a reason groma invented.
## Requirements
### Requirement: Interview sources
`/groma-adrs` SHALL take its questions from two sources, in this order: open entries of the group "Decisions" in `docs/_groma/open-questions.md`, then ADR files with `status: proposed`, no `origin` line and the line "Derived by groma from existing code" (written by earlier groma versions). ADRs with an `origin` line belong to a change and SHALL NOT be asked about. When neither source has an item, the skill SHALL say so in one line and stop.

#### Scenario: Earlier derived ADR
- **WHEN** `docs/adr/0003-use-postgresql.md` has `status: proposed`, no `origin` and the "Derived by groma" line, and the open-questions file has no open decision
- **THEN** `/groma-adrs` asks about PostgreSQL

#### Scenario: Change ADR
- **WHEN** an ADR has `status: proposed` and `origin: c4-cache#D1`
- **THEN** `/groma-adrs` does not ask about it

### Requirement: One decision at a time
For each item the skill SHALL first show the decision and its evidence paths, then ask "Was this decided deliberately?" with the options yes, grown (not decided), don't know and skip. Only on yes it SHALL ask why, and then which alternatives were considered, accepting "none". It SHALL ask one question per message, ask only for what the user's replies have not yet given, name no example reason, answer or alternative, and handle at most five items per run, counting items answered with don't know or skip, then print the state ("<n> recorded, <n> dismissed, <n> open") and offer to continue.

#### Scenario: Six candidates
- **WHEN** six decisions are open
- **THEN** the run asks about five, prints the state and asks whether to continue with the sixth

### Requirement: Answers become ADRs only from the user's words
On yes, the skill SHALL write an ADR from the MADR template with `status: accepted`, `decision-makers` from the user's answer or git identity, the evidence paths, the reason as the user gave it in the justification and context, and as considered options only the alternatives the user named; with none named it SHALL write "No alternatives recorded." Template sections the answers do not fill SHALL read "Not yet documented.". For an open-questions entry it SHALL create the ADR numbered after the highest existing one; for an earlier derived ADR it SHALL rewrite that file in place, keeping its number and file name, and build its content from the template and this run's answers only, without the "Derived by groma" line or any earlier section. The ADR index SHALL list the result.

#### Scenario: Deliberate with reason
- **WHEN** the user answers yes, "we needed transactions across invoices and payments", and "MongoDB"
- **THEN** a new ADR with `status: accepted` states that reason, lists PostgreSQL and MongoDB as considered options, has no invented drivers or consequences, and `docs/adr/README.md` lists it

#### Scenario: No alternatives
- **WHEN** the user answers yes with a reason and "none" for alternatives
- **THEN** the ADR's considered options read "No alternatives recorded."

### Requirement: Grown, unknown and skipped decisions
On "grown", the skill SHALL write no ADR, set the entry to `dismissed` with the reason "grown, not decided" and, for an earlier derived ADR, set its status to `rejected` with that reason in "More Information". On "don't know" or "skip" the item SHALL stay `open` and unchanged.

#### Scenario: Grown
- **WHEN** the user answers "grown" for `adr-2`
- **THEN** no ADR file is created, `adr-2` is `dismissed` and "Resolved" has a row for it

#### Scenario: Don't know
- **WHEN** the user answers "don't know" for `adr-3`
- **THEN** `adr-3` stays `open` and the next run asks about it again

### Requirement: Explain before asking
At its first question of a run, the skill SHALL explain in at most three sentences what an ADR records, that the code shows what was chosen but not why, and that only the answers are written. It SHALL talk in the language of the user's latest message, while the files keep the language of their templates.

#### Scenario: German user
- **WHEN** the user's latest message is German
- **THEN** the explanation and questions are German and the ADR is written in English

