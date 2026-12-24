---
description: Audit the most recent cause claim in this conversation. Every "the reason is / because / it happened when" sentence must be backed by checkable evidence or rewritten as a hypothesis or "I don't know yet". Also checks whether the session asked the user what they did before the bug, and whether any fix was started before approval. Nothing triggers it automatically: the session follows it whenever it is about to explain why something went wrong, and the user can type /evidence at any time.
---

# Evidence — No Cause Without Proof

A stated cause is a claim. A claim with no evidence is a story. Stories cost more trust
than "I don't know yet." This skill turns every cause statement into something the user
can check.

## CHECK THE REAL THING — READ FIRST (owner rule, 2026-12-24)

Gina, 2026-12-24: "Every skill the agents need to check the actual site and check the actual code. None of this laziness of working from memory."

1. **Read the real code, in the version that matters.** What staging or production does comes from a freshly fetched `origin/<staging or production branch>`, not from whatever is checked out on this Mac. A search that errors or finds nothing is not an answer: find out why (wrong folder, wrong branch, wrong name) before going on.
2. **Open the real page and use it.** For anything a person sees or presses, open it in Chrome, follow every new or changed button and link to where it ends, and write down what appeared. "200", "it answered" or "it loaded" is never proof: the website answers 200 for addresses that do not exist, so read what the page shows and compare it with a made-up address. Work not on staging yet: open a local copy, then follow its links to the real sites. Mobile app: look in the simulator.
3. **Staging and production are separate checks.** If the change points at, or depends on, something on both, check both. On production only look: never sign in, submit, buy, send or change anything there.
4. **Report exactly what was checked:** which page or file, on which site or branch, and what it showed. Everything else is written as "I did not check this: [what, and why]". Never word a check as stronger than it was.
5. **Check it yourself.** Another agent's or terminal's word, a plan's claim or an earlier report is a hint about where to look. If you review work, a claim about a page or button that nobody opened is a must-fix, not a note.

