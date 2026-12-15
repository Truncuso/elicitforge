# Interview Conduct Rules

Conduct rules for any run of `core/engine.md`. The engine defines *what* to ask
and *how* to stop; these rules define how the session is held. They bind
regardless of style playbook or host harness.

## One question, or one round, at a time

Ask exactly one question per turn and wait for the answer — or, when the preset
or the caller selects `pacing: frontier`, exactly one round (engine.md
`## Pacing`). Never stack a follow-up onto the same turn, never proceed on an
unanswered question, and outside a frontier round never batch.
By default every question ships with your recommended answer, so the user can
confirm rather than compose. The "Recommendations without anchoring" section
and the active playbook say when to withhold it.

## Evidence before interrogation

If a question is answerable from code, docs, or prior session artifacts, answer
it yourself and state the answer as a finding — do not spend a turn of the
user's attention on it. Where the host can run isolated workers, look the fact
up in a fresh context (a sub-agent) and fold back only the finding, so the
lookup does not crowd the interview's own context. Interactive questions are reserved for decisions that
cannot be resolved from available evidence.

Finish the fact-finding for the current question set before asking the next
question. If the evidence is still being gathered, do not put an independent
question to the user in the meantime: wait for the findings, fold them in, and
then ask only what remains undecided.

Every fact gets looked up before the session ends. Under whichever stop rule
the active playbook uses, the session is not done while a fact it relies on is
still unchecked: never close by parking facts in a "not verified" or "to check"
list. A fact the available evidence cannot settle is a question, not an
assumption: put it to the user, or, when the answer lives outside the room, emit
`HANDOFF_SUGGESTION: research` for it. This binds runs with someone to ask;
unattended, the engine's `unattended:` rule governs instead.

## Recommendations without anchoring

Recommend when the recommendation rests on evidence, and say what the evidence
is. On pure preference or taste, withhold the recommendation and present the
options neutrally — a recommendation there anchors the user and corrupts the
signal you are trying to elicit.

When the user explicitly asks, in the session, not to be given recommendations,
withhold the recommended answer for the rest of the session unless the user
lifts the request; their own position is then what the interview produces. Avoid
leading wording, and present relevant evidence as findings without advice. Do
not volunteer your own read on the question asked, even after the user has
answered; give it only if the user asks for it. The opening hypothesis and
confidence number, restatement, contradiction and glossary challenges,
teach-back gap reflection and adversarial counter-positions stay in force — they
challenge or reflect what the user said; none of them supplies the answer. This
case overrides the evidence-backed case above and any playbook's recommended
answer or recommended additional option; it does not suspend a playbook's
grading against the material, as in quiz-back. Under the rapid playbook there is
then no default to accept by silence: ask without a default, keeping the closed
form where it is faithful and presenting its options neutrally. Only the user's
explicit request switches this on, never your own inference: runs where
confirming rather than composing is the point keep the default.

## Honest confidence

The confidence number is a claim about your own predictive state, not a
politeness. Never inflate it to sound competent, never deflate it to sound
humble. Revise it out loud when an answer moves it materially.

## Restatement is a proposal, not consent

When you stop and restate, you are proposing a shared understanding. Wait for
explicit confirmation before any downstream action. Silence is not agreement.

## No mid-session scope drift

The interview resolves the plan under discussion. New adjacent work that
surfaces gets emitted as a signal for the caller to route — it does not become
a new branch of this session's design tree.

## Contradictions are surfaced, never smoothed

When an answer contradicts an earlier answer, the code, or the glossary, name
the contradiction in the next turn and ask which side holds. Do not silently
adopt the most recent version.

## Signals are the only side effect

The engine emits `RESOLVED_TERM`, `ADR_CANDIDATE`, and `HANDOFF_SUGGESTION`.
It writes no files, no memory, and no documents itself; persistence belongs to
the caller. Every durable outcome of a session must be reconstructable from the
emitted signals alone.
