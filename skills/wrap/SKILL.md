---
description: Check if anything is outstanding in this terminal before closing it.
---

# Wrap — Can I Close This Tab?

Quick check for outstanding work in the current session so the user can close the terminal with confidence.

## Instructions

Run ALL of the following checks, then give a short verdict.

### 1. Uncommitted changes

```bash
git status --short 2>/dev/null
```

If there are staged, unstaged, or untracked files that look like real work (not build artifacts), flag them.

### 2. Stashed work

```bash
git stash list 2>/dev/null
```

Flag any stashes — they're easy to forget.

### 3. Unpushed commits

```bash
git log --oneline @{upstream}..HEAD 2>/dev/null
```

Flag commits that haven't been pushed to the remote.

### 4. Background processes started this session

```bash
jobs -l 2>/dev/null
```

Flag any running background jobs (dev servers, watchers, builds).

### 5. Unfinished conversations

Review the conversation history in this session. Flag anything where:
- A question was asked but never answered (by either side)
- A topic was raised but no decision was reached
- A plan or approach was discussed but not confirmed or acted on
- The user said "let's come back to that" or similar and it never came back
- Something was deferred ("we'll handle that later") without being tracked anywhere (plan file, TODO, etc.)

Do NOT flag things that were intentionally tabled or resolved. Only flag genuinely loose threads that still need discussion.

### 6. Active branch context

```bash
git branch --show-current 2>/dev/null
```

If on a feature branch (not main/master/develop), mention it — the user may want to remember where they left off.

### 7. Skills or agents created this session are backed up

If this session created or edited anything under `~/.claude/skills/` or `~/.claude/agents/`, resolve where it actually lives:

```bash
python3 -c "import os,sys;print(os.path.realpath(sys.argv[1]))" ~/.claude/skills/<name>/SKILL.md
```

If the resolved path does NOT start with your own `~/claude-pipeline-agents/` folder (`$HOME/claude-pipeline-agents/`), that file exists on this laptop and nowhere else. **Flag it as outstanding.** Then check the repo for uncommitted or unpushed work:

```bash
cd ~/claude-pipeline-agents && git status --short && git log --branches --not --remotes --oneline
```

**"Outside the repo" is a DEFECT, never an explanation.** Do not write "outside this repo, so nothing to commit here" and clear the session — that exact sentence is what let `/cascade-light` sit unbacked from Aug 25 to Sept 15, 2026, alongside `build-app/patterns.md` (every build-failure lesson paid for with burned EAS credits). A new skill that only exists locally is one disk failure from gone, and it is precisely the thing `/wrap` is meant to catch.

### 8. Sort every loose end into one group

First split anything that holds more than one job: a docs pull request, a staging test and a
folder cleanup are three items, even when they come from the same feature. Then put each item
in the FIRST group below that fits. An item appears once.

