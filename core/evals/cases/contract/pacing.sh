#!/usr/bin/env bash
# Asserts preset-selectable pacing: engine.md's `## Pacing` section defines
# `pacing: one` (default) and `pacing: frontier` for every style, the schema
# checker's pacing enum equals the engine's, no playbook keeps an unqualified
# one-question-per-turn line, the conduct rules defer to the active pacing, and
# the shipped presets carry exactly the expected pacing map.
#
# The expected map is a LITERAL (as expected_preset_set in lib.sh is): reading
# it from the presets under test would make the comparison pass for any tree.

CORE_DIR="$1"
. "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"

ENGINE="$CORE_DIR/engine.md"
CONDUCT="$CORE_DIR/references/interview-conduct.md"
CHECKER="$CORE_DIR/evals/check-preset-schema.sh"
PRESETS_DIR="$CORE_DIR/presets"
for f in "$ENGINE" "$CONDUCT" "$CHECKER"; do
  [ -f "$f" ] && [ -s "$f" ] || { echo "    missing or empty $f" >&2; exit 1; }
done

section="$(awk '/^## Pacing/{inside=1; next} inside && /^## /{inside=0} inside' "$ENGINE" | tr -s '[:space:]' ' ')"
[ -n "$section" ] || fail "engine.md has no '## Pacing' section"

for phrase in \
  '`pacing: one`' \
  '`pacing: frontier`' \
  'the default when the field is absent' \
  'every style runs under either' \
  'Ask the whole frontier in one round' \
  'worded so "yes" accepts' \
  'belongs to a later round' \
  'A host may cap the size of a round'
do
  grep -qF -- "$phrase" <<< "$section" || fail "missing in engine.md ## Pacing: $phrase"
done

# Engine enum (backticked `pacing: X` in the section) == checker enum.
engine_enum="$(grep -oE '`pacing: [a-z]+`' <<< "$section" | sed -E 's/`pacing: ([a-z]+)`/\1/' | sort -u)"
checker_enum="$(bash "$CHECKER" --print-pacing-enum 2>/dev/null)"
[ -n "$checker_enum" ] || fail "check-preset-schema.sh --print-pacing-enum printed nothing"
assert_set_equals "pacing enum (engine vs schema checker)" "$engine_enum" "$checker_enum"

# No unqualified one-question-per-turn claim left in the playbooks.
engine_c="$(tr -s '[:space:]' ' ' < "$ENGINE")"
grep -qF -- 'keep the one-question-per-turn shape' <<< "$engine_c" \
  && fail "engine.md still says a playbook keeps 'the one-question-per-turn shape' without the pacing qualifier"
grep -qF -- 'Ask the questions one at a time, waiting for feedback' <<< "$engine_c" \
  && fail "engine.md what-to-do block still mandates one question at a time unconditionally"

conduct_c="$(tr -s '[:space:]' ' ' < "$CONDUCT")"
grep -qF -- 'when the preset or the caller selects `pacing: frontier`' <<< "$conduct_c" \
  || fail "interview-conduct.md does not defer to frontier pacing"

# Shipped pacing map vs the literal expectation (absent reads as one).
expected="$(printf '%s\n' capture-intake=frontier spec-grill=frontier harden-facets=one wayfind-probe=one quiz-back=one teach-back=one brainstorm=one)"
actual=""
while IFS= read -r p; do
  [ -n "$p" ] || continue
  v="$(bash "$CHECKER" --print-fields "$PRESETS_DIR/$p.md" | awk -F'\t' '$1 == "pacing" { print $2; exit }')"
  actual="$actual$p=${v:-one}"$'\n'
done < <(expected_preset_set)
assert_set_equals "preset pacing map" "$expected" "$actual"

case_exit
