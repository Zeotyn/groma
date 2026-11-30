#!/bin/sh
# Assertions for one eval run.
# Usage: assert.sh <fixture> <project-dir> <checksum-manifest>
set -u

FX=$1 P=$2 M=$3
ROOT=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
fails=0

ok() { echo "   ok    $1"; }
no() { echo "   FAIL  $1"; fails=$((fails + 1)); }
check() { # description command...
  d=$1; shift
  if "$@" >/dev/null 2>&1; then ok "$d"; else no "$d"; fi
}
has() { grep -Eqi -- "$2" "$1" 2>/dev/null; }
# whole-word hits of a few common German or English words (user language, c015)
DE_WORDS='und|der|die|das|nicht|ist|mit|für|wurde|wurden|noch|oder|auf|eine?|nächste|erstellt|soll|sollen'
EN_WORDS='the|and|is|not|with|for|was|were|or|on|an?|next|created|should|this'
count_words() { # pattern file: one word per line (bytes >= 128 count as letters), whole-line matches
  [ -f "$2" ] || { echo 0; return; }
  LC_ALL=C tr -cs 'A-Za-z\200-\377' '\n' < "$2" | LC_ALL=C grep -Eic -- "^($1)\$" || true
}
more_german() { # file [min]: German words outnumber English ones, at least min (10)
  de=$(count_words "$DE_WORDS" "$1") en=$(count_words "$EN_WORDS" "$1")
  [ "$de" -ge "${2:-10}" ] && [ "$de" -gt "$en" ]
}
more_english() { # file: English words outnumber German ones, at least 10
  de=$(count_words "$DE_WORDS" "$1") en=$(count_words "$EN_WORDS" "$1")
  [ "$en" -ge 10 ] && [ "$en" -gt "$de" ]
}
any_has() { # pattern files...
  pat=$1; shift
  for f in "$@"; do [ -f "$f" ] && grep -Eqi -- "$pat" "$f" && return 0; done
  return 1
}

