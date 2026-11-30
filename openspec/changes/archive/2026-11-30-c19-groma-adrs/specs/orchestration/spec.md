## MODIFIED Requirements

### Requirement: Final summary
The orchestrator SHALL end with a summary listing files created, findings by severity, and one concrete next action. When `docs/_groma/open-questions.md` has open decisions, the summary SHALL say in two or three sentences how many decisions groma found in the code, that an ADR records why a decision was made, which only the people on the project know, and that groma therefore asks instead of guessing; the next action SHALL then be `/groma-adrs`, unless a pending install or a missing git identity comes first.

#### Scenario: Summary after brownfield run
- **WHEN** a brownfield run completes with 3 stale docs, 0 ADRs found and 4 decision candidates
- **THEN** the summary lists the created files, reports "0 ADRs found, 4 decisions to confirm" and "3 stale docs", explains why groma asks about the decisions, and names `/groma-adrs` as the next action

#### Scenario: Nothing open
- **WHEN** the run leaves no open decision and nothing pending
- **THEN** the summary has no ADR explanation and names the next action as before, e.g. starting the first change
