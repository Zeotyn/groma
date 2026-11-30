---
status: accepted
date: 2026-11-30
decision-makers: Eugen Waldschmidt
evidence: [skills/groma-docs/SKILL.md, skills/groma/SKILL.md, .claude-plugin/marketplace.json, scripts/shared-files.txt]
origin: c20-doc-provenance#D4
---

# Ask doc questions in a separate skill `groma-docs`

## Context and Problem Statement

Someone has to ask the user the open doc questions. Which skill does it?

## Considered Options

* A new skill `groma-docs`
* Extend `/groma-adrs`
* Rename `/groma-adrs` to `/groma-ask`

## Decision Outcome

Chosen option: "A new skill `groma-docs`". The user chose a separate skill over extending `/groma-adrs` or renaming it. `skills/groma-docs/` holds SKILL.md and vendored copies of the format reference, `open-questions.sh` and `doc-provenance.sh`. Its interview mirrors groma-adrs: explanation once, one question per message, no suggested answers, at most five per run, answer / not applicable / don't know / skip. It joins the `groma-docs` bundle; `/groma` names it in the summary after `/groma-adrs`, because a decision answer can also answer a doc question and decisions are the larger risk.

Extending `/groma-adrs` lost because its name and ADR-only explanation no longer fit, although it would keep one command. Renaming to `/groma-ask` lost because it breaks a command introduced one change ago.

### Consequences

Not yet documented.

### Confirmation

Not yet documented.
