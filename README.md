# Warfighter

Multi-agent command stack for Claude Code.

**Commandpost governs · council decides · fireteam executes.**

| Layer | Skill | What it does | Agents |
|---|---|---|---|
| Govern | `commandpost` | Model tiering (commander/hands/chores), commander doctrine + Opus→Sonnet succession, lessons-learned (AAR) loop, session + audit hooks | — |
| Decide | `council` | Hierarchical multi-perspective deliberation: Frame → Diverge → Converge → Decide, with independent minds and typed conflict resolution | framer, axiom, skeptic, operator, weaver, adversary, synthesist |
| Execute | `fireteam` | Parallel research, spec-driven builds, adversarial fact verification, file logistics with dry-run defaults | recon, builder, redcell, quartermaster |

## Tier structure

| Tier | Role | Model |
|---|---|---|
| Commander | Main conversation — judgment, planning, integration, final checks | `opus` (Opus 4.8), fallback `sonnet` |
| Hands | Parallel sub-agents — research, implementation, verification | `sonnet` alias (Sonnet 5) |
| Chores | Light mechanical work | `haiku` alias (Haiku 4.5) |

Aliases track the newest model in each class, so the stack upgrades itself across model generations. The commander doctrine — written by Fable 5 for the Opus seat — binds whoever commands; the SessionStart hook flags it when the session is running below the Opus tier.

## Install

From a local copy:

```
/plugin marketplace add /path/to/warfighter
/plugin install warfighter@warfighter-ops
```

From GitHub (after pushing this directory as a repo):

```
/plugin marketplace add <your-username>/warfighter
/plugin install warfighter@warfighter-ops
```

For development/testing without installing:

```
claude --plugin-dir /path/to/warfighter
```

Restart Claude Code (or run `/reload-plugins`) after install. Approve the two hooks when prompted — they are `scripts/sessionstart.sh` (tier status + lessons into session context; seeds `~/.claude/commandpost/` on first run) and `scripts/subagentstop.sh` (appends agent completions to `~/.claude/commandpost/operations.log`). Both exit 0 on any error and never block a session.

## Verify

Next session should open with a **WARFIGHTER COMMANDPOST** context block. `~/.claude/commandpost/` should contain `LESSONS.md` and your editable `commander-doctrine.md`. After any sub-agent run, `operations.log` grows.

## User-owned files (survive plugin updates; never overwritten)

- `~/.claude/commandpost/LESSONS.md` — append-only AAR log, injected into every session
- `~/.claude/commandpost/commander-doctrine.md` — the doctrine; promote recurring lessons into it

## Quick start

- "Convene the council on <decision>" → framed questions, independent perspectives, synthesized options with dissent
- "Run this with the fireteam" / "red team this deliverable" → parallel recon, spec-driven build, redcell verification gate
- "Log that lesson" → AAR entry appended to LESSONS.md
- Drop a `FACTS.md` in a project root → builder and redcell treat it as ground truth