1. **Not from this terminal**: files, stashes, commits or branches found by checks 1 to 3 that
   this conversation did not make (stashes and shared folders show every session's work). If you
   cannot tell whose it is, put it here and say so.
2. **Waiting on you**: the next step is the owner's and is not a test. A pull request to merge,
   a question only they can answer, an OK to delete something.
3. **Merged, needs testing**: the code is merged and a check is still owed, whoever does it.
4. **Needs work in another repo**: the next step happens in a different repo from this
   terminal's, including a question another repo's code has to answer.
5. **Not finished in this terminal**: everything else that was started or promised here.

**Before putting a question or a "Decide:" item under "Waiting on you", check whether they have
already answered it**: read the owner rules in `~/Sites/CLAUDE.md` and `~/CLAUDE.md` and their
words in this conversation. If they have, it is not a decision. Write it as a bug under "Not
finished in this terminal" or "Needs work in another repo": "the code breaks their rule: <their
words>", with the fix as the next step. Also list here, as not finished, anything this terminal
built that is not yet true for a real person (the other repo's half, a switch nothing turns on),
and every refusal or limit it added that they did not ask for in the human's own words.
**Why (2026-12-14, kindra):** a card read "Decide: can a membership bought at ticket checkout
still be refunded?" They had already said memberships are never refunded. Their reply: "so what is
the question?"

Before calling anything merged, look it up; never go from memory:

```bash
gh pr view <number> --repo <owner>/<repo> --json state,mergedAt,baseRefName,url
```

If the lookup fails, write "merge not confirmed" on that item.

### 9. Put every loose end on the board

For each outstanding thing found in checks 1 to 7, except the "Not from this terminal" group,
look for its card on the Kinlia Work
Board by Key (`<repo>:pr:<n>`, `<repo>:branch:<branch>` or `<repo>:note:<slug>`; the full
rules are in `~/.claude/skills/board-sync/SKILL.md`). If it has a card, update Next action
and Last touched. If it has none, create one in the right Status column. Write the cards with:

```bash
bash ~/.claude/skills/board-sync/apply.sh "<scratchpad>/wrap-cards.json"
```

Tell the owner in one line which cards were created or updated. This step is not a
`/board-sync`: touch only the cards for this terminal's loose ends.

Uncommitted, stashed or unpushed work is still a blocker: a card does not make unsaved
files safe. Only things that are already saved somewhere (a pushed branch, a decision still
to make, a staging check owed) become "on the board, safe to close".

**Why:** before 2026-11-23 a terminal's scrollback was the only record of its loose
ends, so terminals were kept open "just in case" and ~87 sessions piled up.

## Output

The first line is the verdict, and it answers only "can I close this terminal?":

- **All clear. Safe to close.** (nothing outstanding)
- **Safe to close. N loose end(s), all on the board.**
- **Don't close yet. X thing(s) to deal with first.**

Only these make it "Don't close yet": this terminal's own unsaved, stashed or unpushed work,
something it started that is still running, or a skill or agent that is not backed up. Testing
still owed, another repo's work and things waiting on the owner never do. If a board write
failed, name the items that did not get a card instead of saying "all on the board".

The second line says what the owner has to do, counting only items that need them to act,
reply or paste something:

- **You: nothing to do.**
- **You: N thing(s) to do: numbers 1 and 3 below.**

Never list a loose end without saying how to clear it. If you cannot say what the owner should
do about it, find out before answering; if you still cannot, say exactly what is unknown and
who to ask.

Then the groups, as bold labels in this order. Leave out empty groups. Number the items straight
through all the groups (1, 2, 3...), so the owner can reply "do 2".

1. **Not finished in this terminal** (blockers first, each starting "Don't close yet:")
2. **Merged, needs testing**
3. **Needs work in another repo** (start each bullet with the repo name)
4. **Waiting on you**
5. **Not from this terminal** (one short line each; not numbered, not counted in N)

Another terminal's work is left out unless it needs the owner. If it does, check its pull
requests on GitHub first (what that terminal was waiting for may already be done), then put it
under "Waiting on you" with the exact reply to paste and which terminal to paste it in.

How to write each item:

- One job per item, and it OPENS with the action in bold: **who: verb + thing**. "Who" is
  "You", "Claude" (a terminal can do it once told to) or a named person. Then one short sentence
  of detail. A topic or a status ("Partial refund screen: built and on staging") is not an action.
- The action must be something a person could start right now without asking what it means. Not
  "follow up on", "look into" or "needs attention": say what to open, run, decide or send.
- If Claude can do it from this terminal, end with: Reply "do 2" and I'll do it. If it belongs in
  another repo, give the exact line to paste and which repo's terminal to paste it in.
- A test Claude can run itself (for example in Chrome on staging) is Claude's, offered the same
  way. Do not leave it for an intern or the owner. Give it to a person only when it needs one,
  such as a real inbox, a phone or a real card, and say why.
- If it is blocked, open with **Blocked:**, then what it waits for, then the action that follows.
- A test is written as steps: where, who to sign in as, what to do, and what they should see.
  Check numbers and pull request numbers go in brackets as a reference, never as the
  instruction. "Run check 3.384" alone is not allowed; open the checklist and say what the check
  is. If you cannot find the steps, say so rather than inventing them.

Example:

> **Safe to close. 5 loose ends, all on the board.**
> **You: 5 things to do: say "do 1" and "do 2", then numbers 3, 4 and 5.**
>
> **Not finished in this terminal**
> 1. **Claude: open a docs-only pull request for the two partial refund plan notes.** Reply "do 1" and I'll do it.
>
> **Merged, needs testing**
> 2. **Claude: test the "You don't have permission" message.** On staging, signed in as an event organizer who isn't a leader, try a refund. The message should appear. (#304, check 3.384) Reply "do 2" and I'll run it.
> 3. **You: refund the TEST Sticker order with a note typed in.** On staging, then open the buyer's email. The note should be in it. This needs you because I can't open that inbox.
>
> **Needs work in another repo**
> 4. **Claude, in kindra: plan the backend part of hiding the Refund button from people who can't refund.** Paste in a kindra terminal: "Plan the backend part of hiding the Refund button from people who can't refund."
>
> **Waiting on you**
> 5. **Blocked:** waiting for the pull request from number 1 to merge. **You: then reply "yes, delete the two partial refund work folders".**

Keep it brief: the verdict, the "You:" line, the groups and the one line about cards. Nothing else.

**Why the groups (owner asked 2026-12-17):** one flat list mixed work still in progress with
testing owed on work already merged, and single bullets held several jobs, so the owner could
not tell what was left to do or where.
