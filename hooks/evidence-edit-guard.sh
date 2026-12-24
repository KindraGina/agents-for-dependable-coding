#!/bin/bash
# PreToolUse hook (matcher Edit|Write): while this session's evidence flag is set, refuse
# edits to application code made by the MAIN conversation. The flag is written by
# evidence-trigger.sh and holds one word:
#   asked      the user's message looked like a bug report and the session has been told to
#              ask "Are you reporting a bug?". Held until they answer.
#   confirmed  they answered yes. Held until their next message, which is the approval.
# Docs, plans and memory stay editable so the session can still write up findings.
#
# Background agents are never refused (2026-12-24). A tool call made inside an agent carries
# an `agent_id` field; a call by the main conversation does not. Why: on 2026-12-23 the
# owner asked "why is it taking so long?" during a kindra cascade, the flag was set, and the
# plan-coder agent's first edit was refused; the run sat about three hours. It was the third
# such stall (2026-11-09, 2026-12-10). The incident this gate exists for (2026-10-07,
# Leaders & hosts / PR #214) was the main conversation coding a fix on a guess.
# Honest limits: (1) this only covers the Edit and Write tools; a session can still change
# files through Bash (sed, heredocs). (2) A main conversation could hand a guessed fix to an
# agent; evidence-trigger.sh tells it not to, but nothing here stops it. A strong nudge, not
# a wall.
# Test: bash ~/claude-pipeline-agents/tests/evidence-hooks-test.sh
input=$(cat)
session_id=$(printf '%s' "$input" | jq -r '.session_id // "nosession"' 2>/dev/null)
file_path=$(printf '%s' "$input" | jq -r '.tool_input.file_path // ""' 2>/dev/null)
agent_id=$(printf '%s' "$input" | jq -r '.agent_id // ""' 2>/dev/null)
flag="${TMPDIR:-/tmp}/claude-evidence-${session_id}.flag"
[ -f "$flag" ] || exit 0
[ -z "$agent_id" ] || exit 0
case "$file_path" in
  */docs/*|*/.claude/*|*/memory/*|*.md) exit 0 ;;
esac
state=$(tr -d '[:space:]' < "$flag")
if [ "$state" = "asked" ]; then
  reason="EVIDENCE GATE: the user's last message may be a bug report and they have not yet answered \\\"Are you reporting a bug?\\\". Ask them that question now if you have not. No app-code edits by the main conversation until they answer. Background agents are not affected; do not stop any running build."
else
  reason="EVIDENCE GATE: the user confirmed a bug report and has not replied since. No app-code edits until they approve an approach (Sites/CLAUDE.md: never start coding until we have agreed). State the verified cause, propose the fix, and wait."
fi
case "$file_path" in
  */src/*|*/lib/*|*/app/*|*/components/*|*/pages/*|*/priv/*|*/config/*|*/test/*|*/__tests__/*)
    cat <<JSON
{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"$reason Blocked: $file_path"}}
JSON
    ;;
esac
exit 0
