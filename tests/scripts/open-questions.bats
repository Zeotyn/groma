#!/usr/bin/env bats
# open-questions.sh lists the entries of docs/_groma/open-questions.md, counts
# them per group and, with --check, validates ids, keys, statuses, fields and
# the counts table (format: skills/groma-adrs/references/open-questions.md).

load helpers

S="$ROOT/skills/groma-adrs/scripts/open-questions.sh"
TAB=$(printf '\t')

entry() { # id title status key
  printf '### %s · %s\n\n`%s`\n\n- Key: %s\n- Evidence: package.json\n- Ask: Was this chosen deliberately, and why?\n- Becomes: an ADR in docs/adr/\n\n' "$1" "$2" "$3" "$4"
}

valid() { # file
  {
    printf -- '---\ngenerated_by: groma\nupdated: 2026-11-30\n---\n\n# Open questions\n\nExplanation.\n\n'
    printf '| Group | Open | Answered | Dismissed |\n|---|---|---|---|\n| Decisions | 2 | 1 | 1 |\n\n## Decisions\n\n'
    entry adr-1 "PostgreSQL for persistence" open adr:persistence
    entry adr-2 "Express as the web framework" dismissed adr:framework
    entry adr-3 "Jest for tests" answered adr:test
    entry adr-4 "REST API" open adr:api-style
    printf '## Resolved\n\n| Id | Result | Date |\n|---|---|---|\n| adr-2 | grown, not decided | 2026-11-30 |\n| adr-3 | docs/adr/0003-use-jest.md | 2026-11-30 |\n'
  } > "$1"
}

@test "lists one line per entry: id, status, key, title" {
  valid "$BATS_TEST_TMPDIR/q.md"
  run sh "$S" "$BATS_TEST_TMPDIR/q.md"
  [ "$status" -eq 0 ]
  [ "${#lines[@]}" -eq 4 ]
  [ "${lines[0]}" = "adr-1${TAB}open${TAB}adr:persistence${TAB}PostgreSQL for persistence" ]
  [ "${lines[1]}" = "adr-2${TAB}dismissed${TAB}adr:framework${TAB}Express as the web framework" ]
}

@test "--counts prints open, answered and dismissed per group" {
  valid "$BATS_TEST_TMPDIR/q.md"
  run sh "$S" --counts "$BATS_TEST_TMPDIR/q.md"
  [ "$status" -eq 0 ]
  [ "$output" = "Decisions${TAB}2${TAB}1${TAB}1" ]
}

@test "--check passes a valid file" {
  valid "$BATS_TEST_TMPDIR/q.md"
  run sh "$S" --check "$BATS_TEST_TMPDIR/q.md"
  [ "$status" -eq 0 ]
  [ "$output" = "summary${TAB}ok" ]
}

@test "--check passes the example of the format reference" {
  awk '/^```markdown$/ { f = 1; next } /^```$/ && f { exit } f' \
    "$ROOT/skills/groma-adrs/references/open-questions.md" > "$BATS_TEST_TMPDIR/q.md"
  run sh "$S" --check "$BATS_TEST_TMPDIR/q.md"
  [ "$status" -eq 0 ]
}

@test "a missing file lists nothing and exits 0" {
  for mode in "" --counts --check; do
    # shellcheck disable=SC2086
    run sh "$S" $mode "$BATS_TEST_TMPDIR/none.md"
    [ "$status" -eq 0 ]
    [ -z "$output" ]
  done
}

@test "--check fails on a repeated id and names its line" {
  valid "$BATS_TEST_TMPDIR/q.md"
  sed 's/^### adr-4 /### adr-1 /' "$BATS_TEST_TMPDIR/q.md" > "$BATS_TEST_TMPDIR/r.md"
  n=$(grep -n '^### adr-1 · REST' "$BATS_TEST_TMPDIR/r.md" | cut -d: -f1)
  run sh "$S" --check "$BATS_TEST_TMPDIR/r.md"
  [ "$status" -eq 1 ]
  assert_output_contains "error${TAB}${n}${TAB}id adr-1 repeats"
}

