## Context

See proposal.md for the motivation. c19 introduced `docs/_groma/open-questions.md` (format and `open-questions.sh` in groma-adrs, vendored to groma-lay-out) with one group, Decisions, and the rule that an ADR holds only what a file or the user said (ADR 0079). The prose docs are still filled by groma-lay-out step 2 from "the interview or existing README" (vision, concept, glossary) and from "the survey's code map" (architecture). Two facts shape this change:

- `data-model.md` and the code-style conventions already tag statements `EXTRACTED`/`INFERRED` with paths. graphify tags its edges the same way, but the survey report has no code map section, so in subagent mode lay-out never sees the tags.
- The templates carry instruction text that is not a placeholder ("Describe only what applies: ...", "Findings from groma surveys ... can be copied here once confirmed.") and ends up in generated docs.

The audit found invented content in concept (brownfield strategy), glossary (meanings, distinctions), architecture (module cuts, responsibilities, unmarked edges) and vision (goals, non-goals), plus untraceable risks. The real-case evidence is greenfield (homelist); a brownfield sample needs a paid eval the user starts.

## Goals / Non-Goals

**Goals:**
- Every statement in the five prose docs is stated (with a source), read from code (tagged with a path) or open; a script checks it.
- Gaps that matter become questions in the existing collected file, few enough to answer.
- A re-runnable `/groma-docs` writes the answers into the docs in the user's words.
- Architecture carries graphify's tags from the survey to the doc.

