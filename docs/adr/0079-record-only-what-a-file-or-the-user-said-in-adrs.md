---
status: proposed
date: 2026-11-30
decision-makers: Eugen Waldschmidt
evidence: [skills/groma-survey/SKILL.md, skills/groma-survey/templates/findings.md, skills/groma-lay-out/SKILL.md]
origin: c19-groma-adrs#D1
---

# Record in ADRs only what a file or the user said

## Context and Problem Statement

On a brownfield project without ADRs, groma-survey derived decisions from the code and wrote them as full MADR files with `status: proposed`. The code shows what was chosen, never why, so context, drivers, options and justification were guesses that read like recorded decisions, and agents follow ADRs. Where may ADR content come from?

## Considered Options

* Decision candidates instead of ADR files; an ADR only from the user's answer or a change's design
* Skeleton ADRs with the decision and evidence, the why left `unknown`
* Asking about every decision during `/groma`
* Keeping derived ADRs with a stronger warning

## Decision Outcome

Chosen option: "Decision candidates instead of ADR files", because only the people on the project know the why, and groma's rule already says a missing input means "Not yet documented.". The survey records each decision as a candidate (key, decision, evidence) and writes no ADR file. Style-tool ADRs list only the tools the interview showed, under "Options offered in the groma interview:", or "No alternatives recorded.". Sections no answer fills read "Not yet documented.".

Skeleton ADRs lost because a half-empty ADR still looks decided and gets cited. Asking during `/groma` lost because it makes onboarding long when the user wants it over. A stronger warning lost because it does not stop rubber-stamping.

### Consequences

* Good, because every ADR sentence has a source a reader can check.
* Bad, because brownfield projects end onboarding with no ADR beyond the seeds until someone runs `/groma-adrs`.

### Confirmation

The structure check `adrs` fails when a skill file outside groma-adrs contains "Derived by groma" or the findings template has no "Decision candidates" section; the brownfield evals assert no ADR file contains "Derived by groma".
