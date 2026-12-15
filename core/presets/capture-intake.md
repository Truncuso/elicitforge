---
style: rapid
fidelity: low
framing: Sharpen a vague captured intent — a free-text Problem/Goal that is not yet specific enough to spec — into a statement the caller can act on. Breadth over depth, learning-oriented for the person holding the intent, time-boxed to the intake moment rather than the whole design tree.
pacing: frontier
output_contract: Emits RESOLVED_TERM (with optional RELATED) for every fuzzy intake term the grill settles, and HANDOFF_SUGGESTION with its required QUESTION line for anything unresolved — deferred for each branch left deliberately shallow by the rapid playbook, research or user-judgment for walls that intake cannot close. ADR_CANDIDATE only if an intake answer genuinely passes the three-condition gate. No artifact is written by the engine; the closing summary block restates every signal for the caller to file.
---

# capture-intake

Declarative preset. Selects the `rapid` playbook from the engine's closed style
enum (../engine.md) at `pacing: frontier` — breadth-first rounds of closed or
short-answer questions,
recommended answers stated as defaults acceptable by silence, and the lowered
stopping bar: stop once no branch is entirely unexplored. Nothing here forks the
engine; the techniques, stop rule, and `unattended:` behavior are the engine's.
