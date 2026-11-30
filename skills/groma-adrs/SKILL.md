---
name: groma-adrs
description: Asks why decisions seen in the code were made and writes only the answers as ADRs. Use for /groma-adrs, "record decisions", "confirm ADRs", or open questions from groma.
---

# groma-adrs

Turn the decisions groma could only see in the code into ADRs in the user's own words, or dismiss them. Re-runnable: each run asks a few, the rest wait for the next one.

**User language.** Talk to the user in the language of their latest message: questions, summaries, hints, warnings, escalations and the reasons for commands you print. Commands, paths, config keys and ids stay literal. Files you write, the findings report too, keep the language of their templates.

**Only the user's words.** Every sentence of an ADR you write comes from an answer in this run or from the evidence paths. A section no answer fills reads `Not yet documented.`; never add drivers, consequences, pros or cons yourself.

Paths are relative to this skill folder unless they start with `<project>`. The open-questions file is `<project>/docs/_groma/open-questions.md`; its format is [references/open-questions.md](references/open-questions.md).

**Writes.** Write only these files: a new ADR file in `<project>/docs/adr/`, an earlier derived ADR (source 2) after the user's answer, `<project>/docs/adr/README.md` and `<project>/docs/_groma/open-questions.md`. Leave every other file unchanged, including every ADR that has an `origin` line or a status other than `proposed`.

## Sources

Collect the items to ask about, in this order:

1. **Open decisions.** `sh scripts/open-questions.sh <file>` lists the entries; take those with status `open` whose id starts with `adr-`, in file order. Read each entry's title and evidence.
2. **Earlier derived ADRs.** ADR files in `<project>/docs/adr/` with `status: proposed`, no `origin` line and the line "Derived by groma from existing code" (earlier groma versions wrote them). Take the title and `evidence`. An ADR with an `origin` line belongs to a change: never ask about it.

No item in either source: say so in one line (for example "No open decisions.") and stop.

## Interview

1. **Explain once**, before the first question of the run, in at most three sentences: an ADR records why a decision was made; the code shows what was chosen, not why; groma writes only the user's answers.
2. **Per item**, each message holds exactly one question:
   1. Show the decision (the title) and its evidence paths, then ask "Was this decided deliberately?" with the options yes, grown (not decided), don't know, skip.
   2. Yes: ask why it was decided.
   3. Then ask which alternatives were considered; "none" is a valid answer.

   Take what the user already said as answered: when a reply already gives the reason or the alternatives, record it and ask only for what is still missing. Ask open questions in neutral words; the reasons and alternatives come from the user alone, so name no example reason, candidate answer or alternative.
3. **At most five items per run.** Every item asked counts toward the five, whatever the answer (don't know and skip included). After the fifth, or when no item is left, print the state `<n> recorded, <n> dismissed, <n> open`: recorded and dismissed count this run's answers, open counts every item of both sources still unresolved (don't know and skip included). While items are left, ask whether to go on with the next five.

## Answers

- **Yes** (deliberate): write the ADR from [templates/adr-template.md](templates/adr-template.md) and resolve every placeholder:
  - `status: accepted`, `date` today, `decision-makers` the people the user named, else `git config user.name`; `consulted` and `informed` from the answers, else empty; `evidence` the item's paths; no `origin` line.
  - Title: the decision, e.g. "Use PostgreSQL for persistence".
  - Context and justification: the user's reason, in their words (translated into the template's language). No reason given: both read `Not yet documented.`.
  - Considered Options: the chosen option plus only the alternatives the user named. With none named, the section reads "No alternatives recorded.".
  - Decision Outcome: `Chosen option: "<decision>", because <the user's reason>.`
  - "Pros and Cons of the Options": one line `Not yet documented.`, without the per-option subsections, unless the user gave pros or cons.
  - Every other section (drivers, consequences, confirmation): `Not yet documented.` unless an answer says it.
  - For an open-questions entry: a new file `<project>/docs/adr/NNNN-<kebab-title>.md`, numbered after the highest ADR number found anywhere in the project. Set the entry to `answered`, with the ADR path as the "Resolved" result.
  - For an earlier derived ADR: rewrite that file in place, keeping its number and file name. Build the new content from the template and this run's answers only, by the rules above: the "Derived by groma from existing code ... confirm or reject" line and every old section (context, decision drivers, considered options, pros and cons, consequences) were invented and are left out; only the `evidence` paths carry over. This edit, like the status change on grown and the ADR index update, happens only after the user's answer (ADR 0083).
- **Grown** (not decided): write no ADR. For an open-questions entry: set it to `dismissed` with the reason "grown, not decided". For an earlier derived ADR: change only its `status` to `rejected` and replace its "More Information" text with "Rejected on <date>: grown, not decided."
- **Don't know** or **skip**: change nothing; the item stays open for the next run.

## Files

After each answered or dismissed item:

1. For an item from the open-questions file (source 1), update that file by the format reference: the entry's status line in place, a row `| <id> | <result> | <date> |` in "Resolved" (replacing `None yet.`), the counts table and `updated`. Never change other entries. An earlier derived ADR has no entry; it changes only its ADR file and the index.
2. Update `<project>/docs/adr/README.md`: a row for every new ADR, the new status for a rewritten or rejected one. No index yet: create it with a header row `| ADR | Title | Status | Date |` and list every ADR in `docs/adr/`.

At the end of the run, run `sh scripts/open-questions.sh --check <file>` when the file exists; fix what it names until it prints `summary<TAB>ok`. Then print the state line and the files written.
