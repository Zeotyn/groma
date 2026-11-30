---
title: Data model
status: draft
last_reviewed: 2026-11-30
review_after_days: 90
owner: Eugen Waldschmidt
sources: [skills/groma/templates/config.yaml, skills/groma-lay-out/templates/adr-template.md, skills/groma-skills/catalog.yaml, skills/groma-lay-out/references/doc-slots.md, skills/groma-methodology/references/conventions.md, skills/groma-methodology/references/naming-rule.md, skills/groma-adrs/references/open-questions.md, skills/groma-survey/templates/findings.md]
---

# Data model

Statements are tagged **EXTRACTED** (read from migrations, schema files or a schema dump) or **INFERRED** (derived from code, needs review). The physical schema is not copied here; see [Physical schema](#physical-schema).

groma has no database. Its persistent data are files it writes into target projects and the catalog it ships.

## Conceptual model

A **project config** records the choices of one groma run: the methodology, the agents and one skill pick per **catalog category**. Each pick refers to a **catalog skill**. Generated **docs** carry freshness frontmatter. **Changes** are named with a change id and may belong to a **milestone**, a section of the roadmap. An **ADR** may record a decision of one change through its `origin`. An **open question** in `docs/_groma/open-questions.md` holds what groma could only guess; a decision question becomes an ADR when the user answers it, a doc question becomes text in a doc.

## Logical model

```mermaid
erDiagram
  PROJECT_CONFIG ||--o{ SKILL_PICK : records
  CATEGORY ||--o{ SKILL_PICK : "answered by"
  CATALOG_SKILL ||--o{ SKILL_PICK : "chosen as"
  CATEGORY }o--o{ CATALOG_SKILL : offers
  MILESTONE ||--o{ CHANGE : groups
  CHANGE ||--o{ ADR : "origin of"
  OPEN_QUESTION |o--o| ADR : "answered as"
```

| Entity | Key attributes | Relationships | Source | Tag |
|---|---|---|---|---|
| Project config | `schema`, `initialized_with`, `project.name`, `project.has_ui`, `project_type`, `methodology`, `workflow`, `agents`, `docs.gate` (off/remind/review/strict), `docs.adr_from` (design-alternatives/marked/off), `reminders.*` (`archive_when_done`, `stale_change_days`, `untested_tasks`, `uncommitted`, `unpushed`), `git.*` (`enabled` true/false, false: the project does not use git; `integrate` rebase/merge/squash, `branch_per_change`, `commits` conventional/free, `push` ask/auto/never), `next.*` (`hook` on/off/auto, unset or empty means auto: follow the flag file `~/.claude/.groma-next-always`; `reshow_minutes`), `steps.*` (the eight steps plus `skills_copy`: whether the groma skills were copied into the project; done/pending/skipped) | has one skill pick per category | `skills/groma/templates/config.yaml` | EXTRACTED |
| Category | id, `select` (single/multi), `condition`, `recommended`, `options` | offers catalog skills | `skills/groma-skills/catalog.yaml` | EXTRACTED |
| Catalog skill | id, `source`, `ref`, `skills`, `claude_plugin`, `marketplace`, `install`, `post_install` | listed in categories | `skills/groma-skills/catalog.yaml` | EXTRACTED |
| Doc | `title`, `status`, `last_reviewed`, `review_after_days`, `owner`, `sources` | fills one doc slot | `skills/groma-lay-out/templates/docs/` | EXTRACTED |
| ADR | number `NNNN`, `status`, `date`, `evidence`, optional `origin` `<change>#D<n>` | records at most one change decision | `skills/groma-lay-out/templates/adr-template.md` | EXTRACTED |
| Change | name `<type><N>-<slug>`, or `m<N>-[spike-\|fix-\|refactor-]<slug>` inside a milestone; old names `<type><NNN>-<slug>` with an optional `Milestone: mNNN` line stay valid through `.groma/conventions-baseline.txt` | belongs to at most one milestone, by its `m<N>-` prefix | `skills/groma-methodology/references/naming-rule.md`, `skills/groma-methodology/references/conventions.md` | EXTRACTED |
| Open question | heading `<id> · <title>` with id `<prefix>-<n>` (`adr-` for the group Decisions, `vision-`, `concept-`, `glossary-`, `architecture-` for the doc groups; never reused), status `open`/`answered`/`dismissed`, `Key` (`vision:problem`, `vision:users`, `vision:goals`, `vision:non-goals`, `concept:strategy`, `glossary:<term>` or `glossary:<a>-vs-<b>`, `architecture:<topic>` for doc questions; `adr:<area>`: runtime, framework, persistence, api-style, build-deploy, test, or a kebab-case name), `Evidence` (`none` for a doc question no file points at), `Ask`, `Becomes`; the file has frontmatter `generated_by: groma`, `updated`, a counts table (group × Open/Answered/Dismissed), one section per group (Decisions, Vision, Concept, Glossary, Architecture, each only with an entry) and a "Resolved" table (`id`, result, date) | an answered decision becomes one ADR, an answered doc question the text of its target section | `skills/groma-adrs/references/open-questions.md`, `skills/groma-adrs/scripts/open-questions.sh` | EXTRACTED |
| Findings report | `docs/_groma/findings-<date>.md`; its "Code map draft" section is a table `Kind` (module, entry point, external system, edge `<from> -> <to>`), `Name`, `Tag` (`EXTRACTED` or `INFERRED`), `Evidence` (path); external systems only when configuration or a dependency names them | read by groma-lay-out to build `docs/architecture.md` | `skills/groma-survey/templates/findings.md` | EXTRACTED |
| Milestone | section `## M<N>: <title>` in `docs/roadmap.md`: `**Goal:**`, `**Release gate:**` checklist, marker block for its changes | has any number of changes | `skills/groma-methodology/templates/roadmap-section.md`, `skills/groma-methodology/scripts/roadmap.sh` | EXTRACTED |

## Invariants

- A change id is never reused; numbers count per type and include archived changes.
- `workflow` is stored top-level, every other category under `skills.<category>`.
- `design` is `none` when `project.has_ui` is false.
- Every pick names an option of its category (checked by `validate-config.sh`).
- At most one ADR carries a given `origin`; it is `proposed` until its change is archived.
- An open-questions `Key` appears once in the file, whatever the status; a re-run adds only new keys and never changes an answered or dismissed entry.

## Physical schema

The authoritative formats live in: `skills/groma/templates/config.yaml`, `skills/groma-skills/catalog.yaml`, validated by `skills/groma/scripts/validate-config.sh`.

## Drift

None found.
