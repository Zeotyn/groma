#!/usr/bin/env bats
# doc-provenance.sh checks that every checked section of the prose docs groma
# created (sections: skills/groma-lay-out/references/provenance.md) has a
# provenance: a Source: line, a tag with a path, Not yet documented. or
# Not applicable: <reason>; that every row of a table with an Evidence column
# has evidence; and that every Open question: <id> pointer names an entry of
# the open-questions file.

load helpers

S="$ROOT/skills/groma-lay-out/scripts/doc-provenance.sh"
TAB=$(printf '\t')

setup() {
  D="$BATS_TEST_TMPDIR/docs"
  mkdir -p "$D/_groma"
  Q="$D/_groma/open-questions.md"
  printf -- '---\ngenerated_by: groma\nupdated: 2026-11-30\n---\n\n# Open questions\n\n| Group | Open | Answered | Dismissed |\n|---|---|---|---|\n| Vision | 1 | 0 | 0 |\n| Concept | 1 | 0 | 0 |\n| Glossary | 1 | 0 | 0 |\n\n## Vision\n\n### vision-1 · Goals\n\n`open`\n\n- Key: vision:goals\n- Evidence: none\n- Ask: What should the project achieve?\n- Becomes: docs/vision.md › Goals\n\n## Concept\n\n### concept-1 · Solution strategy\n\n`open`\n\n- Key: concept:strategy\n- Evidence: README.md:1\n- Ask: How does the project solve the problem?\n- Becomes: docs/concept.md › Solution strategy\n\n## Glossary\n\n### glossary-1 · Item vs. Product\n\n`open`\n\n- Key: glossary:item-vs-product\n- Evidence: src/models/item.ts, src/models/product.ts\n- Ask: Are Item and Product different things?\n- Becomes: docs/glossary.md › Item, Product\n\n## Resolved\n\nNone yet.\n' > "$Q"
  cat > "$D/vision.md" <<'EOF'
---
title: Vision
status: draft
last_reviewed: 2026-11-30
---

# Vision

## Problem

Small shops lose track of unpaid invoices.

Source: README.md:3

## Target users

Shop owners who send invoices.

Source: interview, 2026-11-30

## Goals

Not yet documented.

Open question: vision-1 in docs/_groma/open-questions.md

## Non-goals

Not applicable: the user has not set any non-goals yet

## Success measures

Not yet documented.
EOF
  cat > "$D/concept.md" <<'EOF'
# Concept

## Solution strategy

Not yet documented.

Open question: concept-1 in docs/_groma/open-questions.md

## Key capabilities

| Capability | What it gives the user | Evidence |
|---|---|---|
| Create invoices | Not yet documented. | EXTRACTED src/routes/invoices.ts:12 |

## Crosscutting concepts

Configuration comes from environment variables (INFERRED, src/config.ts).

## Constraints

Not yet documented.
EOF
  cat > "$D/glossary.md" <<'EOF'
# Glossary

## Terms

| Term | Meaning | Context | Not to be confused with | Evidence |
|---|---|---|---|---|
| Item | Not yet documented. | catalog | | EXTRACTED src/models/item.ts |
| Product | Not yet documented. | catalog | | EXTRACTED src/models/product.ts |

Open question: glossary-1 in docs/_groma/open-questions.md
EOF
  cat > "$D/architecture.md" <<'EOF'
# Architecture

## System context

```mermaid
flowchart LR
  system[shop] --> db[(PostgreSQL)]
```

The system stores invoices in PostgreSQL (EXTRACTED docker-compose.yml).

## Containers

| Container | Technology | Responsibility | Evidence |
|---|---|---|---|
| api | Node.js | Not yet documented. | package.json |

## Building blocks

```mermaid
flowchart LR
  billing -.-> invoices
```

| From | To | Tag | Evidence |
|---|---|---|---|
| billing | invoices | INFERRED | src/billing/index.ts:12 |

## Runtime view

Not yet documented.

## Deployment

Not yet documented.

## Decisions

Architecture decisions are recorded in [adr/](adr/README.md).
EOF
  cat > "$D/risks.md" <<'EOF'
# Risks and technical debt

## Risks

| Id | Risk or debt | Likelihood | Impact | Mitigation | Owner | Status | Evidence |
|---|---|---|---|---|---|---|---|
| R1 | Migration 0042 drifts from the model | not rated | high | align the model | TBD | open | findings-2026-11-30.md#3, db/migrations/0042.sql |
EOF
}

docs() { echo "$D/vision.md" "$D/concept.md" "$D/glossary.md" "$D/architecture.md" "$D/risks.md"; }

# replace the line matching $2 in file $1 with $3 (awk, so no sed escaping)
swap() { awk -v old="$2" -v new="$3" '!d && $0 == old { print new; d = 1; next } 1' "$1" > "$1.tmp" && mv "$1.tmp" "$1"; }

