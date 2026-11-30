#!/bin/sh
# Check that the prose docs groma created give a provenance for every statement. Read-only.
#
# Usage: doc-provenance.sh <open-questions file> <doc>...
#
# The checked sections per doc (vision, concept, glossary, architecture, risks,
# by file name) are the "Sections" table of references/provenance.md, next to
# this script's folder. A checked section needs a `Source:` line with a path or
# `interview, <date>`, an EXTRACTED or INFERRED tag with a path,
# `Not yet documented.` or `Not applicable: <reason>`. A section whose only
# content is tables with an Evidence column needs none of them, but each row of
# such a table needs evidence. A table without an Evidence column counts as
# prose. A row with `Not yet documented.` in its first cell passes in both.
# Every `Open question: <id>` line must name an entry of the open-questions file.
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
function has_path(t) { return t ~ /[A-Za-z0-9_-]+[.\/][A-Za-z0-9_]/ }
function is_marker(t,   v) {
  if (t == "Not yet documented." || t ~ /^\| *Not yet documented\. *\|/) return 1
  if (t ~ /^Not applicable: *[^ ]/) return 1
  if (t ~ /^Source:/) { v = substr(t, 8); return v ~ /interview, [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]/ || has_path(v) }
  return t ~ /(^|[^A-Za-z])(EXTRACTED|INFERRED)([^A-Za-z]|$)/ && has_path(t)
}
function close_sec() {
  if (checked) {
    seen[sec] = 1
    if (!marker && (prose || !rows))
      bad(file ":" sline, sec ": no provenance (Source: line, tag with a path, Not yet documented. or Not applicable: <reason>)")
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
    if (l ~ /^### /) { split(substr(l, 5), w, " "); ids[w[1]] = 1 }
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
line ~ /^Open question:/ {
  split(line, w, " "); if (!(w[3] in ids)) bad(file ":" FNR, "open question " w[3] " not in " q)
  next
}
/^(```|~~~)/ { fence = !fence; prose++; next }
fence { prose++; next }
line ~ /^## / {
  close_sec(); sec = substr(line, 4); sline = FNR
  checked = ((doc, sec) in want); marker = 0; prose = 0; rows = 0
  next
}
!checked { next }
line == "" { intable = 0; next }
is_marker(line) { marker = 1 }
line ~ /^\|/ {
  n = split(line, c, "|")
  if (!intable) {
    intable = 1; ev = 0
    for (i = 2; i < n; i++) if (trim(c[i]) == "Evidence") ev = i
    if (!ev) prose++
    next
  }
  if (!ev) { prose++; next }
  if (line ~ /^\|[ \t:|-]+$/) next
  rows++
  if (trim(c[ev]) == "" && trim(c[2]) != "Not yet documented.") bad(file ":" FNR, sec ": row without evidence")
  next
}
{ intable = 0; prose++ }
END {
  close_doc()
  if (errs) { printf "summary\terrors=%d\n", errs; exit 1 }
  print "summary\tok"
}' "$@"