@test "--check fails on a repeated key and names both ids" {
  valid "$BATS_TEST_TMPDIR/q.md"
  sed 's/^- Key: adr:api-style$/- Key: adr:persistence/' "$BATS_TEST_TMPDIR/q.md" > "$BATS_TEST_TMPDIR/r.md"
  n=$(grep -n '^- Key: adr:persistence' "$BATS_TEST_TMPDIR/r.md" | tail -1 | cut -d: -f1)
  run sh "$S" --check "$BATS_TEST_TMPDIR/r.md"
  [ "$status" -eq 1 ]
  assert_output_contains "error${TAB}${n}${TAB}key adr:persistence repeats: adr-1, adr-4"
}

@test "--check fails on an unknown status" {
  valid "$BATS_TEST_TMPDIR/q.md"
  awk '!d && $0 == "`open`" { print "`pending`"; d = 1; next } 1' "$BATS_TEST_TMPDIR/q.md" > "$BATS_TEST_TMPDIR/r.md"
  n=$(grep -n '^`pending`$' "$BATS_TEST_TMPDIR/r.md" | cut -d: -f1)
  run sh "$S" --check "$BATS_TEST_TMPDIR/r.md"
  [ "$status" -eq 1 ]
  assert_output_contains "error${TAB}${n}${TAB}adr-1: unknown status pending"
}

@test "--check fails on each missing field and names the entry's line" {
  valid "$BATS_TEST_TMPDIR/q.md"
  n=$(grep -n '^### adr-1 ' "$BATS_TEST_TMPDIR/q.md" | cut -d: -f1)
  for f in Key Evidence Ask Becomes; do
    awk -v f="$f" '!d && index($0, "- " f ": ") == 1 { d = 1; next } 1' "$BATS_TEST_TMPDIR/q.md" > "$BATS_TEST_TMPDIR/r.md"
    run sh "$S" --check "$BATS_TEST_TMPDIR/r.md"
    [ "$status" -eq 1 ]
    assert_output_contains "error${TAB}${n}${TAB}adr-1: field $f missing"
    [ "${lines[${#lines[@]}-1]}" = "summary${TAB}errors=1" ]
  done
}

@test "an empty Resolved section reading None yet passes" {
  {
    printf -- '---\ngenerated_by: groma\nupdated: 2026-11-30\n---\n\n# Open questions\n\n'
    printf '| Group | Open | Answered | Dismissed |\n|---|---|---|---|\n| Decisions | 1 | 0 | 0 |\n\n## Decisions\n\n'
    entry adr-1 "PostgreSQL for persistence" open adr:persistence
    printf '## Resolved\n\nNone yet.\n'
  } > "$BATS_TEST_TMPDIR/q.md"
  run sh "$S" --check "$BATS_TEST_TMPDIR/q.md"
  [ "$status" -eq 0 ]
}

@test "two groups are counted apart; a fenced example is ignored" {
  {
    printf '# Open questions\n\n| Group | Open | Answered | Dismissed |\n|---|---|---|---|\n| Decisions | 1 | 0 | 0 |\n| Glossary | 0 | 0 | 1 |\n\n## Decisions\n\n'
    entry adr-1 "PostgreSQL for persistence" open adr:persistence
    printf '```markdown\n### adr-9 · example\n```\n\n## Glossary\n\n'
    entry term-1 "Order" dismissed term:order
    printf '## Resolved\n\n| Id | Result | Date |\n|---|---|---|\n| term-1 | not a term | 2026-11-30 |\n'
  } > "$BATS_TEST_TMPDIR/q.md"
  run sh "$S" --counts "$BATS_TEST_TMPDIR/q.md"
  [ "$output" = "$(printf 'Decisions\t1\t0\t0\nGlossary\t0\t0\t1')" ]
  run sh "$S" --check "$BATS_TEST_TMPDIR/q.md"
  [ "$status" -eq 0 ]
}

