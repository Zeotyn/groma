## MODIFIED Requirements

### Requirement: Mandatory docs tree
Every project initialized by groma SHALL have `docs/README.md`, `docs/vision.md`, `docs/concept.md`, `docs/architecture.md`, `docs/data-model.md`, `docs/glossary.md`, `docs/risks.md`, `docs/code-style.md` and `docs/adr/` with `docs/adr/README.md`. Vision, concept, glossary, architecture and risks SHALL follow the doc-provenance rule; template guidance text SHALL NOT remain in a generated doc.

#### Scenario: Greenfield
- **WHEN** groma runs in a greenfield project
- **THEN** all mandatory docs exist afterwards, filled from the interview answers with `Source: interview, <date>` where answers exist, and `Not yet documented.` elsewhere, with open questions for the doc-question sections the answers left empty

#### Scenario: Update adds the code-style doc
- **WHEN** a project initialized with groma 0.2 runs groma 0.3 in update mode and no file fills the code-style slot
- **THEN** `docs/code-style.md` is created and added to the findings report as new, and no other doc changes
