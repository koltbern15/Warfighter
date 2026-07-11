#!/usr/bin/env bash
# warfighter SessionStart hook — stdout becomes session context Claude can see.
# $1 = plugin root (passed by hooks.json via ${CLAUDE_PLUGIN_ROOT}).
# Self-initializes ~/.claude/commandpost/ on first run (seeds only; never overwrites),
# detects the commander model when provided, injects tier status + doctrine pointer
# + recent lessons. Always exits 0; must never block a session.
set -u
PLUGIN_ROOT="${1:-${CLAUDE_PLUGIN_ROOT:-}}"
CP_DIR="$HOME/.claude/commandpost"
SEED_DIR="$PLUGIN_ROOT/skills/commandpost"

# --- Self-init: seed user-owned assets if missing (never overwrite) ---
mkdir -p "$CP_DIR" 2>/dev/null || true
if [ -n "$PLUGIN_ROOT" ]; then
  [ -e "$CP_DIR/LESSONS.md" ] || cp "$SEED_DIR/assets/LESSONS.md" "$CP_DIR/LESSONS.md" 2>/dev/null || true
  [ -e "$CP_DIR/commander-doctrine.md" ] || cp "$SEED_DIR/references/commander-doctrine.md" "$CP_DIR/commander-doctrine.md" 2>/dev/null || true
fi

# --- Resolve a working Python (python3 may be a non-functional Windows Store stub) ---
PY=""
for _py in python3 python py; do
  if command -v "$_py" >/dev/null 2>&1 && "$_py" -c '' >/dev/null 2>&1; then
    PY="$_py"; break
  fi
done

# --- Model detection from hook stdin JSON (model field not guaranteed) ---
INPUT="$(cat 2>/dev/null || true)"
if [ -n "$PY" ]; then
  MODEL="$(printf '%s' "$INPUT" | "$PY" -c '
import sys, json
try:
    d = json.load(sys.stdin)
    m = d.get("model")
    if isinstance(m, dict):
        print((m.get("display_name") or m.get("id") or "").strip())
    elif isinstance(m, str):
        print(m.strip())
    else:
        print("")
except Exception:
    print("")
' 2>/dev/null || echo "")"
else
  MODEL=""
fi

LOWER="$(printf '%s' "$MODEL" | tr '[:upper:]' '[:lower:]')"

echo "## WARFIGHTER COMMANDPOST"
case "$LOWER" in
  *opus*)
    echo "Commander seat: $MODEL — command tier. Tier structure: hands=sonnet, chores=haiku."
    echo "Doctrine: $CP_DIR/commander-doctrine.md — Section 10 countermeasures are standing orders for any multi-agent operation." ;;
  *fable*)
    echo "Commander seat: $MODEL — above-baseline tier. Tier structure unchanged: hands=sonnet, chores=haiku. Doctrine: $CP_DIR/commander-doctrine.md." ;;
  *sonnet*|*haiku*)
    echo "Commander seat: $MODEL — below commander tier. SUCCESSION ACTIVE: for judgment-heavy or multi-agent work, suggest the user run /model and select opus. If proceeding, follow $CP_DIR/commander-doctrine.md strictly, Section 10 especially." ;;
  "")
    echo "Commander seat: model not reported this session. If this operation is consequential, verify tier via /model (prefer opus > sonnet)."
    echo "Doctrine: $CP_DIR/commander-doctrine.md — read before any multi-agent operation." ;;
  *)
    echo "Commander seat: $MODEL (unrecognized tier). Doctrine applies: $CP_DIR/commander-doctrine.md — succession order opus > sonnet." ;;
esac

if [ -s "$CP_DIR/LESSONS.md" ]; then
  echo ""
  echo "Recent lessons (full log: $CP_DIR/LESSONS.md — append AAR entries after significant operations):"
  grep '^- \[' "$CP_DIR/LESSONS.md" | tail -n 5
fi

exit 0
