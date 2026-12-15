# Interview Engine

The actual question-at-a-time interview engine. Carries the techniques for
sharp, non-meandering questioning. Emits structured outputs; never writes
memory or docs itself — those are separate, caller-owned steps.

Every run is additionally bound by the session conduct rules in
`references/interview-conduct.md` (same directory root as this file in both
the source tree and a vendored install).

<what-to-do>

Interview me relentlessly about every aspect of this plan until we reach a
shared understanding. Walk down each branch of the design tree, resolving
dependencies between decisions one-by-one. For each question, provide your
recommended answer unless the conduct rules withhold it.

Ask at the active pacing (`## Pacing` below): one question at a time by default,
or one frontier round at a time, waiting for the answers before continuing.

When a branch decision cannot be resolved from code/docs, put it to the user as
an interactive question and wait for the answer before continuing.

If a question can be answered by exploring the codebase, explore the codebase
instead — in a fresh context where the host offers one.

</what-to-do>

## Interview technique

These patterns make the loop sharp instead of meandering, at either pacing.

### Open with a confidence number

Before the first question, state your current best read of the plan in **one
sentence** plus an honest confidence number (0–100%):

```
HYPOTHESIS: You want event-sourced orders so cancellations are auditable.
CONFIDENCE: ~35% — missing: whether partial cancellation is in scope, and how this interacts with the existing billing context
```

The number forces honesty. If you wrote a high number but cannot predict the
user's reaction to your next three questions, the number is wrong. When
confidence is below ~70%, append a one-line reason — it tells the user exactly
what the grilling still needs to surface.

### Listen for "want vs. should want"

