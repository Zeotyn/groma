## ADDED Requirements

### Requirement: Decision candidates
When the survey finds decisions visible in the code (runtime, framework, persistence, API style, build and deployment, test approach) that no existing ADR covers, it SHALL record each as a decision candidate with what was chosen and the evidence paths, and SHALL NOT write ADR files for them. groma SHALL carry the candidates into the group "Decisions" of `docs/_groma/open-questions.md`. A project without any ADR SHALL get a `medium` finding "no ADRs" that names the number of candidates and `/groma-adrs` as the action.

#### Scenario: Project without ADRs
- **WHEN** a Node project with Prisma and PostgreSQL has no ADRs
- **THEN** no ADR file with "Derived by groma" exists, the open-questions file has open entries for at least the framework and the database, each citing the files that show the decision, and the findings report has a `medium` finding pointing to `/groma-adrs`

#### Scenario: Decision already recorded
- **WHEN** a project has an ADR "Use PostgreSQL" and uses Express without an ADR
- **THEN** only Express becomes a decision candidate

## REMOVED Requirements

### Requirement: Retroactive ADR proposals
**Reason**: The code shows what was chosen but not why; derived ADRs filled context, drivers, options and justification with guesses that read like recorded decisions.
**Migration**: The survey records decision candidates (requirement "Decision candidates"); `/groma-adrs` turns them, and ADRs that earlier versions derived, into accepted ADRs from the user's answers.
