## 1. Tests first

- [x] 1.1 Bats fixtures and tests for `doc-provenance.sh`: a passing doc set; errors with file and line for a prose section without source, tag or `Not yet documented.`; a table row without evidence; a dangling `Open question: <id>`; `Not applicable: <reason>` accepted; CRLF input like LF; a missing doc is an error, a missing open-questions file only fails when a pointer exists
- [x] 1.2 Bats for `open-questions.sh` with the new groups: list and `--counts` for Decisions, Vision, Concept, Glossary, Architecture; `--check` accepts `vision-1` and `glossary:item-vs-product`, `Evidence: none`, and still flags a repeated key across groups
- [x] 1.3 Structure check: `skills/groma-docs/` exists with SKILL.md (`name: groma-docs`) and vendored copies of the format reference, `open-questions.sh` and `doc-provenance.sh` (byte-identical through `scripts/shared-files.txt`); the `groma-docs` bundle and `BUNDLES` in `tests/structure/check.py` list it; the five prose templates contain no static instruction text outside placeholders; the findings template has a "Code map draft" section and `report-check.sh` requires it (bats red first)

## 2. Provenance rule and check (D1, D2, D7)

- [x] 2.1 `skills/groma-lay-out/references/provenance.md`: the three provenances, the what-versus-why line, the per-doc section table (doc, section, kind prose/table, question key, cap), the pointer line format and the `Source:` line forms
- [x] 2.2 `skills/groma-lay-out/scripts/doc-provenance.sh` (POSIX, shellcheck clean) by D7; tests from 1.1 green; vendor to groma-docs
- [x] 2.3 Format reference `skills/groma-adrs/references/open-questions.md`: groups table with the four new groups, prefixes, `Becomes` targets and answering skill; writers table with groma-docs; `Evidence: none`; group order; explanation sentence names both skills; re-vendor with `scripts/sync-shared.sh`

## 3. Templates and lay-out (D1, D2, D6)

- [x] 3.1 Templates vision, concept, glossary, architecture, risks: `Source:` placeholder per prose section, Evidence column (glossary, capabilities, containers, edge table, risks), risks columns per the traceable-risks requirement, edge table and dashed-edge note in architecture, static guidance moved into placeholder hints
- [x] 3.2 `skills/groma-lay-out/SKILL.md` step 2: fill the five docs by `references/provenance.md` (stated with source, code-read with tag, else `Not yet documented.`; rephrase without additions); create the doc questions with keys, caps and next ids in `docs/_groma/open-questions.md` (same append rules as step 4, only for docs created in this run); architecture from the "Code map draft"; risks from findings with row numbers
- [x] 3.3 `skills/groma-lay-out/SKILL.md` step 8 Verify: run `doc-provenance.sh` on the created prose docs and `open-questions.sh --check`, fix until both print `summary<TAB>ok`; report the open doc questions count; update `references/doc-slots.md` placeholder rules (`Not yet documented.` plus pointer)

## 4. Survey code map (D6)

- [x] 4.1 `skills/groma-survey/SKILL.md` step 2: write the code map into the report's "Code map draft" (modules, entry points, external systems only when config or a dependency names them, edges with graphify's tag or `INFERRED`, each with a path); `skills/groma-survey/templates/findings.md` section; `report-check.sh` requires it; tests from 1.3 green

## 5. Skill groma-docs (D4, D5)

- [x] 5.1 `skills/groma-docs/SKILL.md`: description with triggers (`/groma-docs`, "answer doc questions", "fill the docs"), user-language rule, writes allowlist, source (open entries of the four doc groups), explanation in at most three sentences, one question per message without suggested answers, at most five per run with the state line, answer → replace only the pointer line (glossary: the row's cell) with the user's words and `Source: interview, <date>`, `last_reviewed`, entry `answered`; pointer missing → no doc edit, answer shown, resolved "not written: pointer line missing"; not applicable → `dismissed`, `Not applicable: <reason>`; don't know/skip → unchanged; both checks at the end
- [x] 5.2 Marketplace `groma-docs` bundle and `scripts/shared-files.txt` entries; `AGENTS.md` exception for groma-docs edits (pointer lines in docs groma created, ADR from D5)
- [x] 5.3 `skills/groma/SKILL.md` summary: doc questions count line, explanation when decisions or doc questions are open, next action `/groma-adrs` before `/groma-docs`, pending install and git identity first

## 6. Evals and checks

- [x] 6.1 `tests/evals/assert.sh`: created prose docs pass `doc-provenance.sh` (greenfield and brownfield); brownfield fixtures without vision goals have at least one open entry in Vision or Concept; do not run the evals (paid, the user starts them)
- [x] 6.2 `scripts/test.sh` green; `openspec validate --all --strict`; `sh scripts/sync-shared.sh --check`; style drift 0; `check-conventions.sh`

## 7. Docs

- [x] 7.1 `docs/concept.md` (onboarding writes stated or code-read content; gaps become doc questions answered with `/groma-docs`), `docs/architecture.md` (groma-docs skill, `doc-provenance.sh`, code map draft hand-off), `docs/data-model.md` (new groups and keys; "Code map draft" section), `docs/glossary.md` ("provenance", "stated", "doc question")
- [x] 7.2 ADRs for D1 to D7 (proposed, `origin: c20-doc-provenance#D<n>`), `docs/adr/README.md`
- [x] 7.3 `README.md`: `/groma-docs` in the skills list and the bundle row; `skills/groma/references/upgrades.md` row for the next version (existing docs untouched; new runs write provenance and doc questions); CHANGELOG `[Unreleased]`
- [x] 7.4 `sh skills/groma-lay-out/scripts/docs-impact.sh --root . --gate openspec/changes/c20-doc-provenance` prints `impact=0 adr=0`, or a `Docs: <path> unchanged, because <reason>` line per doc it names

- [x] Docs: docs/code-style.md unchanged, because the new scripts and tests follow the existing shell and bats conventions
- [x] Docs: docs/risks.md unchanged, because the bundle entry adds no new risk; the design risks stay in design.md
- [x] Docs: docs/vision.md unchanged, because the README change lists a skill and does not alter the vision
