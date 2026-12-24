#!/bin/bash
# Tests for hooks/evidence-trigger.sh and hooks/evidence-edit-guard.sh (the evidence gate).
# Run: bash ~/claude-pipeline-agents/tests/evidence-hooks-test.sh
# Uses its own temporary folder for flag files, so it never touches a live session's flag.
repo="$(cd "$(dirname "$0")/.." && pwd)"
trigger="${repo}/hooks/evidence-trigger.sh"
guard="${repo}/hooks/evidence-edit-guard.sh"
export TMPDIR="$(mktemp -d)/"
sid="test-session"
flag="${TMPDIR}claude-evidence-${sid}.flag"
pass=0; fail=0

say() { jq -n --arg p "$1" --arg s "$sid" '{prompt:$p, session_id:$s}' | bash "$trigger"; }
state() { if [ -f "$flag" ]; then cat "$flag"; else echo none; fi; }
edit() { # $1 = file path, $2 = agent id or empty
  if [ -n "$2" ]; then
    jq -n --arg f "$1" --arg s "$sid" --arg a "$2" '{session_id:$s, agent_id:$a, agent_type:"plan-coder", tool_input:{file_path:$f}}' | bash "$guard"
  else
    jq -n --arg f "$1" --arg s "$sid" '{session_id:$s, tool_input:{file_path:$f}}' | bash "$guard"
  fi
}
check() { # $1 = name, $2 = expected, $3 = actual
  if [ "$2" = "$3" ]; then pass=$((pass+1)); echo "ok   $1"
  else fail=$((fail+1)); echo "FAIL $1 (expected: $2, got: $3)"; fi
}
decision() { if printf '%s' "$1" | grep -q '"permissionDecision":"deny"'; then echo deny; else echo allow; fi; }
reset() { rm -f "$flag"; }

# --- The 2026-12-23 incident, message by message ---
reset
out=$(say "why is it taking so long?")
check "status question sets asked, not confirmed" asked "$(state)"
check "status question tells the session to ask" yes "$(printf '%s' "$out" | grep -q 'Are you reporting a bug' && echo yes || echo no)"
check "the output is valid JSON" yes "$(printf '%s' "$out" | jq -e . >/dev/null 2>&1 && echo yes || echo no)"
check "agent edit is allowed while asked" allow "$(decision "$(edit /x/kindra/lib/kindra/a.ex agent-1)")"
check "main edit is held while asked" deny "$(decision "$(edit /x/kindra/lib/kindra/a.ex "")")"
check "held-edit output is valid JSON" yes "$(edit /x/kindra/lib/kindra/a.ex "" | jq -e . >/dev/null 2>&1 && echo yes || echo no)"
say "hello?" >/dev/null
check "'hello?' clears the flag" none "$(state)"
say "omg.. why did you stop working?" >/dev/null
check "'why did you stop working?' asks again" asked "$(state)"
say "no" >/dev/null
check "'no' clears the flag" none "$(state)"
check "main edit is allowed with no flag" allow "$(decision "$(edit /x/kindra/lib/kindra/a.ex "")")"

# --- A real bug report ---
reset
say "the leaders card is missing after i create a community" >/dev/null
check "real bug report sets asked" asked "$(state)"
out=$(say "yes")
check "'yes' confirms" confirmed "$(state)"
check "'yes' injects the evidence rule" yes "$(printf '%s' "$out" | grep -q 'EVIDENCE RULE' && echo yes || echo no)"
check "main edit is blocked while confirmed" deny "$(decision "$(edit /x/kinlia-web/src/a.tsx "")")"
check "agent edit is allowed while confirmed" allow "$(decision "$(edit /x/kinlia-web/src/a.tsx agent-1)")"
check "docs stay editable while confirmed" allow "$(decision "$(edit /x/kinlia-web/docs/plans/p.md "")")"
say "go ahead" >/dev/null
check "the next message is the approval and clears it" none "$(state)"

# --- Answers typed the way a person types them ---
for a in "Yes." "yess it is" "yeah" "yep a bug" "y" "YES!!" " yes please" "bug"; do
  reset; say "the page is broken" >/dev/null; say "$a" >/dev/null
  check "answer '$a' confirms" confirmed "$(state)"
done
for a in "no" "No, just asking" "nope" "nah" "not a bug"; do
  reset; say "the page is broken" >/dev/null; say "$a" >/dev/null
  check "answer '$a' clears" none "$(state)"
done
reset; say "the page is broken" >/dev/null; say "status?" >/dev/null
check "an unrelated reply clears" none "$(state)"
reset; say "the page is broken" >/dev/null; say "no longer shows the button" >/dev/null
check "'no longer ...' is not read as no; asked again" asked "$(state)"
reset; say "the page is broken" >/dev/null; say "you are too slow" >/dev/null
check "'you ...' is not read as yes" none "$(state)"

# --- While confirmed, a further bug-like message keeps it (unchanged behavior) ---
reset; say "the page is broken" >/dev/null; say "yes" >/dev/null; say "it is still not working" >/dev/null
check "bug-like message while confirmed stays confirmed" confirmed "$(state)"

# --- Notices from agents never set or clear the flag (2026-11-09, 2026-12-10) ---
reset
say "<task-notification>the build is broken and tests are missing</task-notification>" >/dev/null
check "task notice does not set the flag" none "$(state)"
say "<system-reminder>
[SYSTEM NOTIFICATION]
<task-notification>something is missing</task-notification>
</system-reminder>" >/dev/null
check "wrapped task notice does not set the flag" none "$(state)"
say "the page is broken" >/dev/null
say "<task-notification>all done</task-notification>" >/dev/null
check "task notice does not clear the flag" asked "$(state)"
say "Another Claude session sent a message: <agent-message from=\"x\">yes it is broken</agent-message>" >/dev/null
check "agent message does not answer the question" asked "$(state)"

# --- Pasted text is not scanned when the user also typed something ---
reset
say "what is this? <pasted_content id=\"a\">the card is missing and broken</pasted_content id=\"a\">" >/dev/null
check "pasted bug words with a typed question do not set the flag" none "$(state)"

# --- A flag left by the old version (a timestamp) is read as confirmed ---
reset; date +%s > "$flag"
check "old-format flag blocks a main edit" deny "$(decision "$(edit /x/kindra/lib/a.ex "")")"
say "ok" >/dev/null
check "old-format flag clears on the next message" none "$(state)"

echo
echo "${pass} passed, ${fail} failed"
[ "$fail" -eq 0 ]