@test "--check fails on a counts row without a section" {
  valid "$BATS_TEST_TMPDIR/q.md"
  sed 's/^| Decisions | 2 | 1 | 1 |$/&\
| Glossary | 0 | 0 | 0 |/' "$BATS_TEST_TMPDIR/q.md" > "$BATS_TEST_TMPDIR/r.md"
  run sh "$S" --check "$BATS_TEST_TMPDIR/r.md"
  [ "$status" -eq 1 ]
  assert_output_contains "counts row Glossary has no section"
}

@test "--check fails on a missing status line" {
  valid "$BATS_TEST_TMPDIR/q.md"
  awk '!d && $0 == "`open`" { d = 1; next } 1' "$BATS_TEST_TMPDIR/q.md" > "$BATS_TEST_TMPDIR/r.md"
  run sh "$S" --check "$BATS_TEST_TMPDIR/r.md"
  [ "$status" -eq 1 ]
  assert_output_contains "adr-1: status missing"
}

@test "--check fails when the counts table disagrees with the entries" {
  valid "$BATS_TEST_TMPDIR/q.md"
  sed 's/^| Decisions | 2 | 1 | 1 |$/| Decisions | 3 | 1 | 1 |/' "$BATS_TEST_TMPDIR/q.md" > "$BATS_TEST_TMPDIR/r.md"
  n=$(grep -n '^| Decisions ' "$BATS_TEST_TMPDIR/r.md" | cut -d: -f1)
  run sh "$S" --check "$BATS_TEST_TMPDIR/r.md"
  [ "$status" -eq 1 ]
  assert_output_contains "error${TAB}${n}${TAB}counts for Decisions are 3/1/1, entries give 2/1/1"
}

@test "--check fails when a group has no row in the counts table" {
  valid "$BATS_TEST_TMPDIR/q.md"
  grep -v '^| Decisions ' "$BATS_TEST_TMPDIR/q.md" > "$BATS_TEST_TMPDIR/r.md"
  run sh "$S" --check "$BATS_TEST_TMPDIR/r.md"
  [ "$status" -eq 1 ]
  assert_output_contains "counts table has no row for Decisions"
}

@test "usage error exits 2" {
  run sh "$S"
  [ "$status" -eq 2 ]
  run sh "$S" --bogus "$BATS_TEST_TMPDIR/q.md"
  [ "$status" -eq 2 ]
}

@test "--check fails on malformed headings, ids, keys and empty values" {
  valid "$BATS_TEST_TMPDIR/q.md"
  check_with() { # sed-expression expected-message
    sed "$1" "$BATS_TEST_TMPDIR/q.md" > "$BATS_TEST_TMPDIR/r.md"
    run sh "$S" --check "$BATS_TEST_TMPDIR/r.md"
    [ "$status" -eq 1 ] || { echo "passed: $1"; return 1; }
    assert_output_contains "$2"
  }
  check_with 's/^### adr-4 · REST API$/### adr-4 - REST API/' 'heading needs "<id> · <title>"'
  check_with 's/^### adr-4 /### ADR4 /' 'id ADR4 is not <prefix>-<n>'
  check_with 's/^- Key: adr:api-style$/- Key: api style/' 'adr-4: key "api style" is not <prefix>:<kebab-name>'
  check_with 's/^- Key: adr:api-style$/- Key:/' 'adr-4: field Key empty'
}

@test "--check fails on a repeated field and on an entry outside a group" {
  valid "$BATS_TEST_TMPDIR/q.md"
  sed 's/^- Key: adr:api-style$/&\
- Key: adr:other/' "$BATS_TEST_TMPDIR/q.md" > "$BATS_TEST_TMPDIR/r.md"
  run sh "$S" --check "$BATS_TEST_TMPDIR/r.md"
  [ "$status" -eq 1 ]
  assert_output_contains "adr-4: field Key repeats"
  { cat "$BATS_TEST_TMPDIR/q.md"; entry adr-5 "Late" open adr:late; } > "$BATS_TEST_TMPDIR/r.md"
  run sh "$S" --check "$BATS_TEST_TMPDIR/r.md"
  [ "$status" -eq 1 ]
  assert_output_contains "adr-5: entry outside a group section"
}

