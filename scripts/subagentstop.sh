#!/usr/bin/env bash
# commandpost SubagentStop hook — appends every sub-agent completion to the
# operations log. Silent audit trail; never blocks, always exits 0.
set -u
CP_DIR="$HOME/.claude/commandpost"
LOG="$CP_DIR/operations.log"
mkdir -p "$CP_DIR" 2>/dev/null || exit 0

INPUT="$(cat 2>/dev/null || true)"
LINE="$(printf '%s' "$INPUT" | python3 -c '
import sys, json, datetime
try:
    d = json.load(sys.stdin)
    ts = datetime.datetime.now().isoformat(timespec="seconds")
    agent = d.get("agent_type") or "unknown"
    aid = (d.get("agent_id") or "")[:12]
    sid = (d.get("session_id") or "")[:12]
    print(f"{ts} agent={agent} id={aid} session={sid}")
except Exception:
    print("")
' 2>/dev/null || echo "")"

[ -n "$LINE" ] && echo "$LINE" >> "$LOG"

# Rotation: keep the log bounded (~2000-line trigger, retain last 1000)
if [ -f "$LOG" ]; then
  COUNT=$(wc -l < "$LOG" 2>/dev/null || echo 0)
  if [ "$COUNT" -gt 2000 ]; then
    tail -n 1000 "$LOG" > "$LOG.tmp" 2>/dev/null && mv "$LOG.tmp" "$LOG" 2>/dev/null || rm -f "$LOG.tmp"
  fi
fi
exit 0