@test "a doc set with a provenance for every section passes" {
  # shellcheck disable=SC2046
  run sh "$S" "$Q" $(docs)
  [ "$status" -eq 0 ]
  [ "$output" = "summary${TAB}ok" ]
}

@test "a prose section without source, tag or Not yet documented. is named with its line" {
  swap "$D/concept.md" "Open question: concept-1 in docs/_groma/open-questions.md" ""
  swap "$D/concept.md" "Not yet documented." "We import bank CSVs and match them to invoices."
  n=$(grep -n '^## Solution strategy$' "$D/concept.md" | cut -d: -f1)
  run sh "$S" "$Q" "$D/concept.md"
  [ "$status" -eq 1 ]
  assert_output_contains "error${TAB}$D/concept.md:${n}${TAB}Solution strategy: no provenance"
  [ "${lines[${#lines[@]}-1]}" = "summary${TAB}errors=1" ]
}

@test "a tag needs a path" {
  swap "$D/concept.md" "Configuration comes from environment variables (INFERRED, src/config.ts)." "Configuration comes from environment variables (INFERRED)."
  run sh "$S" "$Q" "$D/concept.md"
  [ "$status" -eq 1 ]
  assert_output_contains "Crosscutting concepts: no provenance"
}

@test "a Source: line needs a path or an interview date" {
  swap "$D/vision.md" "Source: README.md:3" "Source: the team"
  run sh "$S" "$Q" "$D/vision.md"
  [ "$status" -eq 1 ]
  assert_output_contains "Problem: no provenance"
}

@test "a table row without evidence is named with its line" {
  swap "$D/glossary.md" "| Product | Not yet documented. | catalog | | EXTRACTED src/models/product.ts |" "| Product | Not yet documented. | catalog | | |"
  n=$(grep -n '^| Product ' "$D/glossary.md" | cut -d: -f1)
  run sh "$S" "$Q" "$D/glossary.md"
  [ "$status" -eq 1 ]
  assert_output_contains "error${TAB}$D/glossary.md:${n}${TAB}Terms: row without evidence"
}

@test "a table with only a Not yet documented. row passes" {
  awk '/^\| Create invoices/ { print "| Not yet documented. | | |"; next } 1' "$D/concept.md" > "$D/c.md" && mv "$D/c.md" "$D/concept.md"
  run sh "$S" "$Q" "$D/concept.md"
  [ "$status" -eq 0 ]
}

@test "a table without an Evidence column counts as prose" {
  swap "$D/vision.md" "Not applicable: the user has not set any non-goals yet" '| Non-goal |\n|---|\n| No mobile app |'
  run sh "$S" "$Q" "$D/vision.md"
  [ "$status" -eq 1 ]
  assert_output_contains "Non-goals: no provenance"
}

@test "a dangling Open question pointer is named" {
  printf '\nOpen question: vision-4 in docs/_groma/open-questions.md\n' >> "$D/vision.md"
  n=$(grep -n 'vision-4' "$D/vision.md" | cut -d: -f1)
  run sh "$S" "$Q" "$D/vision.md"
  [ "$status" -eq 1 ]
  assert_output_contains "error${TAB}$D/vision.md:${n}${TAB}open question vision-4 not in $Q"
}

@test "Not applicable needs a reason" {
  swap "$D/vision.md" "Not applicable: the user has not set any non-goals yet" "Not applicable:"
  run sh "$S" "$Q" "$D/vision.md"
  [ "$status" -eq 1 ]
  assert_output_contains "Non-goals: no provenance"
}

@test "a checked section that is missing is an error" {
  grep -v '^## Runtime view$' "$D/architecture.md" > "$D/a.md" && mv "$D/a.md" "$D/architecture.md"
  run sh "$S" "$Q" "$D/architecture.md"
  [ "$status" -eq 1 ]
  assert_output_contains "error${TAB}$D/architecture.md:1${TAB}section Runtime view missing"
}

@test "sections outside the provenance table are not checked" {
  run sh "$S" "$Q" "$D/architecture.md"
  [ "$status" -eq 0 ]
}

@test "CRLF docs check like LF" {
  for f in $(docs); do awk '{ printf "%s\r\n", $0 }' "$f" > "$f.tmp" && mv "$f.tmp" "$f"; done
  awk '{ printf "%s\r\n", $0 }' "$Q" > "$Q.tmp" && mv "$Q.tmp" "$Q"
  # shellcheck disable=SC2046
  run sh "$S" "$Q" $(docs)
  [ "$status" -eq 0 ]
  [ "$output" = "summary${TAB}ok" ]
}

@test "a missing doc is an error" {
  run sh "$S" "$Q" "$D/none.md"
  [ "$status" -eq 1 ]
  assert_output_contains "error${TAB}$D/none.md:0${TAB}file not found"
}

