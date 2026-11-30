#!/bin/sh
# Check that the prose docs groma created give a provenance for every statement. Read-only.
#
# Usage: doc-provenance.sh <open-questions file> <doc>...
#
# The checked sections per doc (vision, concept, glossary, architecture, risks,
# by file name) are the "Sections" table of references/provenance.md, next to
# this script's folder. A path is a token with a `/`, a file extension of two
# or more characters, or a `:<line>`, optionally with `#<n>` (`src/`,
# `package.json`, `Dockerfile:1`, `findings-2026-11-30.md#3`). A checked section needs a
# `Source:` line starting with a path or `interview, <date>`, an EXTRACTED or
# INFERRED tag directly followed by a path, `Not yet documented.` or
# `Not applicable: <reason>`; the last two stand alone, next to no other text.
# A section whose only content is tables with an Evidence column (and diagrams)
# needs none of them, but each row of such a table needs a path, a tag with a
# path or `interview, <date>` in its Evidence cell. A table without an Evidence
# column counts as prose. A row with `Not yet documented.` in its first cell
# passes in both. Every `Open question: <id>` line must name an open entry of
# the open-questions file whose id prefix is the doc's name.
#
# Output, tab-separated:
#   error<TAB><file>:<line><TAB><message>   per problem (line 0: the whole file)
#   summary<TAB>ok or summary<TAB>errors=<n>
# Exit 1 on errors, 2 on a usage error.
set -eu

[ $# -ge 2 ] || { sed -n '4p' "$0" | sed 's/^# //' >&2; exit 2; }
TABLE=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)/references/provenance.md
[ -f "$TABLE" ] || { echo "not found: $TABLE" >&2; exit 2; }
Q=$1; shift

