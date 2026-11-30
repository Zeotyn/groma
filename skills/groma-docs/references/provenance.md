# Provenance of the prose docs

In `docs/vision.md`, `docs/concept.md`, `docs/glossary.md`, `docs/architecture.md` and `docs/risks.md` created by groma, every statement has one of three provenances. A statement without one is not written. `scripts/doc-provenance.sh` checks the sections of the table below.

| Provenance | Comes from | How it is marked |
|---|---|---|
| stated | the user's interview answer, or a sentence in a project file (README, existing docs, docstrings) | rephrased without adding content; the prose section ends with a `Source:` line, a table row names the source in its Evidence cell |
| read from code | what the code or configuration shows: paths, entry points, dependencies, configured external systems, module edges | `EXTRACTED` (read literally from a file) or `INFERRED` (derived from reading code), with at least one path |
| open | intent, goals, meanings, distinctions and boundaries that no file states and the user did not say | the section reads `Not yet documented.`; a section with a question key below adds the pointer line |

The line between them: the code shows *what* exists and how the parts connect; *why* and *what for* (intent, goals, meanings, distinctions, boundaries) come only from people or their files. What you would add while rephrasing becomes a question, not a sentence.

## Sections

`Kind` says how a section is checked: a prose section needs a `Source:` line, a tag with a path, `Not yet documented.` or `Not applicable: <reason>`; in a table section every row of a table with an Evidence column needs evidence (or the table holds the single row `| Not yet documented. | ... |`). A table without an Evidence column counts as prose. Sections not listed (architecture "Decisions") are not checked.

| Doc | Section | Kind | Question key | Cap |
|---|---|---|---|---|
| vision | Problem | prose | `vision:problem` | 1 |
| vision | Target users | prose | `vision:users` | 1 |
| vision | Goals | prose | `vision:goals` | 1 |
| vision | Non-goals | prose | `vision:non-goals` | 1 |
| vision | Success measures | prose | - | - |
| concept | Solution strategy | prose | `concept:strategy` | 1 |
| concept | Key capabilities | table | - | - |
| concept | Crosscutting concepts | prose | - | - |
| concept | Constraints | prose | - | - |
| glossary | Terms | table | `glossary:<term>`, `glossary:<a>-vs-<b>` | 3 per run |
| architecture | System context | prose | - | - |
| architecture | Containers | table | - | - |
| architecture | Building blocks | prose, table | `architecture:<topic>` | 3 per run |
| architecture | Runtime view | prose | - | - |
| architecture | Deployment | prose | - | - |
| risks | Risks | table | - | - |

A question key is created only when the section has no stated content, and only in a doc groma created in the same run. Glossary: a term the code defines without a stated meaning (`glossary:<term>`, entity names first), or two terms the code uses side by side without a stated difference (`glossary:<a>-vs-<b>`); neither row then names the other under "Not to be confused with". Architecture: a component boundary or responsibility the code does not show (`architecture:<topic>`). Terms and topics beyond the cap stay in the doc with `Not yet documented.` and get no question. Keys and names are kebab-case.

## Lines

- **Source**: `Source: <path>:<line>` for a project file, `Source: interview, <YYYY-MM-DD>` for an answer; several sources comma-separated in one line. One line closes the prose section, after its last statement.
- **Tag**: `EXTRACTED <path>` or `INFERRED <path>` (`path:line` where one construct shows it), in the sentence or in a table's Evidence cell.
- **Open**: `Not yet documented.` on its own line; a section with a question adds, on the next line:

  ```markdown
  Open question: <id> in docs/_groma/open-questions.md
  ```

  In the glossary the meaning (or "Not to be confused with") cell of the term's row reads `Not yet documented.`, and the pointer line follows the table.
- **Not applicable**: `Not applicable: <reason>`, for a section that cannot apply (the user said so).
