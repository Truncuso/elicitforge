#!/usr/bin/env bash
# Negative case: an unknown preset name must be REJECTED, not silently
# substituted. The behaviour is documented instruction, so the assertion is on
# the front door's documented halt language — plus a check that the front door
# carrying that language is actually loadable by the host, so this case cannot
# go green on prose that never reaches a session.

ADAPTER_DIR="$1"
REPO_ROOT="$(cd "$ADAPTER_DIR/../.." && pwd)"
. "$REPO_ROOT/core/evals/cases/lib.sh"

SKILL="$ADAPTER_DIR/skills/interview/SKILL.md"
[ -r "$SKILL" ] || { echo "    unreadable: $SKILL" >&2; exit 1; }

assert_file_has_fixed "$SKILL" '## Unknown or missing preset' 'unknown/missing preset section'
assert_file_has_fixed "$SKILL" '**Halt.** Do not start the interview.' 'explicit halt instruction'
assert_file_has_fixed "$SKILL" 'Never fall back — silently or with a notice — to a default preset' 'no-fallback rule, announced fallbacks included'
assert_file_has_fixed "$SKILL" 'to a preset whose `style:` matches the requested name' 'no style-match substitution'
assert_file_has_fixed "$SKILL" 'A style name is not a preset.' 'style-name halt rule'
assert_file_has_fixed "$SKILL" "preset with the \`style:\` its frontmatter declares" 'halt report names each preset style'

# Style names and preset names are disjoint namespaces. A preset file named
# after a style would make `preset: socratic` resolve to something, and the
# halt above would stop firing on the confusion it exists to catch. The style
# set is read from the vendored engine, never hardcoded here. The front door's
# style-name paragraph must name exactly that set, in both directions, so a
# style added to or dropped from the engine turns this red until the front door
# follows.
styles="$(engine_styles "$ADAPTER_DIR/engine.md")"
[ -n "$styles" ] || fail "no style enum could be read from the vendored engine"
while IFS= read -r style; do
  [ -n "$style" ] || continue
  [ ! -e "$ADAPTER_DIR/presets/$style.md" ] \
    || fail "preset file named after engine style '$style' — style and preset names must stay disjoint"
done <<< "$styles"
named="$(awk '/^A style name is not a preset\./{p=1} p&&/^$/{exit} p' "$SKILL" | grep -o '`[a-z]*`' | tr -d '`')"
assert_set_equals 'styles named in the front door style-name paragraph' "$styles" "$named"

# An unknown name must in fact have nothing to resolve to.
(
  export CLAUDE_PLUGIN_ROOT="$ADAPTER_DIR"
  [ ! -e "${CLAUDE_PLUGIN_ROOT}/presets/definitely-not-a-preset.md" ]
) || fail "an unknown preset name unexpectedly resolved to an existing file"

# ...and a known name must, so the check above is not vacuously true of any
# directory whatsoever.
(
  export CLAUDE_PLUGIN_ROOT="$ADAPTER_DIR"
  [ -r "${CLAUDE_PLUGIN_ROOT}/presets/spec-grill.md" ]
) || fail "a known preset name failed to resolve through the plugin root"

# The halt language only binds if the host can load this front door at all.
if command -v claude >/dev/null 2>&1; then
  out="$(claude plugin validate --strict "$ADAPTER_DIR" 2>&1)"
  printf '%s' "$out" | grep -qF 'Validation passed' \
    || { fail "claude plugin validate --strict did not pass:"; printf '%s\n' "$out" | sed 's/^/      /' >&2; }
else
  echo "    note: claude CLI unavailable — plugin validation skipped" >&2
fi

case_exit