@test "a doc the provenance table does not name is an error" {
  printf '# Notes\n' > "$D/notes.md"
  run sh "$S" "$Q" "$D/notes.md"
  [ "$status" -eq 1 ]
  assert_output_contains "error${TAB}$D/notes.md:0${TAB}not a provenance doc"
}

@test "a missing open-questions file fails only when a pointer exists" {
  rm "$Q"
  run sh "$S" "$Q" "$D/architecture.md" "$D/risks.md"
  [ "$status" -eq 0 ]
  run sh "$S" "$Q" "$D/vision.md"
  [ "$status" -eq 1 ]
  assert_output_contains "open question vision-1 not in $Q"
}

@test "usage error exits 2" {
  run sh "$S"
  [ "$status" -eq 2 ]
  run sh "$S" "$Q"
  [ "$status" -eq 2 ]
}

@test "a table without an Evidence column passes with only a Not yet documented. row" {
  swap "$D/vision.md" "Not yet documented." '| Measure | Target | How we check |\n|---|---|---|\n| Not yet documented. | | |'
  run sh "$S" "$Q" "$D/vision.md"
  [ "$status" -eq 0 ]
}

@test "extensionless files with a line number count as paths; a word with a dot after the tag does not" {
  swap "$D/concept.md" "Configuration comes from environment variables (INFERRED, src/config.ts)." "Built from a Dockerfile (EXTRACTED Dockerfile:1)."
  run sh "$S" "$Q" "$D/concept.md"
  [ "$status" -eq 0 ]
  swap "$D/concept.md" "Built from a Dockerfile (EXTRACTED Dockerfile:1)." "The operator earns money. INFERRED from Node.js usage."
  run sh "$S" "$Q" "$D/concept.md"
  [ "$status" -eq 1 ]
  assert_output_contains "Crosscutting concepts: no provenance"
}

@test "an evidence cell needs a path or a source" {
  swap "$D/concept.md" "| Create invoices | Not yet documented. | EXTRACTED src/routes/invoices.ts:12 |" "| Create invoices | Saves time | INFERRED |"
  run sh "$S" "$Q" "$D/concept.md"
  [ "$status" -eq 1 ]
  assert_output_contains "Key capabilities: row without evidence"
}

@test "Not yet documented. next to other prose fails" {
  swap "$D/concept.md" "Not yet documented." "Not yet documented.\nThe operator earns money from ads."
  run sh "$S" "$Q" "$D/concept.md"
  [ "$status" -eq 1 ]
  assert_output_contains "Solution strategy: Not yet documented. next to other text"
}

@test "a tagged table row does not cover untagged prose in the same section" {
  printf '\nThe api module is responsible for billing.\n' > "$D/extra"
  awk -v f="$D/extra" '/^## Runtime view$/ { while ((getline l < f) > 0) print l; print "" } 1' "$D/architecture.md" > "$D/a.md" && mv "$D/a.md" "$D/architecture.md"
  run sh "$S" "$Q" "$D/architecture.md"
  [ "$status" -eq 1 ]
  assert_output_contains "Building blocks: no provenance"
}

@test "a pointer must name an open entry of the doc's own group" {
  printf '\nOpen question: concept-1 in docs/_groma/open-questions.md\n' >> "$D/vision.md"
  run sh "$S" "$Q" "$D/vision.md"
  [ "$status" -eq 1 ]
  assert_output_contains "open question concept-1 belongs to another doc"
  sed 's/^`open`$/`answered`/' "$Q" > "$Q.tmp" && mv "$Q.tmp" "$Q"
  run sh "$S" "$Q" "$D/concept.md"
  [ "$status" -eq 1 ]
  assert_output_contains "open question concept-1 is answered"
}

@test "path forms: brackets, scopes, line and column, finding anchors pass; 1.5, e.g. do not" {
  mkdir -p "$D/x"
  for ev in 'EXTRACTED src/app/[id]/page.tsx:3' 'src/app/(shop)/page.tsx' '@scope/pkg' 'src/a.ts:12:5' 'docs/_groma/findings-2026-11-30.md#3'; do
    awk -v ev="$ev" '/^\| Create invoices/ { print "| Create invoices | Not yet documented. | " ev " |"; next } 1' "$D/concept.md" > "$D/x/concept.md"
    run sh "$S" "$Q" "$D/x/concept.md"
    [ "$status" -eq 1 ] && { echo "rejected: $ev"; return 1; }
  done
  for ev in '1.5' 'see e.g. the code'; do
    awk -v ev="$ev" '/^\| Create invoices/ { print "| Create invoices | Not yet documented. | " ev " |"; next } 1' "$D/concept.md" > "$D/x/concept.md"
    run sh "$S" "$Q" "$D/x/concept.md"
    assert_output_contains "row without evidence"
  done
}