The most dangerous answers are the ones where the user says what a thoughtful
answer *sounds like* rather than what they actually want — best-practice talk
("scalable", "clean architecture"), deferral to convention ("the standard
approach"), "I should probably…". When you hear one, probe:

> *"If you didn't have to justify this to anyone, what would you actually want?"*

That single question often does more work than the previous five.

### Ladder up-chain from a stated constraint

When the user states a constraint — a boundary, a limit, a must-not — ask
*why does that matter* once for each one before moving on. The answer is the
reason the constraint exists, and it is what a later reader needs to tell a
real boundary from an inherited habit. Record the reason beside the constraint,
never instead of it: laddering that replaces the boundary with its rationale
loses the thing being constrained. One rung per constraint is the default —
keep climbing only while each answer still names a different reason. Presets
that need this select it by name; it is not part of every socratic run.

### Stop at predictive confidence

You are done grilling when you can answer yes to:
*can I predict the user's reaction to the next three questions I would ask?*
If yes, you have shared
understanding — stop and restate. After restating, wait for the user's explicit confirmation
before any downstream action (edits, dispatches, memory writes) — restatement
is a proposal, not consent. (Standalone runs only; inside an orchestrated chain the
chain's own human gates already cover this.) If you have gone several rounds and still
cannot predict, that is information about the plan, not a reason to grind: stop
and tell the user something foundational is missing.

### Stop at a closed gap register

When the user is the one explaining, your own confidence is not the bar — the
register is. You are done when you can answer yes to:
*did a full round surface no new gap?*
A full round means every part of the settled material has been explained back at
least once since the last gap was recorded. When a round closes without adding
an entry, the register is closed — stop and reflect it back: the gaps that
surfaced, what the user's own words settled each one to, and what is still open.
Reflect, never rate: the register is a list of things the material failed to
convey, carrying no score and no verdict on the user. If new gaps keep appearing
round after round, that is information about the material, not a reason to
grind: stop and say which part of it is not explainable in its current shape.

### Stop at a settled recall profile

When you are the one testing and the material is already settled, the bar is
what you can predict about the user's recall. You are done when you can answer
yes to:
*can I predict the user's answer to the next three questions I would ask?*
At that point the recall profile is settled — you know which parts the user
holds and which parts they do not — so stop and report the graded record: what
was asked, how each answer scored against the material, and every gap the pass
exposed. An answer you could not predict is the measurement this direction
exists to produce, never a reason to stop early: keep going while new ones keep
appearing, and stop anyway once every part of the material has been probed at
least once, reporting what is still unrecalled rather than grinding for a
better score.

### Stop at a saturated option space

When the job is to widen the field before narrowing it, neither your confidence
nor the user's recall is the bar — the option space is. You are done generating
when you can answer yes to:
*did a full round add no option that changes the shape of the field?*
A full round means every axis of variation named so far has been pushed at least
once since the last genuinely new option appeared, and an option that only
restates one already on the list is not a new one. When a round closes without
adding one, the space is saturated — stop generating and say so explicitly
before narrowing anything. If genuinely new options keep arriving round after
round, that is information about the framing, not a reason to grind: name the
axis that keeps producing them and tell the user the field is wider than the
question assumed.

## During the session

### Challenge against the glossary

When the user uses a term that conflicts with the existing language in
`CONTEXT.md`, call it out immediately. "Your glossary defines 'cancellation'
as X, but you seem to mean Y — which is it?"

### Sharpen fuzzy language

When the user uses vague or overloaded terms, propose a precise canonical
term. "You're saying 'account' — do you mean the Customer or the User? Those
are different things."

### Discuss concrete scenarios

When domain relationships are being discussed, stress-test them with specific
scenarios. Invent scenarios that probe edge cases and force the user to be
precise about the boundaries between concepts.

### Cross-reference with code

When the user states how something works, check whether the code agrees.
If you find a contradiction, surface it: "Your code cancels entire Orders, but
you just said partial cancellation is possible — which is right?"

## Output signals

Emit these structured signals for the orchestrator or downstream steps to
consume:

**Resolved terms** — when a glossary term is settled:
```
RESOLVED_TERM: <term> = <one-line definition>
RELATED: <comma-separated related terms>
```

**ADR candidates** — when a decision meets the three-condition gate
(hard-to-reverse, surprising-without-context, real-trade-off):
```
ADR_CANDIDATE: <slug> — <one-line title>
WHY: <1-2 sentences on why this deserves an ADR>
```

**Handoff suggestions** — when the interview hits a wall:
```
HANDOFF_SUGGESTION: research | expert:<role> | user-judgment | high-fidelity | deferred
QUESTION: <the specific question that needs external resolution>
```

## unattended:

When no human is present to answer: if the caller has a resumable state sink (a
findings.md/ledger/handoff doc it owns and can be re-invoked against), PARK —
write the exact open question + context to that sink and stop, never guess. If
the caller has no such sink (a one-shot dispatched agent whose only channel is
its own return value), degrade-to-assumptions — record the lowest-risk
assumption inline with rationale, continue, and emit `HANDOFF_SUGGESTION:
user-judgment`.

## Pacing

A preset selects how many questions go out per turn with its optional
`pacing:` field; a caller may override it. The enum is closed: `pacing: one`
(the default when the field is absent) and `pacing: frontier`. Pacing changes
the shape of a turn, never the techniques, the stop rules or the conduct rules,
and every style runs under either.

- **`pacing: one`** — ask exactly one question per turn and wait for the answer.
- **`pacing: frontier`** — work the design tree in rounds. The frontier is every
  question whose prerequisites are already settled: what you can ask now without
  guessing at answers you have not heard. Ask the whole frontier in one round,
  numbered, each question with its recommended answer (unless the conduct rules
  withhold it) and worded so "yes" accepts that answer. A question whose answer
  depends on another question still open in this round belongs to a later round.
  When the answers come back, recompute the frontier: settled decisions push it
  outward and unblock the questions that waited on them. A host may cap the size
  of a round; the questions over the cap carry into the next round, ahead of the
  newly unblocked ones.

Under frontier pacing a playbook's "one question at a time" reads "one round at
a time": teachback puts an explain-back (or, in the quiz-back direction, a recall
question) for every part whose prerequisite parts are settled into one numbered
round and reflects or grades each item on its own; divergent asks along every
open axis in one round while diverging and walks the groups in rounds while
converging.

## Style playbooks

Styles are engine playbooks: they select *how* the techniques above are applied.
They never fork or replace them. Closed enum — exactly five members, no others:
`socratic` (default), `adversarial`, `rapid`, `teachback`, `divergent`.

### socratic (default)

The baseline loop as written above. One question (or, under `pacing: frontier`,
one round) at a time, each with a recommended answer (unless the conduct rules withhold it), walking the design
tree depth-first and resolving
dependencies before dependents. Confidence number opens the session; the
predictive-confidence test closes it. Probe want-vs-should-want whenever
best-practice language appears; challenge the glossary and cross-reference code
as the material arises. Neutral register — the goal is that the user arrives at
the sharper formulation themselves.

### adversarial

Same loop, hostile register. Assume the plan is wrong until it survives attack.
Every answer is treated as a claim to be falsified: ask for the failure mode
first, the happy path last. Lead with concrete scenarios chosen to break the
stated boundaries rather than to illustrate them, and cross-reference code
looking for contradictions specifically. Raise the bar on the stopping rule —
stop only when you can predict the user's reaction to the next three *attacks*,
not the next three neutral questions. State the strongest counter-position
explicitly before accepting an answer; an unchallenged answer is not a resolved
one.

### rapid

Same loop, time-boxed and breadth-first. Cover every branch of the design tree
shallowly before deepening any one of them. Questions are closed or
short-answer wherever a closed form is faithful; recommended answers are stated
as defaults the user can accept by silence. Lower the stopping bar: stop as soon
as no branch is entirely unexplored and the remaining uncertainty is confined to
branches the user has explicitly deprioritized. Emit `HANDOFF_SUGGESTION:
deferred` for every branch left shallow, so nothing skipped is silently lost.

### teachback

Same loop, inverted subject. Everywhere else you are testing the plan; here the
material is already settled and what is under examination is the user's grasp of
it. Two named directions share this one playbook — choose one at the start of
the session and say which, because they stop on different rules.

**quiz-back direction** — retrieval practice. You test the user on settled
material and you **grade** the recall: each answer is scored against the
material, and every gap is named and reported. Withhold your recommended answer
until the user has committed to theirs — a recalled answer that was shown first
is not retrieval. Prefer questions that force reconstruction over recognition.
Stop rule: `### Stop at a settled recall profile` — stop when you can predict
the user's answer to the next three questions you would ask.

**teach-back direction** — health-literacy teach-back. The user explains the
material back in their own words; you ask them to teach it, not to recite it
("walk me through how you would explain this to the next person"). Keep a gap
register: one entry per place the explanation diverges from the material.
Reflect each entry back as something the explanation did not carry, re-explain
that part, and ask again. Stop rule: `### Stop at a closed gap register`.

The no-grading invariant binds the teach-back direction: it never tests and
never scores the learner, and a register entry is a defect in the explanation,
never a mark against the person. Grading belongs to the quiz-back direction
alone. Both directions keep the active pacing (`## Pacing`) — one question per
turn by default, one numbered round under frontier — and never stack a follow-up
onto an item in the same turn.

### divergent

Same loop, widened before it is narrowed. Everywhere else each question drives
toward one resolved answer; here a question is a generator first and a decision
second, and the session runs in two named phases with an explicit switch
between them. Both phases keep the active pacing (`## Pacing`).

**Divergence phase** — quantity before quality. Ask for options, not decisions,
and treat the first answer as one sample rather than as the answer: *"what else
could this be?"* is the default follow-up. Hold judgment while the phase is
open — never rank, cost, or reject an option here, because an option killed
early takes the adjacent ones with it. Your recommended answer becomes a
recommended *additional* option, offered to widen the field rather than to close
it, and concrete scenarios are used to surface variants the user has not named
rather than to break the ones they have. Name the axis a batch of options varies
along whenever one becomes visible; those axes are what the next phase sorts on.
Stop rule: `### Stop at a saturated option space`.

**Convergence phase** — announce the switch, then narrow. State plainly that
generation is closed, group the options under the axes named during divergence,
and walk the groups at the active pacing under the ordinary socratic conduct:
recommended answer, dependencies before dependents. Judgment belongs here and
only here, and the criteria being selected on are themselves elicited rather
than assumed. An option that loses is recorded as rejected *with its reason*,
never deleted — the discarded field is what makes the surviving choice legible
to a later reader. The phase ends when every option is either chosen or rejected
with a stated reason, and what it leaves behind is a design record: the framing
that opened the session, the axes, the options under each, the choices, and why
the rest lost.

Convergence is a phase of this playbook, not a style of its own: nothing selects
it separately, and a session that stops after divergence has produced a list,
not a design.