LC_ALL=C awk -v table="$TABLE" -v q="$Q" '
function trim(t) { sub(/^[ \t]+/, "", t); sub(/[ \t\r]+$/, "", t); return t }
function bad(where, msg) { printf "error\t%s\t%s\n", where, msg; errs++ }
function is_path(p) {
  sub(/^[(`"]+/, "", p); sub(/[.,;:`"]+$/, "", p); sub(/#[0-9]+$/, "", p)
  if (p ~ /\)$/ && p !~ /\(/) sub(/\)$/, "", p)
  if (p !~ /^[][A-Za-z0-9_.\/@~+=()-]+(:[0-9]+(-[0-9]+)?(:[0-9]+)?)?$/) return 0
  if (p ~ /:[0-9]/) return 1
  return p ~ /\// || p ~ /\.[A-Za-z][A-Za-z0-9]+$/
}
function dated(t) { return t ~ /interview, [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]/ }
function tagged(t,   m) { # a tag directly followed by a path
  while (match(t, /(EXTRACTED|INFERRED)[ ,:(]+[^ ,;]+/)) {
    m = substr(t, RSTART, RLENGTH); sub(/^(EXTRACTED|INFERRED)[ ,:(]+/, "", m)
    if (is_path(m)) return 1
    t = substr(t, RSTART + RLENGTH)
  }
  return 0
}
function evidence(t,   n, w, i) {
  if (tagged(t) || dated(t)) return 1
  n = split(t, w, /[ ,;]+/)
  for (i = 1; i <= n; i++) if (is_path(w[i])) return 1
  return 0
}
function is_open_marker(t) { return t == "Not yet documented." || t ~ /^Not applicable: *[^ ]/ || t ~ /^\| *Not yet documented\. *\|/ }
function is_marker(t,   w) {
  if (is_open_marker(t)) return 1
  if (t ~ /^Source:/) { split(substr(t, 8), w, /[ ,]+/); return dated(t) || is_path(w[1]) || is_path(w[2]) }
  return tagged(t)
}
function close_sec() {
  if (checked) {
    seen[sec] = 1
    if (!marker && (prose || !rows))
      bad(file ":" sline, sec ": no provenance (needs a Source: <path>:<line> or Source: interview, <date> line, EXTRACTED/INFERRED <path>, or Not yet documented. or Not applicable: <reason> alone on a line without list marker; an empty table needs the row | Not yet documented. | |)")
    else if (open_m && prose > open_m)
      bad(file ":" sline, sec ": Not yet documented. next to other text (remove the other lines, a Source: line too, or the Not yet documented. line)")
  }
  checked = 0; intable = 0
}
function close_doc(   i) {
  if (doc == "") return
  close_sec()
  for (i = 1; i <= nsec[doc]; i++) if (!(secname[doc, i] in seen)) bad(file ":1", "section " secname[doc, i] " missing")
  doc = ""
}
BEGIN {
  while ((getline l < table) > 0) {
    l = trim(l)
    if (l ~ /^## /) { insec = (l == "## Sections"); continue }
    if (!insec || l !~ /^\|/) continue
    split(l, c, "|"); d = trim(c[2]); s = trim(c[3])
    if (d == "Doc" || d ~ /^[-: ]*$/) continue
    secname[d, ++nsec[d]] = s; want[d, s] = 1
  }
  while ((getline l < q) > 0) {
    l = trim(l)
    if (l ~ /^### /) { split(substr(l, 5), w, " "); id = w[1]; ids[id] = "?"; continue }
    if (id != "" && ids[id] == "?" && l ~ /^`[a-z]+`$/) ids[id] = substr(l, 2, length(l) - 2)
  }
  for (i = 1; i < ARGC; i++) {
    if ((getline l < ARGV[i]) < 0) { bad(ARGV[i] ":0", "file not found"); delete ARGV[i]; continue }
    close(ARGV[i])
  }
  ARGV[ARGC++] = "/dev/null" # never read stdin, also when every doc is missing
}
FNR == 1 {
  close_doc(); file = FILENAME; fm = 0; fence = 0; skip = 0; split("", seen)
  doc = FILENAME; sub(/^.*\//, "", doc); sub(/\.md$/, "", doc)
  if (!(doc in nsec)) { bad(file ":0", "not a provenance doc"); doc = ""; skip = 1 }
}
skip { next }
{ line = trim($0) }
FNR == 1 && line == "---" { fm = 1; next }
fm { if (line == "---") fm = 0; next }
/^(```|~~~)/ { fence = !fence; next }
fence { next }
line ~ /^Open question:/ {
  split(line, w, " "); p = w[3]; sub(/-[0-9]+$/, "", p)
  if (!(w[3] in ids)) bad(file ":" FNR, "open question " w[3] " not in " q)
  else if (p != doc) bad(file ":" FNR, "open question " w[3] " belongs to another doc")
  else if (ids[w[3]] != "open") bad(file ":" FNR, "open question " w[3] " is " ids[w[3]] "; remove the pointer")
  next
}
line ~ /^## / {
  close_sec(); sec = substr(line, 4); sline = FNR
  checked = ((doc, sec) in want); marker = 0; prose = 0; rows = 0; open_m = 0
  next
}
!checked { next }
line == "" { intable = 0; next }
line ~ /^\|/ {
  n = split(line, c, "|")
  if (!intable) {
    intable = 1; ev = 0
    for (i = 2; i < n; i++) if (trim(c[i]) == "Evidence") ev = i
    next
  }
  if (line ~ /^\|[ \t:|-]+$/) next
  if (!ev) { prose++; if (is_open_marker(line)) open_m++; if (is_marker(line)) marker = 1; next }
  rows++
  if (!evidence(trim(c[ev])) && trim(c[2]) != "Not yet documented.") bad(file ":" FNR, sec ": row without evidence (Evidence cell needs EXTRACTED/INFERRED <path>, a path with a /, an extension or :<line>, or interview, <date>; or Not yet documented. in the first cell)")
  next
}
{ intable = 0; prose++; if (is_open_marker(line)) open_m++; if (is_marker(line)) marker = 1 }
END {
  close_doc()
  if (errs) { printf "summary\terrors=%d\n", errs; exit 1 }
  print "summary\tok"
}' "$@"
