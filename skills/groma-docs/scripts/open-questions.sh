#!/bin/sh
# List, count and check the entries of docs/_groma/open-questions.md. Read-only.
#
# Usage: open-questions.sh [--counts | --check] <file>
#
# The format is references/open-questions.md (next to this script's folder).
# Output, tab-separated:
#   (default)  <id><TAB><status><TAB><key><TAB><title>      one line per entry
#   --counts   <group><TAB><open><TAB><answered><TAB><dismissed>   per group, from the entries
#   --check    error<TAB><line><TAB><message>   per problem: an id or key that
#              repeats, an unknown or missing status, a missing field, a counts
#              row that disagrees with the entries or is missing, a resolved
#              entry without a Resolved row, a Resolved row whose id matches
#              no entry or whose entry is still open; then
#              summary<TAB>ok or summary<TAB>errors=<n>
# A missing file prints nothing and exits 0. Exit 1 when --check finds a
# problem, 2 on a usage error.
set -eu

MODE=list
case "${1:-}" in
  --counts) MODE=counts; shift ;;
  --check) MODE=check; shift ;;
  -*) sed -n '4p' "$0" | sed 's/^# //' >&2; exit 2 ;;
esac
[ $# -eq 1 ] || { sed -n '4p' "$0" | sed 's/^# //' >&2; exit 2; }
[ -f "$1" ] || exit 0

LC_ALL=C awk -v mode="$MODE" '
function trim(t) { sub(/^[ \t]+/, "", t); sub(/[ \t\r]+$/, "", t); return t }
function bad(line, msg) { if (mode == "check") printf "error\t%d\t%s\n", line, msg; errs++ }
function close_entry(   i) {
  if (id == "") return
  if (st == "") bad(hline, id ": status missing")
  for (i = 1; i <= 4; i++) if (!(F[i] in got)) bad(hline, id ": field " F[i] " missing")
  if (mode == "list") printf "%s\t%s\t%s\t%s\n", id, st, key, title
  status_of[id] = st
  if (st == "answered" || st == "dismissed") { need[id] = st; need_line[id] = hline }
  id = ""
}
BEGIN {
  F[1] = "Key"; F[2] = "Evidence"; F[3] = "Ask"; F[4] = "Becomes"
  for (i = 1; i <= 4; i++) FI[F[i]] = i
  KNOWN["open"] = 1; KNOWN["answered"] = 1; KNOWN["dismissed"] = 1
}
{ line = trim($0) }
NR == 1 && line == "---" { fm = 1; next }
fm { if (line == "---") fm = 0; next }
/^(```|~~~)/ { fence = !fence; next }
fence { next }
/^## / {
  close_entry(); h2 = 1; group = trim(substr(line, 4)); inres = (group == "Resolved")
  if (inres) group = ""
  else if (!(group in seen_group)) { seen_group[group] = 1; groups[++ng] = group }
  next
}
/^### / {
  close_entry()
  h = substr(line, 5); sep = index(h, " \302\267 ")
  if (sep) { id = trim(substr(h, 1, sep - 1)); title = trim(substr(h, sep + 4)) }
  else { id = trim(h); title = ""; bad(NR, "heading needs \"<id> \302\267 <title>\"") }
  hline = NR; st = ""; key = ""; last = 0
  for (i = 1; i <= 4; i++) delete got[F[i]]
  if (id !~ /^[a-z]+-[1-9][0-9]*$/) bad(NR, "id " id " is not <prefix>-<n>")
  if (group == "") bad(NR, id ": entry outside a group section")
  if (id in id_line) bad(NR, "id " id " repeats (line " id_line[id] ")")
  else id_line[id] = NR
  next
}
id != "" && line ~ /^`[^`]*`$/ && st == "" {
  st = substr(line, 2, length(line) - 2)
  if (st in KNOWN) cnt[group, st]++
  else bad(NR, id ": unknown status " st)
  next
}
id != "" && line ~ /^- [A-Za-z]+:/ {
  f = substr(line, 3); f = substr(f, 1, index(f, ":") - 1)
  if (!(f in FI)) next
  if (f in got) bad(NR, id ": field " f " repeats")
  got[f] = 1; v = trim(substr(line, length(f) + 4))
  if (v == "") { bad(NR, id ": field " f " empty"); last = FI[f]; next }
  if (FI[f] < last) bad(NR, id ": field " f " out of order")
  last = FI[f]
  if (f == "Key") {
    key = v
    if (v !~ /^[a-z]+:[a-z0-9]+(-[a-z0-9]+)*$/) bad(NR, id ": key \"" v "\" is not <prefix>:<kebab-name>")
    if (v in key_id) bad(NR, "key " v " repeats: " key_id[v] ", " id)
    else key_id[v] = id
  }
  next
}
inres && line ~ /^\|/ {
  split(line, c, "|"); r = trim(c[2])
  if (r == "Id" || r ~ /^[-: ]*$/) next
  resolved[r] = 1; res_line[r] = NR
  next
}
!h2 && line ~ /^\|/ {
  split(line, c, "|")
  g = trim(c[2])
  if (g == "Group" || g ~ /^[-: ]*$/) next
  row[g] = trim(c[3]) "/" trim(c[4]) "/" trim(c[5]); row_line[g] = NR
  next
}
END {
  close_entry()
  for (i = 1; i <= ng; i++) {
    g = groups[i]
    want = (cnt[g, "open"] + 0) "/" (cnt[g, "answered"] + 0) "/" (cnt[g, "dismissed"] + 0)
    if (mode == "counts") { gsub("/", "\t", want); printf "%s\t%s\n", g, want; continue }
    if (!(g in row)) bad(1, "counts table has no row for " g)
    else if (row[g] != want) bad(row_line[g], "counts for " g " are " row[g] ", entries give " want)
  }
  if (mode == "check") {
    for (r in need) if (!(r in resolved)) bad(need_line[r], r ": " need[r] " but no row in Resolved")
    for (r in resolved) {
      if (!(r in id_line)) bad(res_line[r], "Resolved row " r " matches no entry")
      else if (status_of[r] == "open") bad(res_line[r], "Resolved row " r ": entry is still open")
    }
    for (g in row) if (!(g in seen_group)) bad(row_line[g], "counts row " g " has no section")
    if (errs) { printf "summary\terrors=%d\n", errs; exit 1 }
    print "summary\tok"
  }
}' "$1"
