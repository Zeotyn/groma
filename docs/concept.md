---
title: Concept
status: draft
last_reviewed: 2026-11-30
review_after_days: 120
owner: Eugen Waldschmidt
sources: [skills/]
---

# Concept

## Solution strategy

groma ships knowledge and procedure, not parsers. Each step is a Markdown skill that an agent executes; the agent already reads any language, so stack knowledge sits in reference tables the agent applies. Small POSIX shell scripts handle what must be deterministic: detection, freshness, config validation, change ids. An orchestrator skill runs its sub-skills in eight steps and stores progress in `.groma/config.yaml`, so every run can resume or update. The CLI (`npx groma-cli`) is optional: it does the deterministic part faster in a terminal, but `/groma` alone gives a complete, team-ready setup, including the copy of the groma skills in the project that teammates get with the repository.

## Key capabilities

| Capability | What it gives the user |
|---|---|
| Detect (`groma-detect`) | Greenfield or brownfield verdict with evidence; integration strategy and commit style recommended from the git history |
| Survey (`groma-survey`) | Read-only code map, ADR and docs harvest, stale-doc check, style tools, conventions and editorconfig drift, decision candidates, findings report; map first with read caps, in a subagent where the agent has one |
| Lay out (`groma-lay-out`) | A complete `docs/` tree (including `code-style.md`) with freshness frontmatter and MADR 4.0 ADRs; style tool configs and ADRs after the interview; decision candidates and doc questions as open questions in `docs/_groma/open-questions.md`; vision, concept, glossary, architecture and risks hold only stated or code-read content, each with its source |
| Decisions (`groma-adrs`) | `/groma-adrs` asks why the decisions seen in the code were made, at most five per run, and writes accepted ADRs from the answers only; "grown, not decided" is dismissed without an ADR |
| Docs (`groma-docs`) | `/groma-docs` asks what the code cannot show (goals, strategy, term meanings, boundaries), at most five per run, and writes each answer into its doc section in your words with `Source: interview, <date>`; "not applicable" is dismissed |
| Methodology (`groma-methodology`) | OpenSpec, Spec Kit, BMAD or GSD set up non-interactively, plus the `<type><N>-<slug>` change convention and milestones as sections of `docs/roadmap.md` |
| Skills (`groma-skills`) | Curated third-party skills per category, installed project-scoped |
| Agents (`groma-agents`) | One canonical `AGENTS.md` and pointer files for each agent |
| Loop (`groma-loop`) | Each change proposed, applied, verified and archived with an independent reviewer model and a tests gate that includes the style checks; branched, committed per review unit, integrated and pushed by the git settings |
| Lifecycle reminders (`status.sh`) | One reminder per open change at session start: docs to update, verify and archive, untested ticks, milestone gates, stale work, pending ADRs; then uncommitted and unpushed work |
| Next action (`next.sh`) | The single next step, deterministic and without tokens, in the status line, in the agent's context at session start and after each answer (Claude Code hooks, shipped with the plugin) or with `npx groma-cli next` |

## Crosscutting concepts

- **Additive writes.** groma creates files only at free paths plus `.groma/` and `docs/_groma/`. Proposed edits to existing files become snippets in the findings report.
- **Ask, don't guess.** Onboarding writes only what a file or the user said. A statement groma could only guess, such as why the code uses PostgreSQL, becomes an open question in `docs/_groma/open-questions.md`, not content in a doc or ADR; `/groma-adrs` asks the decisions later; the same holds for the prose docs, where every statement is stated (with a `Source:` line), read from code (tagged `EXTRACTED` or `INFERRED` with a path) or reads `Not yet documented.`, and `/groma-docs` asks the gaps. Answered and dismissed entries are never asked again.
- **Pending instead of failing.** Installs that cannot run go into `.groma/install.sh` and the step is marked `pending`.
- **Freshness.** Every generated doc has `last_reviewed`, `review_after_days` and `sources`; `freshness.sh` compares them with git history. A source commit makes a doc stale only when it is newer than the doc and falls on a day after `last_reviewed`, so a review covers the commits of its own day.
- **Living docs.** Every change updates the docs whose `sources` it touches and records design decisions with alternatives as ADRs (`origin: <change>#D<n>`). `docs-impact.sh` reports what is missing; `docs.gate` (`off`, `remind`, `review`, `strict`) sets how hard groma-loop enforces it. A doc may be exempted with a task line `Docs: <path> unchanged, because <reason>`.
- **Code style.** Three layers: tool configs enforce what they can, `docs/code-style.md` links them and documents the conventions no tool enforces (each tagged `EXTRACTED` or `INFERRED` with a path), and ADRs hold the tool decisions. Agents reach the style through AGENTS.md, the methodology context and groma-loop's tests gate. The survey reports drift statically; no project tool runs during setup.
- **Git workflow.** The `git` section of the config decides once how changes are integrated (`rebase`, `merge`, `squash`), whether each change gets a branch, how commits are written and when groma pushes. AGENTS.md carries the rule for every agent, including those outside the loop: a request to "merge" means the configured sequence. groma-loop carries it out and stops on conflicts, a dirty tree or a rejected push instead of resolving, stashing or forcing. A folder outside git is offered a repository in the interview (recommended for greenfield, not for brownfield, whose code usually came from a repository elsewhere); groma runs `git init` on `main` and writes a `.gitignore` from a stack table only when none exists. A repository without commits is offered a first commit before the summary, with the user's identity and the message `chore: set up project with groma <version>`. A declined repository is recorded as `git.enabled: false`: no Git workflow section, no git steps in the loop, and the docs gate still reports ADR candidates.
- **Next action.** A fixed ladder picks one action from the reminders, so the user sees what to do next without asking. Hooks only display it; they never block, retry or prompt the agent. Each agent's hook support is data in `agents.yaml`; agents without a display-only channel rely on the AGENTS.md line.
- **Always-loaded budget.** Skill descriptions and the generated AGENTS.md are in the agent's context on every turn, so they stay short: at most 400 characters per description and 2000 for all descriptions together, and at most 80 lines and 3200 characters for the AGENTS.md template, enforced by the structure check (ADR 0071). Details go into skill bodies, references and `docs/`, which load on demand.
- **Change naming.** A name says what a change is and where it belongs: `c4-export`, `f2-null-on-empty`, `s1-graphql`, `r3-split-module`, and inside milestone 3 `m3-checkout`, `m3-fix-rounding`. Tools group changes by the name alone. A milestone is planning text, a section of `docs/roadmap.md` with a goal and a release gate, so every change on a board is real work. Names from before the rule stay valid through `.groma/conventions-baseline.txt`; groma suggests new names and never renames.
- **User language.** groma talks to the user in the language of the user's latest message: questions, summaries, hints, escalations and the reasons for printed commands. Commands, paths, config keys and ids stay literal, and files groma writes keep their language. Each skill carries the same rule line (ADR 0070); the language of generated project docs is still open.
- **No credentials.** Scripts never connect to databases and never print secrets.

## Constraints

POSIX `sh` scripts that pass `shellcheck -s sh`; Markdown skills in the Agent Skills format; English artifacts; skill folders installable on their own via `npx skills`. The repository's own style is in [code-style.md](code-style.md).