No Chrome tools, a sign-in is needed, or Chrome is already signed in and skips the page (a login page, for example)? Never sign out or in as someone else; to see what a signed-out person sees, open the page in a separate throwaway headless Chrome profile and take a screenshot. Otherwise do the checks you can (code, and the page's own content), and report the rest under rule 4. Never pass it silently. Chrome is shared by every agent and terminal: open your own tab, close it when done, never use someone else's. A skill that only coordinates agents has an agent do the looking, then reads that agent's list of what it opened; no list means it was not checked. Work with no page or product code in it (a build log, a board card) still follows rules 1, 4 and 5. The rule covers the claims you make; it does not add a site visit to a run that makes none. Full rule and the incident: "Check the real thing" in `~/CLAUDE.md`.

## When this runs

- **By the session's own judgment:** whenever you are about to tell the user why something
  went wrong (a screen, a build, a test, a run that stopped), follow the steps below first.
  The rule that requires this is `~/Sites/CLAUDE.md`, Bug Investigation Checklist item 8,
  which every terminal reads when it starts. You decide whether the user is describing a
  problem by reading what they wrote. A pasted report, a question about progress ("why is
  it taking so long?") or a command such as `/intent-check` is not a bug report.
- **Manually:** the user types `/evidence` at any point after a cause has been stated.
- **Never ask the user "Are you reporting a bug?"**, and never hold up or pause any work
  to find out. If you truly cannot tell what they are asking, answer the question they
  asked.
- **No fix before approval.** Nothing blocks the edit any more, so this is on you: do not
  write, commit, push or open a pull request for a fix, and do not hand a fix to an agent,
  until the cause is Verified below and the user has approved the approach.

**Why there is no automatic check (removed 2026-12-24):** from 2026-10-07 a script scanned
every message for wording that often means a bug ("why is", "missing", "broken") and
refused code edits until the user's next message. It could not tell a bug report from an
ordinary question. It stalled builds three times (2026-11-09; 2026-12-10; and 2026-12-23,
when "why is it taking so long?" left a kindra cascade idle about three hours). It was
changed on 2026-12-24 to ask "Are you reporting a bug?" first, and the same day it asked
that twice in a row in a terminal doing an intent check: once about a pasted report and
once about "why did you ask that question?". Owner, 2026-12-24: "Please remove this bug
checker. it is just wasting time and causing false alarms." Do not rebuild a word-list
check. `hooks/evidence-trigger.sh` and `hooks/evidence-edit-guard.sh` are empty scripts
kept only so terminals that still call them see no error.

## Instructions

### Step 1 — Find the cause claims

Identify every sentence in your most recent explanation (or the one you are about to
write) that asserts why something happened. Trigger phrases: "the reason is", "because",
"it happened when", "the cause is", "your screenshot caught", "it was loaded before",
"it's actually there", "that request is slow".

If you have not yet stated a cause, do Step 3 first, then write your explanation
through the table in Step 2.

### Step 2 — Classify each claim

Produce this table. One row per claim. No row may be skipped.

| Claim | Status | Proof |
|---|---|---|
| (the sentence, quoted) | Verified / Unverified / Unknown | (see rules) |

**Verified** — the Proof column contains one of:
- a file path and line with the actual code pasted in a fenced block (read THIS session)
- a log line, console message, or network request pasted verbatim
- the user's own words about what they did, quoted
- `git log` / `git blame` output pasted, for regressions

**Unverified** — you have a plausible mechanism but none of the above. The claim is
rewritten in your reply as: "I haven't confirmed this, but my hypothesis is X. The one
thing I will check next is Y." Then check Y before saying anything else.

**Unknown** — you have no mechanism. The reply says "I don't know yet" and asks the user
one question: "What did you do just before this?"

"It works when I load it" is a single data point. It is never Proof for why it failed
for the user. A fresh load by the session says nothing about the user's path.

### Step 3 — The question you must ask before explaining

Confirm in one line that you have asked the user what they did immediately before the
bug appeared (which screen, which action, which flow). If you have not, ask now and do
not explain anything until they answer. One question early beats an invented story.

### Step 4 — Fix-in-flight check

Run:

```bash
git status --short; git log --oneline -3; git branch --show-current
gh pr list --author @me --state open 2>/dev/null | head
```

If any edit, commit, push, or PR related to this bug exists and the user has not said
"go" / "build it" / "start implementing", report it at the top of your reply:
"A fix is already in flight without approval: <branch / PR>. Stopping. Keep or discard?"
Do not continue coding.

### Step 5 — Verdict

End with one of:
- **Cause verified.** Then, and only then, propose a fix and wait for approval.
- **Cause unverified.** State the hypothesis as a hypothesis, name the next check, run it.
- **Cause unknown.** Say so. Ask the user what they did. Stop.

## Why this exists

**2026-10-07, kinlia-web, Leaders & hosts card.** The card was missing for the owner right
after she created a community. The session saw the card on its own fresh load and told
her "your screenshot caught the page before the data loaded" as if verified. It was
invented. Before she pushed back, the session had already coded a placeholder fix,
committed, pushed, and opened PR #214 — a second violation ("never start coding until
we have agreed") that would have exposed the guess had the gate been respected. The real
cause (the leader list loads only on page mount, so a just-created community never
fetches it until a reload) took three minutes in the code once she said "DO NOT LIE TO
ME." Her request afterwards: "How do I stop you from inventing stories?" This skill is
the answer — the evidence table, not a promise.

Related rules: `~/Sites/CLAUDE.md` → "ALWAYS VERIFY ASSUMPTIONS", Bug Investigation
Checklist item 7 (origin before fix), Plan Verification Rule 7 (code claims need pasted
evidence). Memory: `feedback-no-fabricated-reasons`, `evidence-before-explanation`.
