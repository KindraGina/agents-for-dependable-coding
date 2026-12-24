#!/bin/bash
# UserPromptSubmit hook: the first half of the evidence gate. The second half is
# evidence-edit-guard.sh (PreToolUse Edit|Write), which reads the flag file written here.
#
# How it works since 2026-12-24 (ASK FIRST):
#   1. A message that LOOKS like a bug report does not lock anything on its own word list.
#      It sets the flag to "asked" and tells the session to ask the user one plain question:
#      "Are you reporting a bug?"
#   2. The user's next message is the answer.
#        yes            -> flag becomes "confirmed" and the /evidence rule is injected.
#        no / anything  -> flag removed. Nothing is locked.
#        looks like a bug report again, with no yes or no -> asked again.
#   3. While the flag is "confirmed", the message after that is the approval and clears it
#      (unless it looks like a bug report itself, which keeps it, as before).
#   While the flag is "asked" or "confirmed", evidence-edit-guard.sh refuses app-code edits
#   by the MAIN conversation only. Background agents are never refused.
#
# Why (2026-12-23, kindra membership cascade): the owner typed "why is it taking so long?"
# during a build. "why is" was on the word list, the flag was set, the plan-coder's first
# edit was refused and the run sat about three hours. Her "hello?" cleared it; her next
# message, "omg.. why did you stop working?", set it again ("why did"). Owner, 2026-12-24:
# "It sahould ask me.. is there a bug or something. to confirm a bug report."
#
# The flag file holds one word: asked | confirmed. A file holding anything else (the old
# format was a timestamp) is read as "confirmed", so sessions open during the change behave
# as they did.
# Backed up in ~/claude-pipeline-agents/hooks; referenced from ~/.claude/settings.json.
# Test: bash ~/claude-pipeline-agents/tests/evidence-hooks-test.sh
# Widen the pattern list whenever a guessed cause slips past it (2026-10-07).
input=$(cat)
prompt=$(printf '%s' "$input" | jq -r '.prompt // ""' 2>/dev/null)
session_id=$(printf '%s' "$input" | jq -r '.session_id // "nosession"' 2>/dev/null)
flag="${TMPDIR:-/tmp}/claude-evidence-${session_id}.flag"
# Agent "finished" notices also arrive here as prompts, but they are not the user talking.
# They must not set the flag (their text says "missing", "broken"...) and must not clear it
# (that would lift the gate with no reply from the user).
# Why (2026-11-09, null-timezone cascade): 20 of 40 notices set the flag and edits were
# refused 3 times; the notices with no keyword silently cleared it.
# A helper agent's report to the session that launched it arrives the same way, opening
# "Another Claude session sent a message:" and then an <agent-message from=...> tag.
# Why (2026-12-10, kinlia-web product-checkout waterfall): three such reports set the flag in
# the minute before the plan-coder's edits were refused; five review fixes were left undone.
# Since late 2026 a notice can also arrive wrapped in a <system-reminder> block.
case "$prompt" in
  '<task-notification>'*) exit 0 ;;
  '<system-reminder>'*'<task-notification>'*) exit 0 ;;
  'Another Claude session sent a message:'*'<agent-message from='*) exit 0 ;;
esac
# Scan what the user typed, not text they pasted: a pasted report saying "missing" is not a
# bug report. A message that is ONLY a paste (e.g. a bare error log) is scanned whole.
typed=$(printf '%s' "$prompt" | perl -0pe 's/<pasted_content\b[^>]*>.*?<\/pasted_content\b[^>]*>//gs')
[ -n "$(printf '%s' "$typed" | tr -d '[:space:]')" ] || typed="$prompt"
pattern='what happened to|why (is|isn.t|did|does|doesn.t|are|aren.t|was|were)|missing|not showing|not appear|disappear|broken|doesn.t work|does not work|stopped working|went wrong|not working|no longer|used to'

state=none
if [ -f "$flag" ]; then
  state=$(tr -d '[:space:]' < "$flag")
  [ "$state" = "asked" ] || state=confirmed
fi

looks_like_bug=no
echo "$typed" | grep -qiE "$pattern" && looks_like_bug=yes

# The first words of the reply, lower case, leading spaces and punctuation dropped. Only used
# to read the answer to "Are you reporting a bug?". The owner types fast, so common slips
# ("yess", "yea") count. "no longer ..." is the start of a bug report, not a "no".
first=$(printf '%s' "$typed" | tr '[:upper:]' '[:lower:]' | tr '\n' ' ' | sed -E 's/^[^a-z]+//')
answer=unclear
if printf '%s' "$first" | grep -qE '^(no|nope|nah|not a bug|not really)([^a-z]|$)' \
   && ! printf '%s' "$first" | grep -qE '^no longer'; then
  answer=no
elif printf '%s' "$first" | grep -qE '^(y|ya|yea|yeah|yep|yup|yes+|yse|correct|it is|there is|bug|a bug|its a bug|it.s a bug)([^a-z]|$)'; then
  answer=yes
fi

ask() {
  printf 'asked' > "$flag"
  cat <<'JSON'
{"hookSpecificOutput":{"hookEventName":"UserPromptSubmit","additionalContext":"POSSIBLE BUG REPORT (auto-detected from the wording; this may be wrong). Do two things in your reply. (1) Answer what the user actually asked. (2) Ask them one plain yes-or-no question, as the last line of your reply, in full words: \"Are you reporting a bug? Please answer yes or no.\" Say in one sentence why you are asking (some wording in their message is on a list that often means a bug). Until they answer, code edits by this main conversation are held by evidence-edit-guard.sh. Background agents are NOT held: do not stop, pause or wait on any build, review or agent that is running, and keep starting the next steps of a run as usual. Do not state a cause for any problem and do not start a fix until they answer."}}
JSON
}

confirm() {
  printf 'confirmed' > "$flag"
  cat <<'JSON'
{"hookSpecificOutput":{"hookEventName":"UserPromptSubmit","additionalContext":"EVIDENCE RULE (the user has just confirmed they are reporting a bug): Before you state ANY cause for this problem, follow ~/.claude/skills/evidence/SKILL.md. Ask what the user did just before the bug. Build the Claim / Status / Proof table. Every cause must be Verified (pasted code, log, request, or the user's words), or rewritten as 'I haven't confirmed this' with the next check named, or 'I don't know yet'. A fresh load that works for you is NOT proof of why it failed for the user. Do not write, commit, or open a PR for a fix until the user approves, and do not launch an agent to write the fix for you either. App-code edits by this main conversation are blocked by evidence-edit-guard.sh until the user's next message. A build run that was already going before this bug report carries on; its agents are not blocked."}}
JSON
}

case "$state" in
  asked)
    if [ "$answer" = "no" ]; then rm -f "$flag"
    elif [ "$answer" = "yes" ]; then confirm
    elif [ "$looks_like_bug" = "yes" ]; then ask
    else rm -f "$flag"
    fi
    ;;
  confirmed)
    if [ "$looks_like_bug" = "yes" ]; then confirm; else rm -f "$flag"; fi
    ;;
  *)
    if [ "$looks_like_bug" = "yes" ]; then ask; else rm -f "$flag"; fi
    ;;
esac
exit 0
