#!/usr/bin/env bash
# Asserts the facts-looked-up conduct rule: whichever stop rule a playbook uses,
# a session is not done while a fact it relies on is unchecked, may not close by
# parking facts in a "not verified" list, and routes a fact that cannot be
# settled in the room to the user or to the frozen `research` handoff member.
#
# The handoff member is checked against the contract's own frozen enum, so the
# rule cannot name a member the signals contract does not ship.
#
# Phrases are matched against a whitespace-collapsed copy of the file, so a
# rewrap of the prose does not break the check.

CORE_DIR="$1"
. "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"

CONDUCT="$CORE_DIR/references/interview-conduct.md"
CONTRACT="$CORE_DIR/references/signals-contract.md"
for f in "$CONDUCT" "$CONTRACT"; do
  [ -f "$f" ] && [ -s "$f" ] || { echo "    missing or empty $f" >&2; exit 1; }
done

# The rule lives in the "Evidence before interrogation" section, which binds
# every playbook; read that section alone so a stray match elsewhere cannot
# satisfy the check.
section="$(awk '/^## Evidence before interrogation/{inside=1; next} inside && /^## /{inside=0} inside' "$CONDUCT" | tr -s '[:space:]' ' ')"
[ -n "$section" ] || fail "section '## Evidence before interrogation' not found in $(basename "$CONDUCT")"

for phrase in \
  'Every fact gets looked up before the session ends' \
  'whichever stop rule the active playbook uses' \
  'not done while a fact it relies on is still unchecked' \
  'never close by parking facts in a "not verified" or "to check" list' \
  'HANDOFF_SUGGESTION: research' \
  'A fact the available evidence cannot settle is a question, not an assumption' \
  "unattended, the engine's \`unattended:\` rule governs instead" \
  'look the fact up in a fresh context'
do
  grep -qF -- "$phrase" <<< "$section" || fail "missing in Evidence before interrogation: $phrase"
done

# The member the rule names must be in the frozen enum.
contract_handoff_members "$CONTRACT" | grep -qx 'research' \
  || fail "signals contract enum has no 'research' member, but the conduct rule routes to it"

case_exit
