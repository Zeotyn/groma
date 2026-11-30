## MODIFIED Requirements

### Requirement: Code map
Discovery SHALL build a structural map of the code base using the configured discovery skill (graphify by default) and SHALL write it into the findings report's "Code map draft": modules, entry points and external systems, each with a path, and dependency edges, each tagged `EXTRACTED` or `INFERRED` (graphify's tag, or `INFERRED` for edges read from imports) with a path. groma-lay-out SHALL use the draft to describe modules and dependencies in `docs/architecture.md` when that file is created.

#### Scenario: Discovery skill unavailable
- **WHEN** no discovery skill is installed or it fails
- **THEN** discovery falls back to reading the file tree and manifests, the findings report records "code map: degraded", and every edge in the draft is tagged `INFERRED`

#### Scenario: Survey as a subagent
- **WHEN** the survey runs as a subagent and replies with the report
- **THEN** the report's "Code map draft" carries the modules, entry points, external systems and tagged edges, so groma-lay-out needs no other code map
