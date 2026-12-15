---
name: interview
description: >-
  Interview engine (one question, or one frontier round, at a time) that
  pressure-tests plans, specs, and ideas and emits structured signals (RESOLVED_TERM, ADR_CANDIDATE,
  HANDOFF_SUGGESTION). Use when the user says "grill me", "interview me",
  "stress-test this plan", "pressure-test this spec", "clarify what I actually
  want", "ask me questions about this", or when an orchestrator needs an
  interactive clarification/elicitation loop before drafting a spec, capturing
  an idea, or hardening a work package. Accepts an optional `preset: <name>`
  argument selecting a preset question set and an optional `pacing: one |
  frontier` override. SKIP for lightweight one-off
  clarification — use AskUserQuestion instead.
metadata:
  version: 1.3.0
---

# interview

Public front door for the elicitforge interview engine on Claude Code. This
file is an adapter: it resolves the caller's `preset:` argument onto a preset
file and hands control to the engine. The engine and its signals contract are
authored in the harness-agnostic `core/` of the source repo, which knows
nothing about this address; they are vendored into this plugin root as
`engine.md` and `references/signals-contract.md` so a runtime install carries
them.

## Argument

```
preset: <name>
pacing: one | frontier
```

`<name>` is a bare preset name — no path, no `.md` extension, no directory
prefix. Example: `preset: spec-grill`.

Both arguments are optional. Invoked with no `preset:`, this skill runs a **bare
grill session**: the default socratic loop, no preset question set loaded.

`pacing:` overrides the preset's own `pacing:` field (`engine.md`, Pacing):
`one` asks one question per turn, `frontier` asks one round per turn of every
question whose prerequisites are settled. A call with no preset and no
`pacing:` runs at `pacing: one`, so a skill that delegates here without a
preset keeps one question per turn; `/grill` passes
`pacing: frontier`. An unknown `pacing:` value takes the same halt as an
unknown preset: report the closed enum (`one`, `frontier`) and wait for a
corrected argument.

## Resolution

A `preset: <name>` argument resolves to exactly this address:

```
${CLAUDE_PLUGIN_ROOT}/presets/<name>.md
```

That literal — `${CLAUDE_PLUGIN_ROOT}`, then `/presets/`, then the bare name,
then the `.md` extension — is the only address this front door reads. Do not
prefix the name with `core/`, do not drop the `.md` extension, and do not
substitute a repo-relative path: the plugin is installed outside the source
tree and only `${CLAUDE_PLUGIN_ROOT}` is a valid anchor at runtime.

`presets/`, `engine.md`, and `references/signals-contract.md` are real,
committed files at the plugin root, vendored from `core/presets/`,
`core/engine.md`, and `core/references/signals-contract.md` in the source repo.
They are generated artifacts: `core/` is the single source of truth and the
only place any of them is edited, and an eval case
(`evals/cases/vendored-presets-sync.sh`) fails the moment a copy differs from
its source.

They are vendored rather than symlinked because the plugin root is installed on
its own — the host materializes only `adapters/claude-code/`, so `core/` is
never present at runtime and any path escaping this directory would dangle.
Nothing under this plugin root resolves outside it, and every file the front
door points at is inside it.

## Unknown or missing preset

If `${CLAUDE_PLUGIN_ROOT}/presets/<name>.md` does not exist:

1. **Halt.** Do not start the interview.
2. Enumerate the available presets from the resolved `presets/` directory —
   list the actual `*.md` basenames found there, not a hardcoded list.
3. Report the unknown name and the enumerated list to the caller — each
   preset with the `style:` its frontmatter declares — and wait for a
   corrected `preset:` argument.

A style name is not a preset. The engine's closed style enum (`engine.md`,
Style playbooks) — `socratic`, `adversarial`, `rapid`, `teachback`,
`divergent` — names *how* a preset runs, never a question set, so
`preset: socratic` takes the same halt as any other unknown name. The report
is what lets the caller choose: a preset whose `style:` fits, or `/grill` for
a bare session in the default socratic loop.

Never fall back — silently or with a notice — to a default preset, to a bare
grill session, to a preset whose `style:` matches the requested name, or to a
name that merely resembles the one requested. A caller who asked for a specific
preset and got a different loop has no way to notice, and a notice given once
the loop is running does not hand the choice back.

The same halt applies when the resolved `presets/` directory itself is missing
or unreadable — report that the preset directory could not be resolved rather
than proceeding without it.

## Running

1. Resolve the preset (or note that none was requested).
2. Read the preset's frontmatter — `style`, `fidelity`, `framing`,
   `output_contract`, and the optional `pacing` — the engine at `${CLAUDE_PLUGIN_ROOT}/engine.md`, and
   the session conduct rules at
   `${CLAUDE_PLUGIN_ROOT}/references/interview-conduct.md`. The signal
   grammar the `output_contract` names is at
   `${CLAUDE_PLUGIN_ROOT}/references/signals-contract.md`.
3. Run the loop at the effective pacing — the caller's `pacing:`, else the
   preset's, else `one` — each question with a recommended answer
   (unless the conduct rules withhold it), a confidence number opening the
   session, and the stop rule the playbook names. Ask through `AskUserQuestion`: under
   `pacing: one` one question per call; under `pacing: frontier` one round,
   one entry per question, the recommended answer as the first option marked
   "(Recommended)" unless withheld — at most 4 questions per
   `AskUserQuestion` call, the tool's limit. Frontier questions over that
   cap carry into the next round, ahead of the newly unblocked ones.
4. Look facts up with the Agent tool — a fresh-context sub-agent (`Explore`
   for code and docs) — and fold back only its finding. Never put a question
   of fact to the user; a fact no lookup settles becomes a question or a
   `HANDOFF_SUGGESTION: research` signal (conduct rules).
5. Emit the signals the preset's `output_contract` declares. The engine writes
   no spec text and no decision record — the caller owns those.

## Commands

| Command | Behavior |
|---|---|
| `/grill` | This front door with **no** preset argument and `pacing: frontier` — a bare grill session in frontier rounds. |
| `/interview` | This front door with a caller-supplied `preset: <name>`. |
