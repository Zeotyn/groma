## MODIFIED Requirements

### Requirement: Agent evals
Evals SHALL run groma headless against each fixture and SHALL assert the expected outcomes: classification, mandatory docs present, ADRs present or decision candidates recorded in `docs/_groma/open-questions.md`, no ADR derived by groma from code, generated prose docs passing `doc-provenance.sh`, stale docs reported, data-model tags present. Evals SHALL run only on demand (a manual workflow run, or a pull request labeled `eval`) and in a milestone's release gate, never on a schedule and not on every PR, because every run costs API tokens.

#### Scenario: Greenfield eval
- **WHEN** the eval runs on the empty fixture with scripted interview answers
- **THEN** it asserts all mandatory docs and seed ADRs exist, `.groma/config.yaml` is valid and the created vision, concept, glossary, architecture and risks docs pass `doc-provenance.sh`

#### Scenario: Brownfield eval without ADRs
- **WHEN** the eval runs on a brownfield fixture that has no ADRs
- **THEN** it asserts at least two open entries in the group "Decisions" of `docs/_groma/open-questions.md`, the file passes the format check, no ADR file contains "Derived by groma", the created prose docs pass `doc-provenance.sh`, and at least one open entry exists in Vision or Concept

#### Scenario: No scheduled runs
- **WHEN** a day passes without anyone starting the evals workflow or labeling a pull request `eval`
- **THEN** no eval run starts and no API tokens are spent
