---
description: Check if anything is outstanding in this terminal before closing it.
---

# Wrap — Can I Close This Tab?

Quick check for outstanding work in the current session so the user can close the terminal with confidence.

## CHECK THE REAL THING — READ FIRST (owner rule, 2026-12-24)

Gina, 2026-12-24: "Every skill the agents need to check the actual site and check the actual code. None of this laziness of working from memory."

1. **Read the real code, in the version that matters.** What staging or production does comes from a freshly fetched `origin/<staging or production branch>`, not from whatever is checked out on this Mac. A search that errors or finds nothing is not an answer: find out why (wrong folder, wrong branch, wrong name) before going on.
2. **Open the real page and use it.** For anything a person sees or presses, open it in Chrome, follow every new or changed button and link to where it ends, and write down what appeared. "200", "it answered" or "it loaded" is never proof: the website answers 200 for addresses that do not exist, so read what the page shows and compare it with a made-up address. Work not on staging yet: open a local copy, then follow its links to the real sites. Mobile app: look in the simulator.
3. **Staging and production are separate checks.** If the change points at, or depends on, something on both, check both. On production only look: never sign in, submit, buy, send or change anything there.
4. **Report exactly what was checked:** which page or file, on which site or branch, and what it showed. Everything else is written as "I did not check this: [what, and why]". Never word a check as stronger than it was.
5. **Check it yourself.** Another agent's or terminal's word, a plan's claim or an earlier report is a hint about where to look. If you review work, a claim about a page or button that nobody opened is a must-fix, not a note.