@test "--check fails on a resolved entry without a Resolved row" {
  valid "$BATS_TEST_TMPDIR/q.md"
  grep -v '^| adr-2 |' "$BATS_TEST_TMPDIR/q.md" > "$BATS_TEST_TMPDIR/r.md"
  run sh "$S" --check "$BATS_TEST_TMPDIR/r.md"
  [ "$status" -eq 1 ]
  assert_output_contains "adr-2: dismissed but no row in Resolved"
}

@test "a file with CRLF line ends lists and checks like LF" {
  valid "$BATS_TEST_TMPDIR/q.md"
  awk '{ printf "%s\r\n", $0 }' "$BATS_TEST_TMPDIR/q.md" > "$BATS_TEST_TMPDIR/r.md"
  run sh "$S" "$BATS_TEST_TMPDIR/q.md"
  want=$output
  run sh "$S" "$BATS_TEST_TMPDIR/r.md"
  [ "$status" -eq 0 ]
  [ "$output" = "$want" ]
  run sh "$S" --check "$BATS_TEST_TMPDIR/r.md"
  [ "$status" -eq 0 ]
  [ "$output" = "summary${TAB}ok" ]
}

tens() { # file resolved-row-id
  {
    printf '# Open questions\n\n| Group | Open | Answered | Dismissed |\n|---|---|---|---|\n| Decisions | 1 | 1 | 0 |\n\n## Decisions\n\n'
    entry adr-1 "PostgreSQL for persistence" open adr:persistence
    entry adr-10 "REST API" answered adr:api-style
    printf '## Resolved\n\n| Id | Result | Date |\n|---|---|---|\n| %s | docs/adr/0010-rest.md | 2026-11-30 |\n' "$2"
  } > "$1"
}

@test "ids match exactly: adr-1 and adr-10 are different entries" {
  tens "$BATS_TEST_TMPDIR/q.md" adr-10
  run sh "$S" "$BATS_TEST_TMPDIR/q.md"
  [ "${lines[0]}" = "adr-1${TAB}open${TAB}adr:persistence${TAB}PostgreSQL for persistence" ]
  [ "${lines[1]}" = "adr-10${TAB}answered${TAB}adr:api-style${TAB}REST API" ]
  run sh "$S" --check "$BATS_TEST_TMPDIR/q.md"
  [ "$status" -eq 0 ]
  tens "$BATS_TEST_TMPDIR/r.md" adr-1
  run sh "$S" --check "$BATS_TEST_TMPDIR/r.md"
  [ "$status" -eq 1 ]
  assert_output_contains "adr-10: answered but no row in Resolved"
  assert_output_contains "Resolved row adr-1: entry is still open"
}

@test "--check fails on a Resolved row that matches no entry and names its line" {
  valid "$BATS_TEST_TMPDIR/q.md"
  printf '| adr-9 | grown, not decided | 2026-11-30 |\n' >> "$BATS_TEST_TMPDIR/q.md"
  n=$(grep -n '^| adr-9 |' "$BATS_TEST_TMPDIR/q.md" | cut -d: -f1)
  run sh "$S" --check "$BATS_TEST_TMPDIR/q.md"
  [ "$status" -eq 1 ]
  assert_output_contains "error${TAB}${n}${TAB}Resolved row adr-9 matches no entry"
  [ "${lines[${#lines[@]}-1]}" = "summary${TAB}errors=1" ]
}

