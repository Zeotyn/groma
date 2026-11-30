## Context

See proposal.md for the motivation. Today the brownfield path writes ADRs in two places: groma-survey step 8 writes `docs/adr/NNNN-*.md` with `status: proposed` for each decision it sees in the code, and groma-lay-out lists them in `docs/adr/README.md`; the `/groma` summary then names "Review docs/adr/0003-*.md (proposed)" as the next action. groma-survey may run as a subagent, which returns its report instead of writing files (ADR 0069), so the survey itself should not be the writer of new project files. groma-lay-out already writes under `docs/` and `docs/_groma/`. Style-tool ADRs (groma-lay-out "Style setup") take their considered options from the code-style reference table, not from what the user saw.

The fixed list of areas the survey derives (runtime, framework, persistence, API style, build and deployment, test approach) stays; only what happens with the result changes.

## Goals / Non-Goals

**Goals:**
- No ADR content that neither a file nor the user stated.
- One collected, readable file for everything groma could only guess, with a format a script can check and later changes can extend.
- A separate, re-runnable `/groma-adrs` that turns candidates into ADRs from the user's own answers, a few at a time.
- Existing projects with ADRs derived by earlier versions can settle them through the same interview.

**Non-Goals:**
- Open questions for vision, concept, glossary and architecture (a follow-up change adds those groups to the same file).
- Recording brand-new decisions that are neither candidates nor derived ADRs; decisions inside a change keep coming from groma-loop and the change's design.
- A `next.sh` rung for open decisions.
- Touching ADRs that carry an `origin` line.

## Decisions

### D1: ADRs record only what a file or the user said

The survey records each decision it sees as a candidate (what, evidence paths) and writes no ADR file. An ADR comes into existence only from the user's answer in `/groma-adrs` (or, as before, from a change's design). The same rule covers style-tool ADRs: their considered options are the tools the interview showed, named "Options offered in the groma interview", or "No alternatives recorded.". Template sections that no answer fills read "Not yet documented.".

Alternatives: skeleton ADRs with only the decision and evidence, and the why left `unknown` (still a document that looks decided and gets cited; half-empty ADRs pile up); asking about every decision during `/groma` (makes onboarding long at the moment the user wants it over, and the user may not know the answers yet); keeping derived ADRs with a stronger warning (the warning does not stop rubber-stamping).

### D2: One collected file `docs/_groma/open-questions.md`, owned by groma

All guessed statements go into one file under `docs/_groma/`, groma's own area, which groma updates in place: it appends entries, changes an entry's status and recomputes the counts table, and never rewrites an answer. Structure: frontmatter, title, two-sentence explanation, a counts table (group × Open/Answered/Dismissed), one section per group, a "Resolved" table. groma-lay-out writes it from the survey's candidates; `/groma-adrs` updates it.

Alternatives: an "Open questions" section in each doc (the user chose a collected file: one list to work through instead of questions spread over seven docs); a dated file per run like the findings report (answers would not carry over between runs); `.groma/` (hidden from people reading the docs, and the file is meant to be read).

### D3: Stable keys, permanent ids, resolved entries stay

Each entry has a `Key` naming its subject (`adr:<area>` from the fixed area list, a kebab-case name for other areas). A re-run adds an entry only for a key not yet in the file, whatever the status; ids (`adr-<n>`) are never reused. Answered and dismissed entries stay, with a row in "Resolved", so a dismissal is final until the user edits the file. A POSIX script lists the entries and, with `--check`, validates ids, keys, statuses, fields and counts; the skills use it, and bats tests and the evals call it.

Alternatives: matching by title (titles are prose and change wording between runs, so duplicates appear); deleting resolved entries (the next run would ask again about a dismissed decision); YAML instead of Markdown (harder to read for the people the file is written for, and the docs tree is Markdown).

### D4: A separate skill `groma-adrs`, holding the format

`skills/groma-adrs/` contains SKILL.md (sources, interview, writing rules), `references/open-questions.md` (the file format, the single source of truth) and `scripts/open-questions.sh` (list, counts, check). groma-lay-out reads the format reference and runs the check through vendored copies (`scripts/shared-files.txt`). The survey's findings template replaces "Proposed ADRs" with a "Decision candidates" table (key, decision, evidence), so the survey stays a reader. The skill joins the `groma-docs` marketplace bundle; `/groma` names it in its summary as a command for the user, not as a hand-off it follows.

Alternatives: a section of groma-lay-out (no command of its own to run later, and lay-out runs inside `/groma`); a mode of `/groma` (re-running the whole orchestrator to answer five questions is heavy); the survey writing the open-questions file (breaks the subagent rule of ADR 0069).

### D5: Earlier derived ADRs are rewritten only after an answer

ADRs with `status: proposed`, no `origin` and the "Derived by groma" line are a second interview source. On yes the skill rewrites that file in place from the answers (same number and file name, `status: accepted`); on "grown" it sets `status: rejected` with the reason in "More Information"; on "don't know" or "skip" the file stays unchanged. This is authored work requested by the user in the interview, the same kind of exception as ADR edits inside a change (ADR 0025).

Alternatives: leaving them and writing new ADRs next to them (two ADRs for one decision); deleting them (groma never deletes project files); converting them into open-questions entries automatically on `/groma update` (rewrites files the user may have edited, without asking).

## Risks / Trade-offs

- [Users never run `/groma-adrs`, so brownfield projects end with no ADR beyond the seeds] → The summary explains why and names `/groma-adrs` as the next action; the findings keep a `medium` finding until candidates are answered. An honest gap is better than invented decisions.
- [The agent embellishes the user's answer when writing the ADR] → SKILL.md states that every sentence comes from an answer or the evidence and unfilled sections read "Not yet documented."; the decision-interview scenarios check considered options and "No alternatives recorded.".
- [Free-form keys for areas outside the fixed list can still duplicate] → The fixed list covers the areas the survey derives; other keys are rare and a duplicate is caught by `--check` only when the key is equal, so lay-out reuses an existing key when the subject matches.
- [Eval assertions change without a paid run in this change] → The bats tests cover the script and format; the assertions are updated and run in the next eval the user starts.
- [`docs/_groma/` was output-only before] → The file is groma-written like the findings report; D2 states the update rules, and nothing outside `docs/_groma/` and `docs/adr/` changes.

## Migration Plan

Nothing runs automatically on existing projects. `/groma update` on a project with derived ADRs adds no candidates for areas those ADRs cover; `/groma-adrs` finds the derived ADRs through source two. Rollback is reverting the change; files written in projects stay valid Markdown.
