#!/usr/bin/env bash
# Asserts the Claude Code side of preset-selectable pacing: the front door
# accepts an optional caller pacing argument and keeps a preset-less call at
# `one`, asks a frontier round through AskUserQuestion with at most 4 questions
# per call, looks facts up through the Agent tool, and /grill passes
# `pacing: frontier`.

ADAPTER_DIR="$1"
REPO_ROOT="$(cd "$ADAPTER_DIR/../.." && pwd)"
. "$REPO_ROOT/core/evals/cases/lib.sh"

SKILL_MD="$ADAPTER_DIR/skills/interview/SKILL.md"
GRILL_MD="$ADAPTER_DIR/commands/grill.md"
for f in "$SKILL_MD" "$GRILL_MD"; do
  [ -f "$f" ] && [ -s "$f" ] || { echo "    missing or empty $f" >&2; exit 1; }
done

skill="$(tr -s '[:space:]' ' ' < "$SKILL_MD")"
grill="$(tr -s '[:space:]' ' ' < "$GRILL_MD")"

for phrase in \
  'pacing: one | frontier' \
  'A call with no preset and no `pacing:` runs at `pacing: one`' \
  'at most 4 questions per `AskUserQuestion` call' \
  'carry into the next round' \
  'Agent tool' \
  'An unknown `pacing:` value takes the same halt'
do
  grep -qF -- "$phrase" <<< "$skill" || fail "missing in skills/interview/SKILL.md: $phrase"
done
grep -qF -- 'One-question-at-a-time interview engine' <<< "$skill" \
  && fail "SKILL.md description still calls the engine one-question-at-a-time only"

grep -qF -- 'pacing: frontier' <<< "$grill" || fail "commands/grill.md does not pass pacing: frontier"

case_exit
