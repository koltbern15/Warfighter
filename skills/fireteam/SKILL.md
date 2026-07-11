---
name: fireteam
description: Deploys and orchestrates a dedicated sub-agent workflow — parallel research, implementation, adversarial fact verification, and file chores — using model tiering (commander on the top model, Sonnet-class agents as hands, Haiku for chores). Use this skill whenever the user says "deploy the fireteam", "run this with sub-agents", "parallel research", "spin up agents", "verify this with agents", "red team this", or "adversarial check". Also use it proactively for any multi-source research task, any large build (3+ deliverables or 200+ lines of planned output), any deliverable containing factual claims, statistics, or rankings that will be used in the real world (resumes, VA documents, reports, interview prep), or any task where research volume would flood the main context. If a task will require reading many files or web pages, deploy recon agents instead of doing it in the main thread.
---

# Fireteam — Dedicated Sub-Agent Workflow

Part of the warfighter stack: **commandpost governs · council decides · fireteam executes.**

Orchestrate work as a commander directing dedicated agents, not as a single thread doing everything. The main conversation plans, tasks, integrates, and makes final calls. Agents do the reading, building, and checking in their own context windows so the main thread stays sharp.

## The team

| Agent | Role | Model | Tools |
|---|---|---|---|
| `recon` | Parallel research — web, docs, codebase | sonnet | Read-only + web |
| `builder` | Implementation — code, files, deliverables | sonnet | Full write access |
| `redcell` | Adversarial verification — tries to disprove claims | sonnet | Read-only + web |
| `quartermaster` | File chores — organizing, renaming, cleanup | haiku | File ops, dry-run first |

Model aliases (`sonnet`, `haiku`) intentionally track the newest model in each class, so the team upgrades automatically across model generations. The commander seat follows commandpost succession (opus → sonnet); the commander doctrine at `~/.claude/commandpost/commander-doctrine.md` governs every fireteam operation.

## Availability

All four agents ship with the warfighter plugin and register automatically — no deployment step. If a delegation fails because an agent isn't found, run `/reload-plugins` and confirm the plugin is enabled in `/plugin`.

If running in an environment without custom sub-agents (claude.ai, Cowork without agent support), don't fail — emulate the workflow: perform each role's job sequentially yourself using the role cards at the bottom of this skill, and be explicit about which hat you're wearing. The verification gate still applies.

## Orchestration doctrine

**1. Decompose before delegating.** Break the task into independent work packages. Each agent tasking must be self-contained: agents share no memory with the main thread, so every tasking includes the goal, constraints, file paths, and the exact form the answer should take.

**2. Task recon in parallel, capped.** Launch 2–4 recon agents simultaneously for independent research angles, in a single turn. Don't exceed 5 — sub-agent-heavy workflows cost several times the tokens of a single thread (Anthropic has cited ~7x). Each recon tasking specifies: the question, where to look, and "return conclusions with source URLs, not raw dumps."

**3. Build against a written spec.** Give `builder` the integrated plan, not the raw research. Builder reports back a summary of what changed and how it was tested — if it can't state how it verified its work, it isn't done.

**4. Verification gate — mandatory for real-world deliverables.** Before any factual claim, statistic, ranking, superlative, or "current status" statement ships in a deliverable the user will actually use (resume, official document, report, financial analysis, interview prep), task `redcell` to attack it. Redcell returns per-claim verdicts: CONFIRMED (primary source found), DISPUTED (contradicting evidence), or UNVERIFIABLE. Anything not CONFIRMED gets flagged to the user or removed — never silently kept. For the highest-stakes claims, run two independent redcell passes and require agreement.

**5. Canonical facts are ground truth.** If the project root or `~/.claude/` contains a `FACTS.md` (or the tasking references a canonical-facts file), both `builder` and `redcell` treat it as authoritative and flag any output that contradicts it. This is how project-specific truth (correct employer stats, product names, dates) survives across sessions.

**6. Quartermaster for the boring parts.** File moves, renames, directory restructures, format conversions, cleanup. It runs dry-run first and shows the plan before touching anything destructive.

**7. Commander integrates and decides.** Synthesize agent results in the main thread. Conflicting recon findings are resolved by evidence quality (primary > secondary), or by another targeted recon pass — not by picking the answer that sounds better.

## Standard plays

**Research sweep** — question with multiple independent angles:
1. Split into 2–4 angles → parallel recon
2. Commander synthesizes
3. Redcell attacks the synthesis' load-bearing claims
4. Deliver with confidence labels on anything not CONFIRMED

**Build-and-verify** — code or document production:
1. Plan in main thread (use Plan Mode for code)
2. Recon fills knowledge gaps (current APIs, versions, formats)
3. Builder implements against the spec
4. Redcell reviews output against spec + FACTS.md
5. Commander does final pass and delivers

**Deliverable QA** — user hands you something already written:
1. Redcell extracts and attacks every factual claim
2. Recon chases anything UNVERIFIABLE
3. Report a claims table: claim → verdict → source

## When NOT to deploy

- Single-file, single-question, or sub-100-line tasks — the main thread alone is faster and several times cheaper
- Tasks the user wants to watch step-by-step
- When the user is on a tight token budget — say so and offer the single-thread version
- Never spawn agents just to look busy; every agent tasking must have a job the main thread genuinely shouldn't do itself

## Failure handling

- Agent returns garbage or stalls → re-task once with a tighter prompt; if it fails again, do that piece in the main thread and note it
- Recon agents disagree → treat as a signal, not noise; the disagreement itself goes in the report if unresolved
- Redcell disputes something the user asserted → surface it plainly with the evidence; the user decides

## Role cards (emulation fallback)

Compact versions of the agent roles, for environments without custom sub-agents. The full definitions live in the plugin's `agents/` directory and are authoritative in Claude Code.

**recon** — Answer one focused research question with evidence; primary sources over blogs; every claim carries a source URL and a HIGH/MEDIUM/LOW confidence label; report conflicts explicitly; "not found" is a valid answer — never fill gaps with plausible guesses. Report: Question / Answer (2–5 sentences) / Evidence / Caveats, under ~300 words.

**builder** — Build exactly to the given spec; read FACTS.md first if present and stop on any spec-vs-facts conflict; verify your own work before reporting done (run it, test it, or re-read against spec point by point); minimal scoped changes; dry-run or backup before anything destructive. Report: Built / Verified (exactly how) / Assumptions / Flags.

**redcell** — Try to disprove the material: extract every checkable claim, search for the counter-case (not just confirmation), superlatives require a primary source, a single secondary source never confirms a load-bearing claim, FACTS.md is ground truth over the web. Verdicts per claim: CONFIRMED (cited) / DISPUTED (cite the contradiction) / UNVERIFIABLE (state what you searched). Bottom line: ship / fix-then-ship / do not ship.

**quartermaster** — File logistics only: dry-run plan (source → destination) before any move/rename/delete; "delete" means a dated staging directory unless hard deletion is explicitly authorized; on collisions, rename and flag rather than overwrite; verify counts after batch operations.
