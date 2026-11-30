# Open-questions file format

`<project>/docs/_groma/open-questions.md` collects every statement groma could only guess and a person must confirm. groma writes it instead of putting a guess into a doc or an ADR. This file is the single source of truth for its format; `scripts/open-questions.sh` lists and checks it.

## Writers

| Writer | Writes |
|---|---|
| groma-lay-out | creates the file from the survey's decision candidates, appends new keys on later runs |
| groma-adrs | changes an entry's status after an answer, adds the "Resolved" row |

Both recompute the counts table and `updated` on every write, then run `sh scripts/open-questions.sh --check <file>`.

## Layout

```markdown
---
generated_by: groma
updated: 2026-11-30
---

# Open questions

groma could not tell these from the files alone, so it asks the people on the project instead of guessing. Answer the decisions with `/groma-adrs`; answered and dismissed entries stay below and are not asked again.

| Group | Open | Answered | Dismissed |
|---|---|---|---|
| Decisions | 1 | 0 | 1 |

## Decisions

### adr-1 · PostgreSQL for persistence

`open`

- Key: adr:persistence
- Evidence: prisma/schema.prisma:3, docker-compose.yml
- Ask: Was PostgreSQL chosen deliberately, and why?
- Becomes: an ADR in docs/adr/

### adr-2 · Express as the web framework

`dismissed`

- Key: adr:framework
- Evidence: package.json, src/server.js:4
- Ask: Was Express chosen deliberately, and why?
- Becomes: an ADR in docs/adr/

## Resolved

| Id | Result | Date |
|---|---|---|
| adr-2 | grown, not decided | 2026-11-30 |
```

In order: frontmatter (`generated_by: groma`, `updated: <YYYY-MM-DD>`), the title `# Open questions`, the two-sentence explanation above, the counts table, one `## <group>` section per group, `## Resolved`. With no resolved entry yet, "Resolved" reads `None yet.` instead of the table.

## Groups

| Group | Id prefix | Becomes | Answered by |
|---|---|---|---|
| Decisions | `adr` | an ADR in docs/adr/ | `/groma-adrs` |

The counts table has one row per group section, in the same order; Open, Answered and Dismissed count that section's entries by status.

## Entries

An entry is a `### <id> · <title>` heading, then a line with only its status in backticks, then the four fields, each a `- <Field>: <value>` line, in this order:

| Field | Value |
|---|---|
| Key | the subject, see "Keys" |
| Evidence | project paths, comma-separated; `path:line` where one construct shows it |
| Ask | the question for the user, one sentence |
| Becomes | the target of the answer, from the Groups table |

- **Id**: `<prefix>-<n>`, unique in the file. A new entry takes the highest number of its group plus one. Ids are never reused or renumbered, also after an entry is resolved.
- **Title**: what was chosen and for what, e.g. "PostgreSQL for persistence".
- **Status**: `open`, `answered` or `dismissed`.

## Keys

For decisions: `adr:<area>`, with the area from this list. A decision outside the list gets a kebab-case name (`adr:message-queue`); reuse an existing key when the subject is the same.

| Area | Decision |
|---|---|
| runtime | language and runtime |
| framework | application framework |
| persistence | database and data access |
| api-style | API style (REST, GraphQL, RPC, ...) |
| build-deploy | build and deployment |
| test | test approach and framework |

## Re-runs

- Add an entry only when no entry with the same `Key` exists, whatever its status.
- Never change, renumber or remove an existing entry, except the status change below.
- Answer or dismiss: change the status line in place and add `| <id> | <result> | <date> |` to "Resolved" (replacing `None yet.` with the table). The result is the ADR path for `answered`, the reason for `dismissed` ("grown, not decided").
- Recompute the counts table and `updated` on every write.
- No entry to write and no file yet: create no file.
