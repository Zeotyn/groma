## Why

c19 stopped groma from inventing ADRs, but the same thing still happens in prose docs. On a brownfield project groma knows one confirmed purpose sentence, the README and the code, yet it fills `concept.md` (solution strategy), `vision.md` (goals, non-goals), `glossary.md` (meanings, "not to be confused with") and `architecture.md` (module cuts, responsibilities, edges) with plausible readings that look like knowledge. Greenfield prose adds small unmarked interpretations to the user's answers (homelist: "Item ≠ Product", "the operator earns money"). `risks.md` rows cannot be traced back to the finding they came from. Agents later treat all of it as fact. The rule groma follows since c19 applies here too: what the code shows, groma writes, with its source; what only people know, groma asks, after onboarding.

## What Changes

- **Provenance rule for the prose docs** (vision, concept, glossary, architecture, risks): every statement is either *stated* (the user's interview answer or a sentence in a project file, rephrased without additions, with a `Source:` line), *read from code* (tagged `EXTRACTED` or `INFERRED` with a path, as `data-model.md` and the code-style conventions already do), or it is not written: the section reads `Not yet documented.` and, for a fixed set of sections, points at an open question.
- **New groups in `docs/_groma/open-questions.md`**: Vision, Concept, Glossary and Architecture, with fixed keys (`vision:goals`, `concept:strategy`, ...) and per-run caps (at most three glossary and three architecture questions), in the same format c19 introduced.
- **Templates** for vision, concept, glossary, architecture and risks gain the provenance slots: a `Source:` line per prose section, an Evidence column in tables, an open-question pointer line; template instruction text moves into placeholder hints so no static guidance stays in a generated doc.
- **Architecture keeps graphify's tags**: the survey report gets a "Code map draft" section (modules, entry points, external systems, dependency edges with `EXTRACTED`/`INFERRED` and paths); lay-out draws `INFERRED` edges dashed and lists every edge with its tag.
- **Risks are traceable**: each row names its finding (`findings-<date>.md` row number) and evidence; impact comes from the finding's severity, likelihood reads `not rated`.
- **New check script** `doc-provenance.sh` in groma-lay-out: every checked section has a `Source:` line, a tag with a path, `Not yet documented.` or an open-question pointer, every table row has evidence, and every pointer names an existing open-questions id. groma-lay-out runs it on the docs it created.
- **New skill `groma-docs`** (`/groma-docs`): interviews the user about the open doc questions, one question per message, at most five per run, and writes each answer into the target section in the user's words with `Source: interview, <date>`. It edits only the pointer line of the answered question in a doc groma created (new exception in AGENTS.md, new ADR).
- **`/groma` summary**: counts open doc questions next to the decisions and names `/groma-adrs` or `/groma-docs` as the next action.

## Capabilities

### New Capabilities

- `doc-provenance`: the provenance rule for vision, concept, glossary, architecture and risks, the per-doc question sections and caps, and the `doc-provenance.sh` check.
- `docs-interview`: the `groma-docs` skill that turns open doc questions into doc text from the user's answers.

### Modified Capabilities

- `open-questions`: groups Vision, Concept, Glossary and Architecture with their prefixes, keys and targets; groma-docs as a writer.
- `docs-scaffold`: generated prose docs follow the provenance rule; the greenfield scenario no longer fills sections beyond the answers.
- `brownfield-discovery`: the findings report carries a "Code map draft" with tagged edges.
- `orchestration`: the final summary counts doc questions and picks `/groma-adrs` or `/groma-docs` as the next action.
- `distribution`: the `groma-docs` bundle and the format reference vendoring include the new skill.
- `suite-testing`: brownfield evals assert the provenance check and doc questions.

## Docs impact

- `docs/concept.md`: onboarding writes stated or code-read content only; doc gaps become questions answered with `/groma-docs`.
- `docs/architecture.md`: the `groma-docs` skill, the `doc-provenance.sh` check, the code map draft hand-off.
- `docs/data-model.md`: the new groups and keys of `docs/_groma/open-questions.md`; the "Code map draft" section of the findings report.
- `docs/glossary.md`: "provenance", "stated", "doc question".
- ADRs: one per design decision (proposed, `origin: c20-doc-provenance#D<n>`).

## Impact

- Skills: `skills/groma-lay-out/` (SKILL.md, doc templates, doc-slots reference, new `scripts/doc-provenance.sh`, new `references/provenance.md`), `skills/groma-survey/` (step 2 and findings template), `skills/groma/SKILL.md` (summary), new `skills/groma-docs/` (SKILL.md plus vendored format reference and script), `skills/groma-adrs/references/open-questions.md` (groups, writers).
- Distribution: `.claude-plugin/marketplace.json` `groma-docs` bundle, `scripts/shared-files.txt`, `tests/structure/check.py`. The bundle and the new skill share the name `groma-docs` (see design risks).
- Repo rules: `AGENTS.md` gains the groma-docs exception for edits to docs groma created.
- Tests: bats for `doc-provenance.sh` and for the new groups in `open-questions.sh`; structure checks; eval assertions in `tests/evals/assert.sh`. Evals are not run by this change; the user starts a paid run when wanted.
- Existing projects: docs written by earlier groma versions stay untouched; `/groma update` creates no question for a doc it did not create in that run.
