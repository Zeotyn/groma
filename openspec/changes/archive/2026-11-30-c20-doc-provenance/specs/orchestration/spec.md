## MODIFIED Requirements

### Requirement: Final summary
The orchestrator SHALL end with a summary listing files created, findings by severity, and one concrete next action. It SHALL report the open decisions and the open doc questions (entries of the groups Vision, Concept, Glossary and Architecture) in `docs/_groma/open-questions.md`. When either count is above 0, the summary SHALL say in two or three sentences what groma found, that only the people on the project know why decisions were made and what the project is for, and that groma therefore asks instead of guessing. The next action SHALL be `/groma-adrs` when decisions are open, else `/groma-docs` when doc questions are open, unless a pending install or a missing git identity comes first.

#### Scenario: Summary after brownfield run
- **WHEN** a brownfield run completes with 3 stale docs, 0 ADRs found, 4 decision candidates and 3 doc questions
- **THEN** the summary lists the created files, reports "0 ADRs found, 4 decisions to confirm", "3 doc questions" and "3 stale docs", explains why groma asks, and names `/groma-adrs` as the next action

#### Scenario: Only doc questions open
- **WHEN** a greenfield run leaves 2 doc questions and no decision
- **THEN** the summary names `/groma-docs` as the next action

#### Scenario: Nothing open
- **WHEN** the run leaves no open decision, no open doc question and nothing pending
- **THEN** the summary has no explanation and names the next action as before, e.g. starting the first change
