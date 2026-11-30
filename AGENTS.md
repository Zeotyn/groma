# AGENTS.md

Instructions for coding agents working **on the groma repository itself**.

## What this repo is

A skill suite (Markdown skills + POSIX shell scripts) that initializes other projects. Skills live in `skills/<name>/SKILL.md`. Each skill carries its own `scripts/`, `templates/` and `references/`, because `npx skills` installs skill folders only. Repo-level `scripts/` is for development (tests) and is not shipped.

## Read first

1. `docs/README.md`: index of all project docs (vision, concept, architecture, data model, glossary, risks, ADRs).
2. `docs/adr/`: decisions already made. Do not contradict an accepted ADR without proposing a new one.

## Commands

- `scripts/test.sh` runs structure checks and script tests. Run it before every commit.
- `scripts/test.sh evals` runs headless agent evals on fixtures (costs tokens).
- `shellcheck -s sh` must pass for every `*.sh` (scripts/, skills/*/scripts/, tests/, install.sh, uninstall.sh).

## Code style

Read `docs/code-style.md` before writing code and run its check commands after each task: `scripts/test.sh structure` (structure checks and shellcheck) and `sh skills/groma-survey/scripts/style-drift.sh .` (editorconfig drift, must print `drift=0`).

## Git workflow

- Branches: one branch per change, named after the change (`c007-cache`), branched from `main`. Branches stay after integration; nobody deletes them.
- Commits: Conventional Commits, `<type>(<change-id>): <summary>`, one commit per reviewed task group; the archive is its own commit.
- Integrate a finished change into `main` with `git rebase main <branch>` then `git switch main` then `git merge --ff-only <branch>`. A request to "merge" a branch means exactly this sequence (rebase), not another kind of merge.
- On a conflict stop: run `git rebase --abort` so that `main` and the branch stay as they were, and ask a person with the conflicting paths. Never resolve a conflict silently.
- Never `--force`, never delete branches, never rewrite commits that are already on `main`.
- Push: push `main` only when the user agreed. A rejected push is reported, not forced.

## Conventions

- Work through OpenSpec changes in `openspec/changes/`. Until milestone M004 is archived, change names keep the old form `<type><NNN>-<slug>` with three digits (`c` change, `f` fix, `s` spike, `r` refactor): get the number with `skills/groma-methodology/scripts/next-change-id.sh <type>` (it prints `c18`, name the change `c018-<slug>`) and add the name to `.groma/conventions-baseline.txt`. From M5 on, names follow the rule groma ships (`skills/groma-methodology/references/naming-rule.md`): `<type><N>-<slug>` without padding, `m<N>-[spike-|fix-|refactor-]<slug>` for a change of milestone N, and a milestone is a section of `docs/roadmap.md`, not a change.
- Until M004 is archived, child changes reference their milestone with a `Milestone: mNNN` line at the top of `proposal.md`.
- Artifacts, skills and docs are written in English.
- Skill folder names start with `groma-` (except the orchestrator `groma`), and the SKILL.md `name` equals the folder name.
- Stack-specific knowledge goes into `references/*.md` tables, never into skill logic.
- Never write code that edits or deletes existing files in a target project. Writes go to new paths, `.groma/` or `docs/_groma/` only. Exceptions: doc and ADR edits that groma-loop and groma-lay-out make inside a user's change are authored work of that change (ADR 0025); and the groma skill copies in a project's agent skill folders, which `groma init`/`update` and `skills/groma/scripts/materialize.sh` replace or delete only while the file's hash matches its record in `.groma/generated.json` (ADR 0018, ADR 0057); and the ADR edits groma-adrs makes after the user's answer in its interview: an ADR an earlier groma derived from code, rewritten or set to `rejected`, and the ADR index (ADR 0083); and the lines groma-docs replaces after the user's answer in its interview: the open marker of the answered entry (its pointer line and the `Not yet documented.` line or glossary cells it marks), the glossary row's Evidence cell and `last_reviewed` in a doc groma created (ADR 0088); and the text between the marker lines `<!-- groma:changes m<N> -->` and `<!-- /groma:changes -->` in `docs/roadmap.md`, which `roadmap.sh` replaces (ADR 0066).
- Scripts never connect to databases and never print credentials.
- Keep every manifest version and `skills/groma/VERSION` equal. While a release is prepared, `CHANGELOG.md` collects it under `[Unreleased]`; the release renames that section to the version.
