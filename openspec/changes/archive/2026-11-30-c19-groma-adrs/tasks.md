## 1. Tests first

- [x] 1.1 Bats fixtures and tests for `open-questions.sh`: list output (`<id><TAB><status><TAB><key><TAB><title>`), `--counts` per group, `--check` passing on a valid file and failing with the named line on a repeated id, a repeated key, an unknown status, a missing field and a counts table that disagrees; a missing file lists nothing and exits 0
- [x] 1.2 Structure check: `skills/groma-adrs/` exists with SKILL.md (`name: groma-adrs`), the format reference and the script; the `groma-docs` bundle in `.claude-plugin/marketplace.json` and `BUNDLES` in `tests/structure/check.py` list it; vendored copies of the format reference and the script are byte-identical (`scripts/shared-files.txt`)
- [x] 1.3 Structure check: no skill file still tells the survey to write ADR files from code ("Derived by groma" appears only in groma-adrs as the marker of earlier ADRs), and the findings template has a "Decision candidates" section instead of "Proposed ADRs"

## 2. Open-questions format and script (D2, D3, D4)

- [x] 2.1 `skills/groma-adrs/references/open-questions.md`: the file format (frontmatter, explanation, counts table, groups, entry fields, ids, keys with the fixed area list, statuses, "Resolved", re-run rules) as the single source of truth
- [x] 2.2 `skills/groma-adrs/scripts/open-questions.sh` (POSIX, shellcheck clean): list, `--counts`, `--check`; vendor the reference and the script to groma-lay-out through `scripts/shared-files.txt` and `scripts/sync-shared.sh`

## 3. Survey and lay-out (D1, D2)

- [x] 3.1 `skills/groma-survey/SKILL.md` step 8: record decision candidates (key, decision, evidence) for areas no ADR covers, write no ADR file; severity guide: "no ADRs at all" is `medium` and names the candidate count and `/groma-adrs`; hand-off names the candidates
- [x] 3.2 `skills/groma-survey/templates/findings.md`: "Decision candidates" table replaces "Proposed ADRs"; ADR summary row counts candidates; `report-check.sh` accepts the new section
- [x] 3.3 `skills/groma-lay-out/SKILL.md`: write or update `docs/_groma/open-questions.md` from the candidates by the format reference (append only new keys, recompute counts, never change answered entries, create no file when nothing is open), run `open-questions.sh --check`; the ADR index no longer lists survey-proposed ADRs
- [x] 3.4 `skills/groma-lay-out/SKILL.md` "Style setup": considered options are the tools the interview showed, under "Options offered in the groma interview", else "No alternatives recorded."; sections no answer fills read "Not yet documented."

## 4. Skill groma-adrs (D4, D5)

- [x] 4.1 `skills/groma-adrs/SKILL.md`: description with triggers (`/groma-adrs`, "record decisions", "confirm ADRs"), user-language rule, sources in order (open entries, earlier derived ADRs without `origin`), explanation in at most three sentences, one question per message, at most five items per run with a state line, answers → ADR from the template with only the user's words (new number, or rewrite in place for an earlier derived ADR), grown → dismissed (derived ADR → `rejected`), don't know/skip → open; update the open-questions file and `docs/adr/README.md`; run `--check` at the end
- [x] 4.2 ADR template: reuse `skills/groma-survey/templates/adr-template.md` through a vendored copy in groma-adrs; change its "More Information" hint so it no longer suggests "Derived by groma" for retroactive ADRs
- [x] 4.3 `skills/groma/SKILL.md` summary: "<n> ADRs found, <n> decisions to confirm", the two-to-three-sentence explanation when decisions are open, next action `/groma-adrs` unless a pending install or a missing git identity comes first; replace the example "Review docs/adr/0003-use-postgresql.md (proposed)"

## 5. Evals and checks

- [x] 5.1 `tests/evals/assert.sh`: replace "at least 2 proposed ADRs" with at least two open entries in "Decisions", `open-questions.sh --check` passing and no ADR file containing "Derived by groma"; do not run the evals (paid, the user starts them)
- [x] 5.2 `scripts/test.sh` green; `openspec validate --all --strict`; `sh scripts/sync-shared.sh --check`; style drift 0

## 6. Docs

- [x] 6.1 `docs/concept.md` (onboarding writes only what a file or the user said; decisions are asked later with `/groma-adrs`), `docs/architecture.md` (the new skill, the open-questions file and its writers), `docs/data-model.md` (structure of `docs/_groma/open-questions.md`), `docs/glossary.md` ("decision candidate", "open question")
- [x] 6.2 ADRs for D1 to D5 (proposed, `origin: c19-groma-adrs#D<n>`), `docs/adr/README.md`
- [x] 6.3 `README.md`: `/groma-adrs` in the list of skills; `skills/groma/references/upgrades.md` row for the next version (derived ADRs are no longer written; run `/groma-adrs` to settle earlier ones); CHANGELOG `[Unreleased]`
- [x] 6.4 `sh skills/groma-lay-out/scripts/docs-impact.sh --root . --gate openspec/changes/c19-groma-adrs` prints `impact=0 adr=0`, or a `Docs: <path> unchanged, because <reason>` line per doc it names
- [x] Docs: `docs/code-style.md` unchanged, because the change adds no style tool and no convention; the new script follows the existing POSIX sh rules
- [x] Docs: `docs/risks.md` unchanged, because the new bundle member adds no risk; the risk of unanswered decisions is in design.md and ADR 0079
- [x] Docs: `docs/vision.md` unchanged, because the README edits list a new skill and do not change who groma is for or what it promises

## 7. Review round 1

- [x] 7.1 `skills/groma-adrs/SKILL.md`: an earlier derived ADR answered yes is rebuilt from the template and this run's answers only; the "Derived by groma" line and every old section are left out, only number, file name and `evidence` carry over; same rule in the decision-interview spec
- [x] 7.2 `skills/groma-adrs/SKILL.md`: a "Writes" paragraph allows only new ADR files, earlier derived ADRs after an answer, `docs/adr/README.md` and `docs/_groma/open-questions.md`, and leaves ADRs with an `origin` line or a status other than `proposed` unchanged
- [x] 7.3 `skills/groma-adrs/SKILL.md` interview: exactly one question per message, what the user already said counts as answered and only the missing part is asked, no example reasons, answers or alternatives; same rule in the decision-interview spec
- [x] 7.4 `skills/groma-adrs/SKILL.md`: every item asked counts toward the five per run, don't know and skip included; same in the decision-interview spec
- [x] 7.5 `tests/scripts/open-questions.bats`: a CRLF fixture lists and checks like LF; `adr-1` and `adr-10` are matched exactly in listing and in the Resolved check
- [x] 7.6 `open-questions.sh --check` flags a Resolved row whose id matches no entry and one whose entry is still `open` (tests first, red, then the fix); header and separator rows of the Resolved table are skipped; groma-lay-out copy re-vendored with `scripts/sync-shared.sh`; "Format check" requirement in the open-questions spec names both cases, with a scenario