@test "--check fails on a Resolved row whose entry is still open and names its line" {
  valid "$BATS_TEST_TMPDIR/q.md"
  printf '| adr-4 | docs/adr/0004-rest.md | 2026-11-30 |\n' >> "$BATS_TEST_TMPDIR/q.md"
  n=$(grep -n '^| adr-4 |' "$BATS_TEST_TMPDIR/q.md" | cut -d: -f1)
  run sh "$S" --check "$BATS_TEST_TMPDIR/q.md"
  [ "$status" -eq 1 ]
  assert_output_contains "error${TAB}${n}${TAB}Resolved row adr-4: entry is still open"
  [ "${lines[${#lines[@]}-1]}" = "summary${TAB}errors=1" ]
}

doc_entry() { # id title status key evidence becomes
  printf '### %s · %s\n\n`%s`\n\n- Key: %s\n- Evidence: %s\n- Ask: What should this say?\n- Becomes: %s\n\n' "$1" "$2" "$3" "$4" "$5" "$6"
}

five_groups() { # file
  {
    printf -- '---\ngenerated_by: groma\nupdated: 2026-11-30\n---\n\n# Open questions\n\nExplanation.\n\n'
    printf '| Group | Open | Answered | Dismissed |\n|---|---|---|---|\n'
    printf '| Decisions | 1 | 0 | 0 |\n| Vision | 1 | 0 | 1 |\n| Concept | 1 | 0 | 0 |\n| Glossary | 0 | 1 | 0 |\n| Architecture | 1 | 0 | 0 |\n\n'
    printf '## Decisions\n\n'
    entry adr-1 "PostgreSQL for persistence" open adr:persistence
    printf '## Vision\n\n'
    doc_entry vision-1 "Goals" open vision:goals none "docs/vision.md › Goals"
    doc_entry vision-2 "Non-goals" dismissed vision:non-goals none "docs/vision.md › Non-goals"
    printf '## Concept\n\n'
    doc_entry concept-1 "Solution strategy" open concept:strategy README.md:1 "docs/concept.md › Solution strategy"
    printf '## Glossary\n\n'
    doc_entry glossary-1 "Item vs. Product" answered glossary:item-vs-product "src/models/item.ts, src/models/product.ts" "docs/glossary.md › Item, Product"
    printf '## Architecture\n\n'
    doc_entry architecture-1 "Billing boundary" open architecture:billing src/billing/index.ts "docs/architecture.md › Building blocks"
    printf '## Resolved\n\n| Id | Result | Date |\n|---|---|---|\n| vision-2 | no non-goals yet | 2026-11-30 |\n| glossary-1 | docs/glossary.md › Item, Product | 2026-11-30 |\n'
  } > "$1"
}

@test "doc groups list, count and check like decisions" {
  five_groups "$BATS_TEST_TMPDIR/q.md"
  run sh "$S" "$BATS_TEST_TMPDIR/q.md"
  [ "$status" -eq 0 ]
  [ "${#lines[@]}" -eq 6 ]
  [ "${lines[1]}" = "vision-1${TAB}open${TAB}vision:goals${TAB}Goals" ]
  [ "${lines[4]}" = "glossary-1${TAB}answered${TAB}glossary:item-vs-product${TAB}Item vs. Product" ]
  run sh "$S" --counts "$BATS_TEST_TMPDIR/q.md"
  [ "$output" = "$(printf 'Decisions\t1\t0\t0\nVision\t1\t0\t1\nConcept\t1\t0\t0\nGlossary\t0\t1\t0\nArchitecture\t1\t0\t0')" ]
  run sh "$S" --check "$BATS_TEST_TMPDIR/q.md"
  [ "$status" -eq 0 ]
  [ "$output" = "summary${TAB}ok" ]
}

@test "--check flags a key repeated across groups" {
  five_groups "$BATS_TEST_TMPDIR/q.md"
  sed 's/^- Key: architecture:billing$/- Key: concept:strategy/' "$BATS_TEST_TMPDIR/q.md" > "$BATS_TEST_TMPDIR/r.md"
  run sh "$S" --check "$BATS_TEST_TMPDIR/r.md"
  [ "$status" -eq 1 ]
  assert_output_contains "key concept:strategy repeats: concept-1, architecture-1"
}
