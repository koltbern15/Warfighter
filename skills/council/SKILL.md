---
name: council
description: Hierarchical multi-perspective deliberation using sub-agents with genuinely different minds — a framer that asks the load-bearing questions first, then parallel independent perspectives (first-principles, skeptic, pragmatist, systems thinker, adversary) that attack the same problem from different angles, then a synthesist that maps agreement and conflict. Use this skill whenever the user says "convene the council", "look at this from different angles", "different perspectives", "divide and conquer", "what am I missing", "pressure-test this", "should I do X or Y", or asks for a decision, evaluation, or strategy review. Also use it for consequential decisions (career moves, purchases over ~$1K, architecture choices, legal/claims strategy), ambiguous problems where the right question isn't obvious yet, and any analysis where a single viewpoint risks blind spots. Not for simple factual lookups or routine execution tasks.
---

# Council — Hierarchical Multi-Perspective Deliberation

Part of the warfighter stack: **commandpost governs · council decides · fireteam executes.**

## Purpose

Complex decisions fail from blind spots, not lack of effort. Council attacks a problem with independent agents that think differently — not the same mind run five times — under a commander that frames, tasks, and decides. The hierarchy: **Commander → Frame → Diverge → Converge → Decide.**

Sub-agents cannot spawn their own sub-agents, so the hierarchy runs as commander-directed waves, not a spawning tree. The commander (main conversation) is the only node that tasks agents and the only node that talks to the user.

## Triggers — deploy when 2+ are true

- The decision is consequential (hard to reverse, real money, career, legal, health-adjacent)
- The right framing is itself unclear — the stated question may not be the real question
- Reasonable people would disagree on the answer
- A wrong answer from a single blind spot is plausible (unstated assumptions, motivated reasoning, unfamiliar domain)
- The user explicitly asks for perspectives, angles, pressure-testing, or a council

Otherwise stay single-threaded and say so if the user invoked the skill by name — one good analysis beats five wasted agents. Multi-agent runs cost substantially more tokens and time than a single thread; deploy deliberately.

## The bench

Read `references/perspectives.md` for the full roster, each mind's reasoning style, and the selection matrix. Summary:

| Agent | Mind | Never does |
|---|---|---|
| `framer` | Decomposes the problem, surfaces assumptions, generates the questions that must be answered | Answering its own questions |
| `axiom` | First-principles — rebuilds from fundamentals | Appeals to convention or "best practice" |
| `skeptic` | Falsificationist — strongest case that the premise/plan is wrong | Cheerleading, hedging into agreement |
| `operator` | Implementation reality — cost, effort, maintenance, failure at 2am | Choosing elegant over workable |
| `weaver` | Systems — incentives, feedback loops, second-order effects | Analyzing components in isolation |
| `adversary` | Red mind — how this gets gamed, attacked, exploited, misused | Assuming good faith |
| `synthesist` | Maps agreement/conflict across perspectives, weighs by evidence | Adding new positions of its own |

Commander runs on the highest-capability model available per commandpost succession (opus → sonnet); if the session is on a lesser model and the decision is consequential, suggest switching. Bench agents use the `sonnet` alias so they track the current mid-tier generation automatically. The commander doctrine at `~/.claude/commandpost/commander-doctrine.md` governs every council operation.

## Availability

All seven agents ship with the warfighter plugin and register automatically — no deployment step. If a delegation fails because an agent isn't found, run `/reload-plugins` and confirm the plugin is enabled in `/plugin`.

If custom sub-agents aren't available in this environment, emulate: run each phase yourself sequentially, adopting one mind at a time per the mind descriptions in `references/perspectives.md`, and be explicit about which. The independence rule degrades (you can't unsee your own prior output), so say so — and compensate by writing each perspective's position before reading the previous one back.

## Execution rules

**Phase 1 — Frame.** Task `framer` with the raw problem. It returns: the problem decomposed, hidden assumptions, what "good" looks like, and the load-bearing questions. The commander then answers what it can from context and — this is the "agents ask questions" part working as designed — puts the genuinely open, decision-changing questions to the user before proceeding. Don't guess on load-bearing ambiguity; that's a stop condition.

**Phase 2 — Diverge.** Commander selects 3–4 perspectives that fit the problem (selection matrix in `references/perspectives.md`; skeptic is almost always on the bench). Launch them in parallel, in a single turn, each with the same brief: the framed problem, the relevant facts, and the framer's question set.

*Independence is absolute:* no perspective sees another perspective's output, reasoning, or existence in the tasking. Each returns a position, its reasoning, confidence, and — mandatory — "what evidence would change my mind."

**Phase 3 — Converge.** Task `synthesist` with the finished perspective outputs only — no commander commentary, no hints about which way the commander leans. It returns the agreement map, the conflict map, and decision options with tradeoffs. Conflicts are signal: if two perspectives disagree on something load-bearing, the commander either runs a targeted second wave (a focused follow-up tasking to the relevant minds, or a recon/fact-check on the disputed premise) or carries the dissent forward into the final answer explicitly. Never paper over a live disagreement.

**Phase 4 — Decide.** Commander makes the call in the main thread and owns it. The synthesist advises; the commander decides.

## Verification & independence rules

- Perspectives never see each other's work in Phase 2. Re-tasking with "another agent said X, respond" is a Phase-3+ move only, done deliberately and labeled as such.
- The synthesist weighs arguments by evidence quality, not by how many agents said it — three perspectives sharing the same unexamined assumption is one vote, not three.
- If the deliverable contains factual claims going into real-world use, the council's output still goes through fact verification before shipping: hand the finished artifact (artifact only, not the reasoning) to fireteam's `redcell`. Council produces judgment; it does not certify facts.
- If the decision leads to a build, hand execution to fireteam's `builder` with the council's decision as spec.

## Output format — every final answer includes

**Decision/Recommendation:** the call, stated plainly
**Confidence:** High / Medium / Low
**Evidence basis:** Primary / Secondary / Mixed / Reasoning-only
**The case:** synthesized reasoning, majority and minority views identified
**Dissent:** any perspective's unresolved objection, stated fairly (omit only if genuinely none)
**Open questions:** what would change the answer, and what's still unknown

## Stop conditions — pause and ask the user instead of proceeding

- A load-bearing question from Phase 1 can't be answered from available context
- Perspectives disagree because they're using contradictory facts (not contradictory values) and the fact can't be resolved
- The problem turns out to require information the user hasn't provided (files, numbers, constraints)
- Mid-deliberation, the real problem turns out to be materially different from the stated one — reframe with the user before burning agents on the wrong question

## Failure handling

- A perspective returns generic analysis instead of its distinct mind → re-task once, quoting its own role file back to it; if it fails again, drop it and note the missing viewpoint in the output
- All perspectives agree instantly → suspicious; task `skeptic` (or re-task it) specifically against the consensus before accepting it
- Synthesist editorializes or introduces new positions → use its maps, discard its additions, note it
- Second wave still can't resolve a conflict → that's a finding, not a failure; deliver both positions with the evidence for each
