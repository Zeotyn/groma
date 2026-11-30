---
title: Architecture decision records
status: current
last_reviewed: 2026-11-11
review_after_days: 90
owner: Eugen Waldschmidt
sources: [docs/adr/]
---

# Architecture decision records

Format: [MADR 4.0](https://adr.github.io/madr/). File names: `NNNN-kebab-title.md`, numbers are never reused. Accepted ADRs are not edited; a new ADR supersedes them.

| ADR | Title | Status | Date |
|---|---|---|---|
| [0001](0001-record-architecture-decisions.md) | Record architecture decisions | accepted | 2026-11-04 |
| [0002](0002-adopt-groma-docs-structure.md) | Adopt the groma docs structure | accepted | 2026-11-04 |

<!-- groma: list further ADRs here, including ADRs found elsewhere in the repository (with their path) -->
| [0003](0003-ship-self-contained-skill-folders.md) | Ship self-contained skill folders from one repository with per-agent manifests | accepted | 2026-11-04 |
| [0004](0004-stack-knowledge-in-reference-tables.md) | Keep stack knowledge in reference tables, not code | accepted | 2026-11-04 |
| [0005](0005-posix-sh-scripts.md) | Write runtime scripts in POSIX sh | accepted | 2026-11-04 |
| [0006](0006-additive-writes-only.md) | Never edit existing files in a target project | accepted | 2026-11-04 |
| [0007](0007-data-model-from-files-no-db.md) | Derive the data model from files, never connect to a database | accepted | 2026-11-04 |
| [0008](0008-four-level-test-strategy.md) | Test in four levels: structure, scripts, invariant, evals | accepted | 2026-11-04 |
| [0009](0009-separate-skill-for-review-loop-orchestration.md) | Run change orchestration in a separate skill, groma-loop | accepted | 2026-11-04 |
| [0010](0010-call-reviewer-clis-headless-through-review-sh.md) | Invoke reviewers through one headless, read-only wrapper script | accepted | 2026-11-04 |
| [0011](0011-reviewers-answer-in-a-validated-findings-table.md) | Require reviewer findings in a fixed Markdown table | accepted | 2026-11-04 |
| [0012](0012-limit-apply-reviews-to-the-task-group-diff.md) | Review apply work from the task group diff, not the whole repository | accepted | 2026-11-04 |
| [0013](0013-keep-status-script-in-groma-methodology.md) | Keep the status script in groma-methodology | accepted | 2026-11-04 |
| [0014](0014-offer-session-start-hook-in-local-settings.md) | Offer the status hook in local, uncommitted Claude settings | accepted | 2026-11-04 |
| [0015](0015-cli-installs-while-skills-stay-self-contained.md) | Let the CLI install skills while the skills stay self-contained | accepted | 2026-11-04 |
| [0016](0016-node-esm-cli-with-one-runtime-dependency.md) | Write the CLI in Node ESM with one runtime dependency | accepted | 2026-11-04 |
| [0017](0017-store-install-recipes-in-yaml-data-files.md) | Store install recipes in YAML data files shared by CLI and skills | accepted | 2026-11-04 |
| [0018](0018-track-generated-files-by-hash-for-ownership.md) | Track generated files by version and hash to decide ownership | accepted | 2026-11-04 |
| [0019](0019-offer-to-skip-claude-copies-when-plugin-is-installed.md) | Offer to skip Claude skill copies when the groma plugin is installed | accepted | 2026-11-04 |
| [0020](0020-share-step-state-between-cli-and-groma-skill.md) | Share step state between the CLI and the /groma skill | accepted | 2026-11-04 |
| [0021](0021-test-the-cli-with-unit-tests-bats-and-pack-check.md) | Test the CLI with unit tests, stubbed bats runs and a pack check | accepted | 2026-11-04 |
| [0022](0022-detect-docs-impact-from-changed-paths-and-doc-sources.md) | Detect docs impact by matching changed paths to doc sources | accepted | 2026-11-04 |
| [0023](0023-link-adrs-to-design-decisions-through-origin-frontmatter.md) | Link ADRs to design decisions through an origin frontmatter key | accepted | 2026-11-04 |
| [0024](0024-gate-docs-with-four-levels-default-review.md) | Gate docs with four levels and default to review | accepted | 2026-11-04 |
| [0025](0025-allow-docs-edits-inside-a-change-as-authored-work.md) | Treat docs edits inside a change as authored work | accepted | 2026-11-04 |
| [0026](0026-record-docs-exceptions-as-a-task-line.md) | Record docs exceptions as a task line with a reason | accepted | 2026-11-04 |
| [0027](0027-detect-milestone-gates-from-missing-child-references.md) | Detect a milestone gate when no active change references the milestone | accepted | 2026-11-04 |
| [0028](0028-let-last-reviewed-cover-source-commits-of-that-day.md) | Let last_reviewed cover source commits up to the end of that day | accepted | 2026-11-04 |
| [0029](0029-report-repository-state-from-local-git-only.md) | Report uncommitted and unpushed work from local git state only | accepted | 2026-11-04 |
| [0030](0030-toggle-uncommitted-and-unpushed-reminders-separately.md) | Toggle the uncommitted and unpushed reminders separately | accepted | 2026-11-04 |
| [0031](0031-link-tool-configs-from-the-code-style-doc.md) | Link tool configs from the code-style doc instead of restating their rules | accepted | 2026-11-11 |
| [0032](0032-report-style-drift-statically-without-running-project-tools.md) | Report style drift statically without running project tools | accepted | 2026-11-11 |
| [0033](0033-drive-style-detection-and-setup-from-one-reference-table.md) | Drive style detection and setup from one reference table | accepted, refined by [0051](0051-vendor-shared-files-into-each-skill.md) | 2026-11-11 |
| [0034](0034-infer-conventions-by-the-agent-bounded-and-cited.md) | Infer conventions by the agent, bounded and cited | accepted | 2026-11-11 |
| [0035](0035-write-style-configs-to-new-paths-and-ask-before-installs.md) | Write style configs to new paths and ask before installs | accepted | 2026-11-11 |
| [0036](0036-reach-the-style-through-three-pointers.md) | Reach the style through three pointers | accepted | 2026-11-11 |
| [0037](0037-carry-the-git-workflow-in-agents-md-from-the-config.md) | Carry the git workflow in AGENTS.md, sourced from the config | accepted | 2026-11-11 |
| [0038](0038-integrate-with-three-fixed-command-sequences.md) | Integrate with three fixed command sequences | accepted | 2026-11-11 |
| [0039](0039-abort-and-escalate-on-git-conflicts.md) | Abort and escalate on git conflicts, never force | accepted | 2026-11-11 |
| [0040](0040-recommend-the-git-workflow-from-the-history-by-script.md) | Recommend the git workflow from the history by script | accepted | 2026-11-11 |
| [0041](0041-commit-one-review-unit-at-a-time.md) | Commit one review unit at a time | accepted | 2026-11-11 |
| [0042](0042-show-the-next-action-on-display-only-channels.md) | Show the next action on display-only channels, never steer the agent | accepted | 2026-11-12 |
| [0043](0043-pick-the-next-action-from-a-fixed-ladder-in-a-script.md) | Pick the next action from a fixed ladder in a script, built on status.sh | accepted | 2026-11-12 |
| [0044](0044-offer-the-status-line-only-as-a-snippet.md) | Offer the status line only as a snippet | accepted | 2026-11-12 |
| [0045](0045-cache-the-next-action-on-repository-state.md) | Cache the next action on repository state | accepted | 2026-11-12 |
| [0046](0046-debounce-the-stop-hook-on-change-and-time.md) | Debounce the Stop hook on change and time | accepted | 2026-11-12 |
| [0047](0047-describe-hook-adapters-per-agent-as-data.md) | Describe hook adapters per agent as data | accepted | 2026-11-12 |
| [0048](0048-publish-to-npm-through-trusted-publishing.md) | Publish to npm through trusted publishing | accepted | 2026-11-12 |
| [0049](0049-publish-releases-directly-not-staged.md) | Publish releases directly, not staged | accepted | 2026-11-12 |
| [0050](0050-ship-bundles-and-hooks-through-the-plugin-manifest.md) | Ship bundles and hooks through the plugin manifest | accepted | 2026-11-12 |
| [0051](0051-vendor-shared-files-into-each-skill.md) | Vendor shared files into each skill, kept identical by a sync script and a check | accepted | 2026-11-12 |
| [0052](0052-ship-the-next-action-hooks-in-the-plugin.md) | Ship the next-action hooks in the plugin | accepted | 2026-11-13 |
| [0053](0053-let-the-project-decide-and-fall-back-to-a-global-flag-file.md) | Let the project decide the next action and fall back to a global flag file | accepted | 2026-11-13 |
| [0054](0054-give-the-next-action-to-the-agent-at-session-start.md) | Give the next action to the agent at session start, once per session | accepted | 2026-11-13 |
| [0055](0055-print-commands-instead-of-writing-outside-the-project.md) | Print the flag command instead of writing outside the project | accepted | 2026-11-13 |
| [0056](0056-ship-a-pill-line-for-existing-status-lines.md) | Ship a pill line for status lines that already render pills | accepted | 2026-11-13 |
| [0057](0057-mirror-the-cli-materialization-rules-in-a-shell-script.md) | Mirror the CLI's materialization rules in a shell script | accepted | 2026-11-13 |
| [0058](0058-copy-the-groma-skills-into-the-project-by-default.md) | Copy the groma skills into the project by default on the agent path | accepted | 2026-11-13 |
| [0059](0059-copy-the-skills-also-when-the-plugin-is-installed.md) | Copy the skills also when the Claude plugin is installed, and print how to switch it off | accepted | 2026-11-13 |
| [0062](0062-make-the-milestone-a-roadmap-section-not-a-change.md) | Make the milestone a roadmap section, not a change | accepted | 2026-11-16 |
| [0063](0063-carry-the-type-inside-a-milestone-as-a-type-word.md) | Carry the type inside a milestone as a type word | accepted | 2026-11-16 |
| [0064](0064-drop-the-docs-change-type.md) | Drop the docs change type | accepted | 2026-11-16 |
| [0065](0065-number-changes-without-zero-padding.md) | Number changes without zero padding | accepted | 2026-11-16 |
| [0066](0066-fill-only-marked-blocks-of-the-roadmap.md) | Fill only marked blocks of the roadmap | accepted | 2026-11-16 |
| [0067](0067-read-the-release-gate-from-the-roadmap.md) | Read the release gate from the roadmap | accepted | 2026-11-16 |
| [0068](0068-migrate-change-names-by-baseline-and-suggestions.md) | Migrate change names by baseline and suggestions, never by renaming | accepted | 2026-11-16 |
| [0069](0069-run-the-brownfield-survey-in-a-subagent.md) | Run the brownfield survey in a subagent where the agent has one | accepted | 2026-11-16 |
| [0070](0070-talk-to-the-user-in-the-users-language.md) | Talk to the user in the user's language, stated once in every skill | accepted | 2026-11-16 |
| [0071](0071-cap-always-loaded-text-by-characters-and-lines.md) | Cap always-loaded text by characters and lines | accepted | 2026-11-12 |
| [0073](0073-recognize-the-openspec-generation-from-project-files.md) | Recognize the OpenSpec generation from project files | accepted | 2026-11-17 |
| [0074](0074-measure-the-effect-on-one-fixture-with-repeated-runs.md) | Measure the effect on one fixture with repeated runs per side | accepted | 2026-11-17 |
| [0075](0075-offer-a-repository-in-the-interview.md) | Offer a repository in the interview, recommended for greenfield only | accepted | 2026-11-19 |
| [0076](0076-offer-the-first-commit-before-the-summary.md) | Offer the first commit before the summary, only in a repository without commits | accepted | 2026-11-19 |
| [0077](0077-write-gitignore-from-a-stack-table-only-when-absent.md) | Write `.gitignore` from a stack table, only when absent | accepted | 2026-11-19 |
| [0078](0078-turn-git-off-with-git-enabled-false.md) | Turn git off consistently with `git.enabled: false` | accepted | 2026-11-19 |
| [0079](0079-record-only-what-a-file-or-the-user-said-in-adrs.md) | Record in ADRs only what a file or the user said | accepted | 2026-11-30 |
| [0080](0080-collect-guesses-in-one-open-questions-file.md) | Collect guesses in one file `docs/_groma/open-questions.md`, owned by groma | accepted | 2026-11-30 |
| [0081](0081-key-open-questions-by-subject-and-keep-resolved-entries.md) | Key open questions by subject, never reuse ids, keep resolved entries | accepted | 2026-11-30 |
| [0082](0082-ask-decisions-in-a-separate-skill-groma-adrs.md) | Ask decisions in a separate skill `groma-adrs` that holds the format | accepted | 2026-11-30 |
| [0083](0083-rewrite-earlier-derived-adrs-only-after-an-answer.md) | Rewrite earlier derived ADRs only after an answer | accepted | 2026-11-30 |
| [0084](0084-write-a-statement-in-the-prose-docs-only-as-stated-read-from-code-or-open.md) | Write a statement in the prose docs only as stated, read from code or open | proposed | 2026-11-30 |
| [0085](0085-ask-a-fixed-capped-set-of-doc-questions.md) | Ask a fixed, capped set of doc questions | proposed | 2026-11-30 |
| [0086](0086-keep-doc-questions-in-the-existing-file-one-group-per-target-doc.md) | Keep doc questions in the existing file, one group per target doc | proposed | 2026-11-30 |
| [0087](0087-ask-doc-questions-in-a-separate-skill-groma-docs.md) | Ask doc questions in a separate skill `groma-docs` | proposed | 2026-11-30 |
| [0088](0088-edit-only-the-pointer-line-that-groma-docs-answers.md) | Edit only the pointer line that `groma-docs` answers | proposed | 2026-11-30 |
| [0089](0089-carry-a-code-map-draft-from-the-survey-to-the-architecture-doc.md) | Carry a code map draft from the survey to the architecture doc | proposed | 2026-11-30 |
| [0090](0090-check-provenance-with-the-script-doc-provenance-sh.md) | Check provenance with the script `doc-provenance.sh` | proposed | 2026-11-30 |

Decision notes D1-D11 also live in `openspec/changes/c001-groma-suite/design.md` (change design, not ADRs).