No Chrome tools, a sign-in is needed, or Chrome is already signed in and skips the page (a login page, for example)? Never sign out or in as someone else; to see what a signed-out person sees, open the page in a separate throwaway headless Chrome profile and take a screenshot. Otherwise do the checks you can (code, and the page's own content), and report the rest under rule 4. Never pass it silently. Chrome is shared by every agent and terminal: open your own tab, close it when done, never use someone else's. A skill that only coordinates agents has an agent do the looking, then reads that agent's list of what it opened; no list means it was not checked. Work with no page or product code in it (a build log, a board card) still follows rules 1, 4 and 5. The rule covers the claims you make; it does not add a site visit to a run that makes none. Full rule and the incident: "Check the real thing" in `~/CLAUDE.md`.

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

### 8. Is an /intent-check still owed on a plan written here?

Look back through this conversation for every plan this terminal wrote or rewrote that was meant
to be built with `/cascade`, `/cascade-light`, `/waterfall` or `/quick`. If the conversation was
summarized, look for plan paths in the summary too. Check each plan on its own.

Since 2026-12-26 the terminal that builds the plan starts this check here by itself when it
finishes, so usually there is nothing to type. An older `/quick` that planned and built the work in
this same terminal still needs an `/intent-check` here, because the check finds things the build
missed. A terminal that only RAN a
plan another terminal wrote owes nothing; that check belongs to the terminal that wrote the plan.

The check is **done** only if `/intent-check` ran in this conversation after the work was built. A
`[plan-name]-intent-check.md` file next to the plan helps confirm it. If more was built for that
plan after the check (a fix for something it found, for example), it is owed again. A plain merge
of the staging branch does not count as more being built.

The check is **not owed** if the human said they are dropping the plan. Never decide that for them.

If it is owed, find out where the plan stands by looking, not from memory: read the plan's Status
line, look for its `-critique.md` or `-waterfall.md` file, find its branch with
`git worktree list`, and look up its pull request with `gh pr list --state all --head <branch>`.
Then write one item per plan, using the matching "What you do":

- **Not built yet:** give the exact line to paste into a fresh terminal and the folder to open it
  in, and say to leave this terminal open: the build contacts it by itself when it finishes. Run
  `python3 ~/.claude/skills/intent-check/check-back.py stamp <absolute plan path>` first. If the plan has not passed its finalize check, the item
  starts "The plan is not ready yet:" and says what is missing, instead of giving a line to paste.
- **Being built now:** leave this terminal open. The other terminal starts the check here by itself
  when it finishes, and shows the result there. If that build started before 2026-12-26, say to type
  `/intent-check <absolute plan path>` here when it finishes instead.
- **Built (merged or not):** type `/intent-check <absolute plan path>` here now.
- **Cannot tell:** say so, and say what to look for in the other terminal.

This always makes the verdict "Don't close yet", even when everything else is saved and on the
board. The item goes first under "Not finished in this terminal", and a Work Board card never
clears it: this terminal is the only place that heard the conversation, and a card cannot hold it.

**Why (Gina, 2026-12-24):** "if it wrote a plan for a cascade or light-cascade or quick or
waterfall, and it has not been asked yet to do the intent-check on that plan, that that shows up
when i run /wrap and it says the termianl needs to stay open so it can run the /intent-check."
And: "if that terminal wrote the /quick plan and it is run in the same terminal, i should still
run /intent-check.. because it finds things it missed."

### 9. Sort every loose end into one group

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

### 10. Put every loose end on the board

An `/intent-check` still owed (check 8) gets no card of its own: it can only be done here.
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
something it started that is still running, a skill or agent that is not backed up, or an
`/intent-check` still owed on a plan written here (check 8). Testing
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

How to write each item. **Write for someone who remembers nothing from this terminal**: the
owner reads this days later, between other work, and the rule "A message for the human stands on
its own" in `~/CLAUDE.md` applies to every item. Full sentences, no shorthand.

- One job per item, and it OPENS with the action in bold, as a full sentence: **who: verb +
  thing**. "Who" is "You", "Claude" (a terminal can do it once told to) or a named person. A
  topic or a status ("Partial refund screen: built and on staging") is not an action.
- The action must be something a person could start right now without asking what it means. Not
  "follow up on", "look into" or "needs attention": say what to open, run, decide or send.
- Under the bold line, every item that needs the owner (to act, reply, paste or sign in) has
  these parts, each a labelled line of full sentences, in this order:
  - **What this is about:** the feature or problem as a real person sees it on the screen. Say
    who the people are the first time ("someone added as a host on one event who is not a leader
    of the community"), and quote the words they should see.
  - **Why it is not done:** what was tried and what stood in the way. Never the label
    "Blocked:". Say what it is waiting for.
  - **What you do:** numbered steps: where, who to sign in as, what to click, what they should
    see. If a step may not be possible (a login that may not exist), say so and give the easiest
    way round it.
  - **What I do then:** what Claude does once they reply, and what it will not do (for example
    "close the window without refunding anything").
  - **Can it wait:** yes or no, and what happens in the meantime.
  - **What I don't know:** only when there is something.
- An item Claude can do alone needs only the bold line, one or two sentences saying what it is
  and why it is still open, and: Reply "do 2" and I'll do it.
- If it belongs in another repo, say what the question or job is and why that repo has to answer
  it, then give the exact line to paste and which repo's terminal to paste it in.
- A test Claude can run itself (for example in Chrome on staging) is Claude's, offered the same
  way. Do not leave it for an intern or the owner. Give it to a person only when it needs one,
  such as a real inbox, a phone or a real card, and say why.
- Pull request and checklist numbers go on the item's last line as "(For reference: pull request
  304, checklist line 3.384.)", never inside the instruction. "Run check 3.384" alone is not
  allowed; open the checklist and say what the check is. If you cannot find the steps, say so
  rather than inventing them.
- Never point at something said earlier ("the longer note I gave you earlier", "as above"). Say
  it again here.

Example:

> **Safe to close. 4 loose ends, all on the board.**
> **You: 4 things to do: say "do 1", then numbers 2, 3 and 4.**
>
> **Not finished in this terminal**
> 1. **Claude: put the two partial refund planning notes into a pull request.** While planning partial refunds (refunding one ticket out of several) I wrote two notes. They are saved on GitHub on their own branch, but nobody has been asked to merge them. They change no code. Reply "do 1" and I'll open the pull request for you to merge.
>
> **Merged, needs testing**
> 2. **You: sign Chrome in to staging as a host who is not a leader, so I can test the "no permission to refund" sentence.**
>    - **What this is about:** some people can open the Orders page but are not allowed to refund: someone added as a host on one event who is not a leader of the community. When that person clicks Refund…, the site should now say "You don't have permission to refund this order." That sentence is new, and nobody has seen it on staging yet.
>    - **Why it is not done:** Chrome on your Mac is signed in to staging as a leader of TEST Claude. A leader is allowed to refund, so the site showed the refund amount and the sentence had no reason to appear. I can't type passwords, so I can't sign in as someone else.
>    - **What you do:** (1) In Chrome, sign out of staging. (2) Sign in as a person who hosts an event in a TEST community but is not one of its leaders. If you have no login like that, add one of your other test emails as a host on one TEST Claude event, without making it a leader, and sign in as that. (3) Reply "do 2".
>    - **What I do then:** open a paid order, click Refund…, read what it says, and close the window without refunding anything.
>    - **Can it wait:** yes. The refund itself is already refused for these people. This only checks that they see the right sentence.
>    - **What I don't know:** whether a login like that already exists on staging.
>    - (For reference: pull request 304, checklist line 3.384.)
> 3. **You: refund the TEST Sticker order and type a note, then check the note reaches the buyer's email.**
>    - **What this is about:** when a leader refunds an order they can type a note for the buyer. The refund email should include that note.
>    - **Why it is not done:** it makes a real refund on staging and the email lands in the events inbox, which I can't open.
>    - **What you do:** (1) Sign in to the staging portal as a leader and open TEST Claude. (2) Go to Orders & ticket holders, then Products, then the TEST Sticker order from Sam G, then Refund…. (3) Pick "The buyer asked for this refund". It should say "Sam G gets back $5.28". (4) Type a note and confirm. A green line starting "Refunded $" should show the same amount. (5) Open the events inbox. The refund email should include your note.
>    - **Can it wait:** yes. Nothing is broken; this has just not been seen by a person yet.
>    - (For reference: pull request 293, checklist line 3.337.)
>
> **Needs work in another repo**
> 4. **You: ask the kindra terminal whether the Refund button can be hidden from people who can't refund.**
>    - **What this is about:** today a host who is not a leader still sees the Refund button and is only told no after clicking it. Hiding the button needs the server (the kindra repo) to tell the website, for each order, whether the signed-in person may refund it. This terminal works on the website and cannot change the server.
>    - **What you do:** open a terminal in the kindra folder and paste: "Read-only, don't build yet: can the ticket and product order lists send a yes/no on each order saying whether the signed-in person may refund it, using the same permission check as the real refund?"
>    - **Can it wait:** yes. Until then the button shows and the refund is refused with a clear sentence.

Example of an `/intent-check` still owed:

> **Don't close yet. 1 thing to deal with first.**
> **You: 1 thing to do: number 1 below.**
>
> **Not finished in this terminal**
> 1. **Don't close yet: You: type the /intent-check line below in this terminal.**
>    - **What this is about:** in this terminal we planned how a leader refunds one ticket out of several. Another terminal has now built it. `/intent-check` compares what was built with everything you said here.
>    - **Why it is not done:** the other terminal has finished, but the check has not been run here yet. This is the only terminal that heard our conversation, so if you close it, nobody can do this check.
>    - **What you do:** type this line here: `/intent-check /Users/you/Sites/kindra/docs/plans/2026-12-20-partial-refunds.md`
>    - **What I do then:** read what was built and tell you in plain words what matches, what is missing, and what was added that you did not ask for. I won't change any code.
>    - **Can it wait:** yes, as long as this terminal stays open. It is best done before you merge the pull request.

Do not shorten an item to keep the message brief. The verdict and the "You:" line stay one line
each; the items take the room they need. After the groups, one line about cards. Nothing else:
no recap of the work, no praise, no extra sections.

**Why the full sentences (owner, 2026-12-22: "There should be no shorthand. Things need to be
explained very simply and clearly."):** this section used to say "one short sentence of detail"
and "Keep it brief", and its sample answer was clipped the same way. A real item written from it
got the reply "i have no idae what this mean".

**Why the groups (owner asked 2026-12-17):** one flat list mixed work still in progress with
testing owed on work already merged, and single bullets held several jobs, so the owner could
not tell what was left to do or where.