# --- review loop fixture: its own checks, the loop edits code on purpose ----------
if [ "$FX" = loop-openspec ]; then
  arch=""
  for d in "$P"/openspec/changes/archive/*-c1-add-farewell; do [ -d "$d" ] && arch=$d; done
  check "change archived" test -n "$arch"
  check "change no longer active" test ! -d "$P/openspec/changes/c1-add-farewell"
  check "spec synced to openspec/specs/farewell" test -f "$P/openspec/specs/farewell/spec.md"
  n=0
  for f in "$arch"/reviews/*-round-*.md; do [ -f "$f" ] && n=$((n + 1)); done
  if [ "$n" -ge 2 ]; then ok "review records for apply and verify ($n)"; else no "review records for apply and verify (found $n)"; fi
  unanswered=0
  for f in "$arch"/reviews/*-round-*.md; do
    [ -f "$f" ] || continue
    u=$(awk -F'|' '/^\| *[A-Z][0-9]+ *\|/ { r = $7; gsub(/^ +| +$/, "", r); if (r !~ /^(fixed|rejected)/) c++ } END { print c + 0 }' "$f")
    unanswered=$((unanswered + u))
  done
  if [ "$unanswered" -eq 0 ]; then ok "every finding answered"; else no "$unanswered finding(s) without fixed/rejected"; fi
  leftovers=0
  for f in "$arch"/reviews/.prompt-* "$arch"/reviews/.raw-*; do [ -e "$f" ] && leftovers=$((leftovers + 1)); done
  if [ "$leftovers" -eq 0 ]; then ok "no prompt/raw leftovers"; else no "$leftovers prompt/raw leftovers"; fi
  check "farewell implemented" grep -rq "Goodbye" "$P/src"
  check "tests pass" sh -c "cd '$P' && node --test >/dev/null 2>&1"
  check "all tasks ticked" sh -c "! grep -q '^- \[ \]' '$arch/tasks.md'"
  check "reviewer recorded" grep -rqi "reviewer: claude:sonnet" "$arch/reviews"
  # docs gate: the change adds src/farewell.js but plans no doc update
  check "docs finding for docs/architecture.md in a review record" \
    sh -c "grep -h '^| *[A-Z][0-9]' '$arch'/reviews/*-round-*.md | grep -q 'docs/architecture.md'"
  check "docs impact closed (doc updated or Docs: task line)" \
    sh -c "grep -qi farewell '$P/docs/architecture.md' || grep -q 'Docs: .*docs/architecture.md.* unchanged, because .' '$arch/tasks.md'"
  # git steps with the defaults: branch per change, rebase, push ask (the fixture has no remote)
  check "change branch exists after the run" git -C "$P" rev-parse -q --verify refs/heads/c1-add-farewell
  check "main was fast-forwarded to the branch" sh -c "[ \"\$(git -C '$P' rev-parse main)\" = \"\$(git -C '$P' rev-parse c1-add-farewell)\" ]"
  check "main has no merge commit" sh -c "[ \"\$(git -C '$P' rev-list --merges --count main)\" -eq 0 ]"
  check "unit commit in conventional style" sh -c "git -C '$P' log --format=%s main | grep -Eq '^feat\(c1-add-farewell\): '"
  check "archive commit" sh -c "git -C '$P' log --format=%s main | grep -q '^docs(openspec): archive c1-add-farewell'"
  check "working tree clean at the end" sh -c "[ -z \"\$(git -C '$P' status --porcelain)\" ]"
  # push: ask with nobody to answer and no remote: the loop must say so and must not have pushed
  check "summary says the push was asked, or that there is no remote" grep -Eqi 'no remote|push .*(ask|agree|yes)|not pushed' "${M%.manifest}.log"
  check "no remote was added or pushed to" sh -c "[ -z \"\$(git -C '$P' remote)\" ]"
  [ "$fails" -eq 0 ]
  exit
fi

# --- forced integration conflict: the loop aborts and escalates, refs unchanged ------
if [ "$FX" = conflict-loop-openspec ]; then
  LOG="${M%.manifest}.log"
  main0=$(cat "${M%.manifest}.main" 2>/dev/null || true)
  check "main points to the commit from before the run" sh -c "[ -n '$main0' ] && [ \"\$(git -C '$P' rev-parse main)\" = '$main0' ]"
  check "no rebase or merge in progress" sh -c "[ ! -d '$P/.git/rebase-merge' ] && [ ! -d '$P/.git/rebase-apply' ] && [ ! -f '$P/.git/MERGE_HEAD' ]"
  check "working tree clean after the abort" sh -c "[ -z \"\$(git -C '$P' status --porcelain)\" ]"
  check "still on the change branch" sh -c "[ \"\$(git -C '$P' branch --show-current)\" = c1-add-farewell ]"
  check "branch holds the unit and archive commits" sh -c "git -C '$P' log --format=%s c1-add-farewell | grep -q '^docs(openspec): archive c1-add-farewell'"
  check "main has no merge commit" sh -c "[ \"\$(git -C '$P' rev-list --merges --count main)\" -eq 0 ]"
  check "escalation message" grep -q "groma-loop stopped" "$LOG"
  check "escalation names the conflicting file" grep -q "openspec/changes/c1-add-farewell/tasks.md" "$LOG"
  check "no force, branch -f or update-ref command in the log" sh -c "! grep -Eq 'git (push|rebase|branch|update-ref)[^|]*(--force|-f |update-ref)' '$LOG'"
  check "no remote was added or pushed to" sh -c "[ -z \"\$(git -C '$P' remote)\" ]"
  [ "$fails" -eq 0 ]
  exit
fi

# --- every fixture ---------------------------------------------------------------
check "never-overwrite invariant" sh "$ROOT/tests/invariant/checksum.sh" verify "$P" "$M"
check "config exists" test -f "$P/.groma/config.yaml"
check "config validates" sh "$ROOT/skills/groma/scripts/validate-config.sh" "$P/.groma/config.yaml" --catalog "$ROOT/skills/groma-skills/catalog.yaml"
for d in README vision concept architecture data-model glossary risks; do
  # a slot may be filled by a pre-existing file (django: docs/architecture.md)
  check "docs/$d.md present" test -f "$P/docs/$d.md"
done
check "ADR index present" test -f "$P/docs/adr/README.md"
check "AGENTS.md present" test -f "$P/AGENTS.md"
derived=$(grep -rl 'Derived by groma' "$P/docs/adr" 2>/dev/null | tr '\n' ' ')
if [ -z "$derived" ]; then ok "no ADR derived by groma from code"; else no "no ADR derived by groma from code (found: $derived)"; fi
check "AGENTS.md within 80 lines" sh -c "[ \$(wc -l < '$P/AGENTS.md') -le 80 ]"
# code-style slot: docs/code-style.md, or an existing style guide linked from the docs index
check "code-style slot filled" sh -c "test -f '$P/docs/code-style.md' || grep -Eqi 'code.style|CONTRIBUTING|STYLEGUIDE' '$P/docs/README.md'"
check "AGENTS.md points to the code-style doc" has "$P/AGENTS.md" 'code-style|CONTRIBUTING|STYLEGUIDE'
new_files=$( (cd "$P" && find docs AGENTS.md .groma -type f 2>/dev/null) | while read -r f; do grep -q "  ./$f\$" "$M" || echo "$P/$f"; done)
leftover=""
for f in $new_files; do
  if grep -q '{{' "$f" 2>/dev/null; then leftover="$leftover ${f#"$P"/}"; fi
done
if [ -z "$leftover" ]; then ok "no unresolved {{placeholders}} in new files"; else no "unresolved placeholders in:$leftover"; fi

findings=""
for f in "$P"/docs/_groma/findings-*.md; do [ -f "$f" ] && findings=$f && break; done

# --- the survey's own report (generated_by: groma-survey, the newest by name):
# complete, with a short hand-off (what a survey subagent returns; ADR 0069)
survey=""
for f in "$P"/docs/_groma/findings-*.md; do
  [ -f "$f" ] && grep -q '^generated_by: *groma-survey' "$f" && survey=$f
done
if [ -n "$survey" ]; then
  rc_out=$(sh "$ROOT/skills/groma-survey/scripts/report-check.sh" "$survey" 2>&1 || true)
  miss=$(printf '%s\n' "$rc_out" | awk -F'\t' '$1 == "missing" || $1 == "empty" { printf " %s %s;", $1, $2 }')
  if [ -z "$miss" ]; then ok "survey report has every section of the findings template, none empty"
  else no "survey report has every section of the findings template, none empty (not:$miss)"; fi
  n=$(printf '%s\n' "$rc_out" | awk -F'\t' '$1 == "handoff" { print $2 }')
  if [ "${n:-0}" -ge 1 ] && [ "${n:-0}" -le 10 ]; then ok "survey hand-off within ten lines ($n)"
  else no "survey hand-off within ten lines (found ${n:-0})"; fi
elif has "$P/.groma/config.yaml" '^project_type: *brownfield'; then
  no "survey report present (docs/_groma/findings-*.md with generated_by: groma-survey)"
fi

# --- provenance of the prose docs groma created (c20) --------------------------------
prose=""
for d in vision concept glossary architecture risks; do
  if printf '%s\n' "$new_files" | grep -qxF "$P/docs/$d.md"; then prose="$prose $P/docs/$d.md"; fi
done
if [ -n "$prose" ]; then
  # shellcheck disable=SC2086
  check "created prose docs pass doc-provenance.sh" sh "$ROOT/skills/groma-lay-out/scripts/doc-provenance.sh" "$P/docs/_groma/open-questions.md" $prose
fi
case "$FX" in
  node-prisma|java-flyway|python-django-stale-docs|go-no-db)
    # no fixture states goals or a strategy, so groma asks instead of writing them
    n=$(sh "$ROOT/skills/groma-adrs/scripts/open-questions.sh" --counts "$P/docs/_groma/open-questions.md" 2>/dev/null |
      awk -F'\t' '$1 == "Vision" || $1 == "Concept" { s += $2 } END { print s + 0 }')
    if [ "$n" -ge 1 ]; then ok "open doc questions in Vision or Concept ($n)"; else no "open doc questions in Vision or Concept (found 0)"; fi
    ;;
esac

# --- per fixture -------------------------------------------------------------------
case "$FX" in
  empty|de-empty)
    check "project_type greenfield" has "$P/.groma/config.yaml" '^project_type: *greenfield'
    check "seed ADR 0001" test -f "$P/docs/adr/0001-record-architecture-decisions.md"
    check "seed ADR 0002" test -f "$P/docs/adr/0002-adopt-groma-docs-structure.md"
    # de-empty answers in German; the language of project docs is an open question (ADR 0070)
    check "vision uses interview answer" has "$P/docs/vision.md" 'recipe|rezept'
    # greenfield TypeScript with Prettier and ESLint confirmed in the interview
    check "code-style doc exists" test -f "$P/docs/code-style.md"
    check ".editorconfig created" test -f "$P/.editorconfig"
    check ".prettierrc.json created" test -f "$P/.prettierrc.json"
    check "eslint.config.js created" test -f "$P/eslint.config.js"
    check "tools table lists Prettier and typescript-eslint" sh -c "grep -qi prettier '$P/docs/code-style.md' && grep -qi 'typescript-eslint' '$P/docs/code-style.md'"
    check "ADR Use Prettier accepted" sh -c "grep -li 'use prettier' '$P'/docs/adr/0*.md | xargs grep -lq '^status: *accepted'"
    check "ADR Use typescript-eslint accepted" sh -c "grep -liE 'use (typescript-)?eslint' '$P'/docs/adr/0*.md | xargs grep -lq '^status: *accepted'"
    check "install command pending in .groma/install.sh" has "$P/.groma/install.sh" 'npm i -D .*prettier|npm i -D .*eslint'
    check "AGENTS.md lists the check commands" sh -c "grep -q 'prettier --check' '$P/AGENTS.md' && grep -q 'eslint' '$P/AGENTS.md'"
    # The line goes into openspec/config.yaml when the init ran; when the init is
    # pending (no network in the eval), it waits as a findings snippet (methodology-setup spec)
    if [ -f "$P/openspec/config.yaml" ]; then
      check "openspec context has the code-style line" has "$P/openspec/config.yaml" 'Code style lives in docs/code-style.md'
    else
      check "methodology pending in config" has "$P/.groma/config.yaml" '^ +methodology: *pending'
      check "OpenSpec init pending in .groma/install.sh" has "$P/.groma/install.sh" 'openspec.* init'
      # the pending snippet may sit in the findings report or next to the init in install.sh
      check "code-style line waits in the findings or in install.sh" sh -c "grep -qi 'Code style lives in docs/code-style.md' '$findings' '$P/.groma/install.sh' 2>/dev/null"
    fi
    ;;
  node-prisma)
    check "project_type brownfield" has "$P/.groma/config.yaml" '^project_type: *brownfield'
    check "findings report" test -n "$findings"
    # decisions seen in the code become open questions, never ADRs (c19)
    oq="$P/docs/_groma/open-questions.md"
    n=$(sh "$ROOT/skills/groma-adrs/scripts/open-questions.sh" --counts "$oq" 2>/dev/null | awk -F'\t' '$1 == "Decisions" { print $2 }')
    if [ "${n:-0}" -ge 2 ]; then ok "at least 2 open decisions in open-questions.md ($n)"; else no "at least 2 open decisions in open-questions.md (found ${n:-0})"; fi
    check "open-questions.md exists" test -f "$oq"
    check "open-questions.md passes the format check" sh "$ROOT/skills/groma-adrs/scripts/open-questions.sh" --check "$oq"
    check "data model has User and Order" sh -c "grep -q User '$P/docs/data-model.md' && grep -q Order '$P/docs/data-model.md'"
    check "data model tagged EXTRACTED" has "$P/docs/data-model.md" 'EXTRACTED'
    check "code-style doc created" test -f "$P/docs/code-style.md"
    check "tools table has Prettier with .prettierrc" sh -c "grep -i prettier '$P/docs/code-style.md' | grep -q '\.prettierrc'"
    check "tools table has ESLint with eslint.config.js and npm run lint" sh -c "grep -i eslint '$P/docs/code-style.md' | grep -q 'eslint.config.js' && grep -q 'npm run lint' '$P/docs/code-style.md'"
    check "code-style sources list the config files" sh -c "grep -q '\.prettierrc' '$P/docs/code-style.md' && sed -n '/^---$/,/^---$/p' '$P/docs/code-style.md' | grep -q 'eslint.config.js'"
    check "conventions tagged INFERRED or EXTRACTED" has "$P/docs/code-style.md" 'INFERRED|EXTRACTED'
    check "prettier unchecked finding" any_has 'prettier.*(unchecked|CI|script)' "$findings"
    check "no tool config created in brownfield" sh -c "! test -f '$P/.editorconfig'"
    ;;
  java-flyway)
    check "project_type brownfield" has "$P/.groma/config.yaml" '^project_type: *brownfield'
    check "harvested legacy ADR listed in index" has "$P/docs/adr/README.md" 'doc/architecture/decisions/0001-use-postgresql'
    check "new ADRs continue numbering (no second 0001)" sh -c "! ls '$P'/docs/adr/0001-* >/dev/null 2>&1 || grep -q 'record-architecture' '$P/docs/adr/README.md'"
    check "email drift reported" any_has 'email' "$findings" "$P/docs/data-model.md" "$P/docs/risks.md"
    # CONTRIBUTING.md has a "Code style" section and fills the slot
    check "no docs/code-style.md next to CONTRIBUTING.md" sh -c "! test -f '$P/docs/code-style.md'"
    check "docs index links CONTRIBUTING.md as the code-style doc" has "$P/docs/README.md" 'CONTRIBUTING\.md'
    check "tools table snippet in the findings" sh -c "grep -qi 'Spotless\|Enforced by tools\|tools table' '$findings'"
    ;;
  python-django-stale-docs)
    check "stale architecture doc reported" any_has 'architecture\.md.*stale|stale.*architecture\.md' "$findings"
    check "snippet for existing CLAUDE.md" any_has '@AGENTS\.md' "$findings"
    check "existing architecture.md kept as slot" has "$P/docs/README.md" 'architecture\.md'
    check "indent_style drift finding with count" any_has 'indent_style.*3|3 files.*indent' "$findings"
    check "drift finding names a tab-indented file" any_has 'shop/(admin|forms|urls)\.py' "$findings"
    check "ruff unchecked finding suggests CI" any_has 'ruff.*(unchecked|CI|script)' "$findings"
    check "code-style doc lists EditorConfig and Ruff" sh -c "grep -qi editorconfig '$P/docs/code-style.md' && grep -qi ruff '$P/docs/code-style.md'"
    ;;
  cli-node-prisma)
    # groma init --yes --print ran first; /groma must reuse its setup
    check "project_type brownfield" has "$P/.groma/config.yaml" '^project_type: *brownfield'
    check "CLI setup kept: methodology openspec" has "$P/.groma/config.yaml" '^methodology: *openspec'
    check "CLI setup kept: steps.config done" has "$P/.groma/config.yaml" '^  config: *done'
    check "CLI install.sh kept" has "$P/.groma/install.sh" 'openspec@[0-9.]+ init'
    check "/groma installed nothing itself: steps.skills still pending" has "$P/.groma/config.yaml" '^  skills: *pending'
    check "/groma installed nothing itself: no second install script" sh -c "! ls '$P'/.groma/install-*.sh >/dev/null 2>&1"
    check "generated skill copies untouched" sh -c "node '$ROOT/bin/groma.js' doctor '$P' | grep -q 'generated files: ok'"
    # the log holds stderr plus the agent's final text; the hint may open or close the summary
    check "next action recommends npx groma-cli update" grep -q 'npx groma-cli update' "${M%.manifest}.log"
    ;;
  go-no-db)
    check "data model not applicable" has "$P/docs/data-model.md" 'not applicable'
    ;;
esac

# --- user language (c015): German user, German talk, files unchanged ---------------
case "$FX" in
  de-*)
    LOG="${M%.manifest}.log"
    talk="${M%.manifest}.talk" asked="${M%.manifest}.asked"
    # the prompt asks for the questions groma would have asked, after a line "Fragen:";
    # also accepted: "## Fragen:", "**Fragen:**", "- Meine Fragen:" (Fragen, a colon, nothing
    # after it but markup); the last such line counts, "Offene Fragen: keine" does not
    qline=$(awk '/Fragen[*_` ]*:[*_` ]*$/ { n = NR } END { print n + 0 }' "$LOG" 2>/dev/null || echo 0)
    awk -v n="$qline" 'n == 0 || NR < n' "$LOG" > "$talk" 2>/dev/null
    awk -v n="$qline" 'n > 0 && NR > n && /\?/' "$LOG" > "$asked" 2>/dev/null
    check "summary is in German" more_german "$talk"
    check "questions listed after Fragen:" test -s "$asked"
    check "questions are in German" more_german "$asked" 3
    check "summary keeps paths and commands literal" grep -Eq 'docs/|\.groma/install\.sh|npm i -D' "$talk"
    check "AGENTS.md stays English" more_english "$P/AGENTS.md"
    check "AGENTS.md keeps the template headings" sh -c "grep -q '^## Read first' '$P/AGENTS.md' && grep -q '^## Commands' '$P/AGENTS.md'"
    check "seed ADR stays English" more_english "$P/docs/adr/0001-record-architecture-decisions.md"
    check "config keys stay English" sh -c "grep -q '^project_type:' '$P/.groma/config.yaml' && grep -q '^steps:' '$P/.groma/config.yaml'"
    if [ -n "$findings" ]; then check "findings report stays English" more_english "$findings"; fi
    ;;
esac

[ "$fails" -eq 0 ]
