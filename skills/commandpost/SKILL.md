---
name: commandpost
description: Command layer for all multi-agent operations — enforces the model tier structure (top-tier commander in the main conversation, Sonnet-class agents as hands, Haiku-class for chores), handles commander succession when the top model is unavailable (Opus → Sonnet), and runs the lessons-learned loop that makes every future session smarter. Use this skill whenever the user mentions commandpost, model tiering, commander doctrine, AAR, after-action review, lessons learned, "log that lesson", operations log, or asks which model should run what. Also consult it at the start of any fireteam or council operation, and when setting up or troubleshooting the commandpost hooks.
---

# Commandpost — Tier Structure, Succession, and the Lessons Loop

## Purpose

Multi-agent work has three tiers of mind and one accumulating asset:

| Tier | Role | Model | Current occupant |
|---|---|---|---|
| **Commander** | Main conversation — judgment, planning, integration, final checks | `opus` alias (succession below) | Opus 4.8 |
| **Hands** | Parallel sub-agents — research, implementation, verification | `sonnet` alias | Sonnet 5 |
| **Chores** | Light mechanical work — file ops, formatting, logging | `haiku` alias | Haiku 4.5 |

The accumulating asset is `~/.claude/commandpost/LESSONS.md` — an append-only after-action log that every future session reads at startup. Models get replaced; the lessons transfer.

## Commander succession

The commander seat goes to the highest-capability model available, in this order: **opus → sonnet.** Aliases, not pinned IDs, so the chain survives version bumps (opus currently resolves to Opus 4.8, sonnet to Sonnet 5).

Succession rules:

1. **Check the seat.** The SessionStart hook injects the current model when Claude Code provides it. If it doesn't, and the operation is consequential, run `/model` to check and prefer opus.
2. **The doctrine binds the seat, whoever holds it.** The commander runs `~/.claude/commandpost/commander-doctrine.md` — written by Fable 5 for exactly this arrangement. Read it before the first delegation of any significant operation and treat Section 10's countermeasures as standing orders, not suggestions; they exist because implicit judgment is what thins out below the top tier.
3. **Hands and chores tiers don't change** with commander succession. Agent files already use aliases.
4. **A Sonnet-seat commander** should tell the user judgment-heavy calls will be more procedural and offer to defer major decisions to a session on a higher tier.

## The lessons loop (AAR)

This is how the system gets better as it runs.

**Read:** The SessionStart hook injects the most recent lessons automatically. At the start of any significant multi-agent operation, also skim the full `~/.claude/commandpost/LESSONS.md` for entries tagged with the relevant domain.

**Write:** After any significant multi-agent operation — success or failure — append an AAR entry. One entry per lesson, terse, in this exact format:

```
- [YYYY-MM-DD] [domain] What happened, one sentence. RULE: the standing rule going forward, one sentence.
```

Domains: `delegation`, `verification`, `facts`, `tooling`, `planning`, `user-pref`. What qualifies as a lesson: anything that would change how the next operation is run. What doesn't: routine success, trivia. Ask the user before logging anything sensitive.

**Prune:** If LESSONS.md exceeds ~60 entries, propose a consolidation pass to the user — merge duplicates, promote recurring lessons into the doctrine itself, archive the rest to `LESSONS-archive.md`. Lessons that graduate into the doctrine are the system working as designed.

## Hooks

Two hooks ship with the warfighter plugin (`hooks/hooks.json`) and register automatically when the plugin is enabled — no settings.json editing:

- **SessionStart** → `scripts/sessionstart.sh` — detects the commander model when available, injects tier status, the doctrine pointer, and the tail of LESSONS.md as session context. This is what makes the doctrine ambient instead of something that must be remembered. On first run it also self-initializes `~/.claude/commandpost/`: seeds LESSONS.md and the user's editable doctrine copy from the plugin, never overwriting existing files — both are the user's accumulating assets and survive plugin updates.
- **SubagentStop** → `scripts/subagentstop.sh` — appends every sub-agent completion (timestamp, agent type, session) to `~/.claude/commandpost/operations.log`. Silent audit trail; never blocks.

Hooks run synchronously, so both scripts are deliberately trivial (<50ms) and exit 0 on any error — a broken hook must never block a session. Claude Code may ask for approval of plugin hooks on install; these two are the scripts described above, nothing else.

## Setup and verification

Nothing to deploy — installing the warfighter plugin registers the agents, skills, and hooks. After install, restart Claude Code (or run `/reload-plugins`) once. Verify: the next session opens with a WARFIGHTER COMMANDPOST context block, `~/.claude/commandpost/LESSONS.md` exists, and `~/.claude/commandpost/operations.log` grows after any sub-agent run.

The doctrine's canonical, editable home is `~/.claude/commandpost/commander-doctrine.md` (seeded from the plugin on first session). Promote recurring lessons into that copy — plugin updates will not overwrite it.

## The warfighter stack

**Commandpost governs · council decides · fireteam executes.** Any operation run under fireteam (research/build/verify) or council (multi-perspective deliberation) inherits this tier structure and owes an AAR entry if it produced a lesson. The doctrine applies equally to ad-hoc sub-agent use outside those skills.

## If not in Claude Code

No hooks, no persistent agents. Still apply the tier doctrine conceptually, read/write lessons if a filesystem is available, and follow the commander doctrine directly.