**Non-Goals:**
- Changing data-model.md or code-style.md (already tagged).
- Rewriting docs earlier groma versions created; they stay as they are (no migration source like c19's derived ADRs, because those docs have no marker that tells guessed from stated text).
- A `next.sh` rung for open questions.
- Asking doc questions during `/groma` itself.

## Decisions

### D1: Three provenances; open content is not written

A statement is **stated** (interview answer or a project file sentence, rephrased without additions, closed by a `Source:` line), **read from code** (`EXTRACTED` literally from a file, `INFERRED` derived by reading code, each with a path), or **open** (`Not yet documented.`, plus a question pointer for the sections of D2). The dividing line is *what* versus *why and what for*: the code shows what exists and how parts connect; intent, goals, meanings, distinctions and boundaries come only from people or their files. A `Source:` line closes each prose section instead of a citation per sentence, so the docs stay readable; tables get an Evidence column.

Alternatives: tag every sentence (unreadable prose, and stated sentences have no `EXTRACTED`/`INFERRED` meaning); allow `INFERRED` for intent and goals (that is the invention this change removes, with a label people skim past); leave sections empty without a pointer (the gap is invisible to the reader and nothing asks the user later).

### D2: A fixed, capped set of doc questions

Only these sections create questions: vision Problem, Target users, Goals, Non-goals; concept Solution strategy; glossary terms (at most three per run, entity names first, `<a>-vs-<b>` for two terms the code uses side by side); architecture boundaries (at most three per run). Keys are fixed (`vision:goals`, `concept:strategy`) or derived from the term or topic, so c19's key-based re-run rule applies unchanged. The worst case is eleven doc questions on a first brownfield run. Questions are created only for docs groma created in that run.

Alternatives: a question for every `Not yet documented.` section (deployment, runtime view, success measures, constraints: dozens of questions the user skips, and the file stops being a list one works through); no caps on glossary and architecture (a large code base yields one question per entity).

### D3: Groups in the existing file, one per target doc

Four groups join Decisions: Vision (`vision-`), Concept (`concept-`), Glossary (`glossary-`), Architecture (`architecture-`), in that order, each only when it has an entry. `Becomes` names `<doc> › <section>`; `Evidence` may read `none` for a question no file points at (vision goals in an empty README). The format reference in groma-adrs stays the single source and is vendored to groma-lay-out and groma-docs; `open-questions.sh` already treats groups generically, so only its tests and the reference change. Docs point at an entry with a plain line `Open question: <id> in docs/_groma/open-questions.md`, not a Markdown anchor: the heading `adr-1 · Title` has no stable slug across renderers.

Alternatives: a second file for doc questions (the user chose one collected document in the c19 exploration); one group "Docs" (loses per-doc counts and the order of working through a doc); Markdown anchors (break when a title changes).

### D4: A separate skill `groma-docs`

The user chose a separate skill over extending `/groma-adrs` or renaming it. `skills/groma-docs/` holds SKILL.md and vendored copies of the format reference, `open-questions.sh` and `doc-provenance.sh`. Its interview mirrors groma-adrs: explanation once, one question per message, no suggested answers, at most five per run, answer / not applicable / don't know / skip. It joins the `groma-docs` bundle; `/groma` names it in the summary after `/groma-adrs`, because a decision answer can also answer a doc question and decisions are the larger risk.

Alternatives: extend `/groma-adrs` (one command, but its name and ADR-only explanation no longer fit); rename to `/groma-ask` (breaks a command introduced one change ago).

### D5: `/groma-docs` edits only the pointer it answers

An answer replaces exactly the `Open question: <id> ...` line in the target section (for glossary, the term row's meaning or "Not to be confused with" cell) with the user's words and a `Source: interview, <date>` line, and sets `last_reviewed`. Nothing else in the doc changes. When the pointer line is gone (the user edited the doc), the skill writes nothing to the doc, shows the answer to paste, and resolves the entry as "not written: pointer line missing". This is an edit to an existing project file, so it needs an exception in AGENTS.md next to ADR 0083's, with its own ADR.

Alternatives: write answers to a snippet in the findings report (the user would copy each answer by hand; the docs stay empty); regenerate the section from all answers (overwrites edits the user made since).

### D6: Survey report carries a "Code map draft"

The findings template gains a "Code map draft" section: modules, entry points and external systems with paths; dependency edges with `EXTRACTED`/`INFERRED` and paths (graphify's tag; `INFERRED` for edges read from imports in degraded mode). External systems appear only when configuration or a dependency names them. lay-out builds the architecture doc from this section; the diagram draws `INFERRED` edges dashed (`-.->`) and an edge table lists every edge. `report-check.sh` requires the section.

Alternatives: lay-out reads `.groma/graphify-out/` itself (breaks with repomix and degraded maps, and duplicates the survey's reading); only a module list without edges (architecture would lose its building-block view).

### D7: A provenance check script

`skills/groma-lay-out/scripts/doc-provenance.sh <open-questions file> <doc>...` checks the sections listed in `references/provenance.md` (the per-doc section table, also used by the skill): a prose section needs a `Source:` line, a tag with a path, `Not yet documented.` or `Not applicable: <reason>`; a table row needs an Evidence cell; every `Open question: <id>` must exist in the file. It prints `error<TAB><file>:<line><TAB><message>` and `summary<TAB>ok|errors=<n>`, like `open-questions.sh`. lay-out and groma-docs run it; bats tests and the evals call it. It cannot judge whether a stated sentence adds content; that stays in the skill rules and the eval review.

Alternatives: rely on the skill text alone (c19 showed that a script check is what makes the rule testable without paid runs); an LLM judge in the evals only (costs tokens on every run and does not help the skill fix its own output).

## Risks / Trade-offs

- [Brownfield docs end up mostly `Not yet documented.`] → That is the honest state; the summary explains it and names `/groma-docs`, and a stated README sentence or code-read capability still fills a lot. A paid brownfield eval before or after implementation shows the balance; the user decides when to run it.
- [Rephrasing still adds content (homelist "operator earns money")] → The rule "rephrase without additions; what you would add becomes a question" is in the skill; the check cannot see it, so the greenfield eval keeps a manual review item.
- [Skill and bundle share the name `groma-docs`] → Different namespaces (plugin vs. skill); README lists both with their commands. If it confuses users, renaming the bundle is a later, separate decision.
- [Cap choice hides terms] → Terms beyond the cap are still listed with their path; only their meaning is `Not yet documented.`; a later run adds no duplicate because keys are per term.
- [Eval assertions change without a paid run] → bats cover both scripts; assertions are updated and run in the next eval the user starts.
