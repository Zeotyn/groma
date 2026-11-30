## Why

On a brownfield project without ADRs, groma-survey derives decisions from the code (language, framework, database, ...) and writes them as full MADR files with status `proposed`. The code shows *what* was chosen, never *why*: context, decision drivers, considered options and justification are made up, yet they read like a recorded decision, and agents later follow them ("do not contradict an ADR"). Something that simply grew becomes architecture law. groma's own rule says a missing input means `Not yet documented.`, never invented content; step 8 of the survey breaks it. Only the people on the project know the why, so groma should ask them, after onboarding, instead of guessing during it.

## What Changes

- **BREAKING (behavior):** groma-survey no longer writes ADR files for decisions it sees in the code. It records them as **decision candidates** (what was chosen, with evidence paths) in the findings report.
- New collected file `docs/_groma/open-questions.md`: everything groma could only guess, grouped by target (this change fills the group "Decisions"; later changes add groups for other docs). A counts table on top; one entry per question with a stable id (`adr-1`), a status (`open`, `answered`, `dismissed`), evidence, the question and the target; a "Resolved" table keeps answered and dismissed entries, so a re-run never asks them again.
- New skill **`groma-adrs`** (`/groma-adrs`): interviews the user about open decision candidates, one question at a time, at most five per run. "Deliberate" with a reason becomes an ADR with `status: accepted` in the user's words; "grown, not decided" is dismissed without an ADR; "don't know" or "skip" stays open. It also offers to settle ADRs that an earlier groma run derived (`status: proposed`, no `origin`, "Derived by groma" line).
- `/groma` summary: when decision candidates are open, the summary explains in two or three sentences what an ADR records and why groma asks instead of guessing, and the next action is `/groma-adrs`.
- Findings severity: "no ADRs at all" drops from `high` to `medium` and points at the candidates.
- Style-tool ADRs (groma-lay-out "Style setup") list only the options the interview showed as considered options, under that name; without them "No alternatives recorded.".

## Capabilities

### New Capabilities

- `open-questions`: the collected file `docs/_groma/open-questions.md`, its structure, ids, statuses and update rules on re-runs.
- `decision-interview`: the `groma-adrs` skill that turns decision candidates (and earlier derived ADRs) into accepted ADRs or dismissed entries through an interview.

### Modified Capabilities

- `brownfield-discovery`: "Retroactive ADR proposals" is replaced by decision candidates; the findings severity of a project without ADRs changes.
- `orchestration`: the final summary explains open decision candidates and names `/groma-adrs` as the next action.
- `code-style`: style-tool ADRs list only the options the interview showed, or "No alternatives recorded.".
- `suite-testing`: the brownfield evals assert decision candidates instead of proposed ADRs.

## Docs impact

- `docs/concept.md`: onboarding writes only what a file or the user said; guessed decisions become open questions answered later with `/groma-adrs`.
- `docs/architecture.md`: the new `groma-adrs` skill, the open-questions file and who writes it.
- `docs/data-model.md`: the structure of `docs/_groma/open-questions.md`.
- `docs/glossary.md`: "decision candidate" and "open question".
- ADRs: one per design decision D1 to D5 (proposed, `origin: c19-groma-adrs#D<n>`).

## Impact

- Skills: `skills/groma-survey/SKILL.md` (step 8, severity guide), `skills/groma-survey/templates/findings.md` (candidates section instead of "Proposed ADRs"), `skills/groma-lay-out/SKILL.md` (open-questions file, style-tool ADR options), `skills/groma/SKILL.md` (summary and next action), new `skills/groma-adrs/` (SKILL.md, reference for the file format, a POSIX script that lists and checks entries).
- Distribution: the `groma-docs` marketplace bundle and its structure check gain `groma-adrs`; vendored copies through `scripts/shared-files.txt` where a skill reads the format reference.
- Tests: bats for the open-questions script (counts, ids, status, re-run without duplicates); structure check for the new skill; eval assertions in `tests/evals/assert.sh` (no "Derived by groma" ADR files, at least two open decision candidates on the brownfield fixtures). Evals are not run by this change; the user starts a paid run when wanted.
- Existing projects keep their derived ADRs untouched until the user runs `/groma-adrs`; nothing is deleted or rewritten without an answer.
