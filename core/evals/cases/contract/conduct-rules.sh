#!/usr/bin/env bash
# Asserts the recommendation conduct rules: the per-question recommended answer
# is a stated default (not an unconditional mandate), the "Recommendations
# without anchoring" section carries the user-activated third case that
# withholds it, and both engine.md recommendation mandates defer to the conduct
# rules.
#
# Multi-word phrases are matched against a whitespace-collapsed copy of each
# file, so a rewrap of the prose neither breaks a present-check nor lets an old
# sentence hide from an absence-check behind a line break.

CORE_DIR="$1"
. "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"

CONDUCT="$CORE_DIR/references/interview-conduct.md"
ENGINE="$CORE_DIR/engine.md"
for f in "$CONDUCT" "$ENGINE"; do
  [ -f "$f" ] && [ -s "$f" ] || { echo "    missing or empty $f" >&2; exit 1; }
done

collapse() { tr -s '[:space:]' ' ' < "$1"; }

assert_collapsed_has() {
  # assert_collapsed_has <file> <collapsed-text> <phrase>
  grep -qF -- "$3" <<< "$2" || fail "missing in $(basename "$1"): $3"
}

conduct="$(collapse "$CONDUCT")"
engine="$(collapse "$ENGINE")"

# -- default wording ----------------------------------------------------------
assert_collapsed_has "$CONDUCT" "$conduct" 'By default every question ships with your recommended answer'
assert_collapsed_has "$CONDUCT" "$conduct" 'say when to withhold it'
grep -qF -- 'Every question ships with your recommended answer, so the user can confirm' <<< "$conduct" \
  && fail "old unconditional sentence still present in $(basename "$CONDUCT")"

# -- third anchoring case -----------------------------------------------------
for phrase in \
  'explicitly asks, in the session, not to be given recommendations' \
  'for the rest of the session' \
  'Do not volunteer your own read' \
  'never your own inference' \
  'This case overrides the evidence-backed case above' \
  "does not suspend a playbook's grading"
do
  assert_collapsed_has "$CONDUCT" "$conduct" "$phrase"
done

# -- engine mandates defer to the conduct rules ---------------------------------
qualified=$(grep -oF -- 'unless the conduct rules withhold it' <<< "$engine" | wc -l)
[ "$qualified" -ge 2 ] \
  || fail "expected 'unless the conduct rules withhold it' at least twice in engine.md, found $qualified"
grep -qF -- 'provide your recommended answer.' <<< "$engine" \
  && fail "unqualified 'provide your recommended answer.' still present in engine.md"
grep -qF -- 'each with a recommended answer, walking' <<< "$engine" \
  && fail "unqualified 'each with a recommended answer, walking' still present in engine.md"

case_exit
