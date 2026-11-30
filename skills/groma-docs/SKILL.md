---
name: groma-docs
description: Asks what groma could not read from code and writes only the answers into the docs. Use for /groma-docs, "answer doc questions", "fill the docs".
---

# groma-docs

Turn the doc questions groma left open into doc text in the user's own words, or dismiss them. Re-runnable: each run asks a few, the rest wait for the next one.

**User language.** Talk to the user in the language of their latest message: questions, summaries, hints, warnings, escalations and the reasons for commands you print. Commands, paths, config keys and ids stay literal. Files you write, the findings report too, keep the language of their templates.

**Only the user's words.** Every sentence you write into a doc comes from an answer in this run, rephrased without additions and translated into the doc's language. Never add a reason, an example or a consequence the user did not say.

Paths are relative to this skill folder unless they start with `<project>`. The open-questions file is `<project>/docs/_groma/open-questions.md`; its format is [references/open-questions.md](references/open-questions.md), the pointer and `Source:` lines are in [references/provenance.md](references/provenance.md).

**Writes.** Write only `<project>/docs/_groma/open-questions.md` and, in the doc named by an answered entry's `Becomes` field, the target section's pointer lines and the doc's `last_reviewed`. Leave every other file and every other line unchanged (AGENTS.md exception, ADR 0088).

## Sources

`sh scripts/open-questions.sh <file>` lists the entries; take those with status `open` whose id starts with `vision-`, `concept-`, `glossary-` or `architecture-`, in file order. No such entry: say so in one line, name `/groma-adrs` when entries starting with `adr-` are open, and stop.

## Interview

1. **Explain once**, before the first question of the run, in at most three sentences: groma wrote into the docs only what a file or the user said; goals, strategy, meanings and boundaries are not in the code; so groma asks instead of guessing.
2. **Per entry**, each message holds exactly one question: the entry's `Ask`, its evidence paths (none when it reads `none`), and the options answer, not applicable, don't know, skip. Name no example, candidate answer or wording.
3. **At most five entries per run.** Every entry asked counts, whatever the answer. After the fifth, or when no entry is left, print `<n> written, <n> dismissed, <n> open`: written and dismissed count this run's answers, open counts every doc question still open (don't know and skip included). While entries are left, ask whether to go on with the next five.

## Answers

The target is the doc and section of the entry's `Becomes` field. Its open marker is the line `Open question: <id> in docs/_groma/open-questions.md` and the `Not yet documented.` line right above it; in the glossary, the pointer line below the table and the `Not yet documented.` cell (meaning or "Not to be confused with") of the term's row.

- **Answer**: replace the open marker with the user's words and a line `Source: interview, <YYYY-MM-DD>`; in the glossary, write the words into the cell, add `interview, <date>` to the row's Evidence cell and remove the pointer line. Set the doc's `last_reviewed` to today. The entry becomes `answered`, with `<doc path> › <section>` as the "Resolved" result.
- **Pointer line missing** (the user edited the doc since): write nothing to the doc. Show the answer as text to paste, and set the entry to `answered` with the result "not written: pointer line missing".
- **Not applicable**: replace the open marker with `Not applicable: <the user's reason>` and set the entry to `dismissed` with that reason.
- **Don't know** or **skip**: change nothing; the entry stays open for the next run.

## Files

After each answered or dismissed entry, update the open-questions file by the format reference: the entry's status line in place, a row `| <id> | <result> | <date> |` in "Resolved" (replacing `None yet.`), the counts table and `updated`. Never change other entries.

At the end of the run, run `sh scripts/open-questions.sh --check <file>` and `sh scripts/doc-provenance.sh <file> <each doc you changed>`; fix your own edits until both print `summary<TAB>ok`. Then print the state line and the files written.
