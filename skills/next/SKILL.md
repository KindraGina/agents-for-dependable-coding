---
description: What should I work on now? Reads the Kinlia Work Board and names the top three things to do, in plain English, from any terminal in any repo. Usage - /next
---

# Next — what do I do now?

Read the Kinlia Work Board and answer one question: what are the next three things to do?
It changes nothing in any repo. On the board it makes one kind of change, in Step 0.

**Why it exists (2026-11-23):** with work spread over four repos and dozens of terminals, the
owner could not tell what to finish next. The answer has to be the same from every terminal.

## CHECK THE REAL THING — READ FIRST (owner rule, 2026-12-24)

Gina, 2026-12-24: "Every skill the agents need to check the actual site and check the actual code. None of this laziness of working from memory."

1. **Read the real code, in the version that matters.** What staging or production does comes from a freshly fetched `origin/<staging or production branch>`, not from whatever is checked out on this Mac. A search that errors or finds nothing is not an answer: find out why (wrong folder, wrong branch, wrong name) before going on.
2. **Open the real page and use it.** For anything a person sees or presses, open it in Chrome, follow every new or changed button and link to where it ends, and write down what appeared. "200", "it answered" or "it loaded" is never proof: the website answers 200 for addresses that do not exist, so read what the page shows and compare it with a made-up address. Work not on staging yet: open a local copy, then follow its links to the real sites. Mobile app: look in the simulator.
3. **Staging and production are separate checks.** If the change points at, or depends on, something on both, check both. On production only look: never sign in, submit, buy, send or change anything there.
4. **Report exactly what was checked:** which page or file, on which site or branch, and what it showed. Everything else is written as "I did not check this: [what, and why]". Never word a check as stronger than it was.
5. **Check it yourself.** Another agent's or terminal's word, a plan's claim or an earlier report is a hint about where to look. If you review work, a claim about a page or button that nobody opened is a must-fix, not a note.

No Chrome tools, a sign-in is needed, or Chrome is already signed in and skips the page (a login page, for example)? Never sign out or in as someone else; to see what a signed-out person sees, open the page in a separate throwaway headless Chrome profile and take a screenshot. Otherwise do the checks you can (code, and the page's own content), and report the rest under rule 4. Never pass it silently. Chrome is shared by every agent and terminal: open your own tab, close it when done, never use someone else's. A skill that only coordinates agents has an agent do the looking, then reads that agent's list of what it opened; no list means it was not checked. Work with no page or product code in it (a build log, a board card) still follows rules 1, 4 and 5. The rule covers the claims you make; it does not add a site visit to a run that makes none. Full rule and the incident: "Check the real thing" in `~/CLAUDE.md`.

## Step 0 — Bring the board up to the checklist

The daily sweep (8:30 on the owner's Mac, `board-sync/daily-sweep.sh`) moves cards when a
PR merges, but it cannot read the team checklist. Only an open session can, so do it here:

1. Read the Pass / Fail / Skip marks as `~/.claude/skills/board-sync/SKILL.md` Step 2 describes.
2. For each card in **On Staging**: if every check for it is marked Pass, move it to
   **Passed Staging Test**. If a check is marked Fail, leave it and make its Next action
   name the failed check. Same for **On Production** and **Passed Production Test**.
3. Write those changes with `apply.sh` and tell the owner in one line what moved. Never move
   a card on a note or a guess: no marks, no move.

If `~/.cache/board-sync/daily-report.txt` lists new cards, say how many in one line; their
titles are GitHub's and want renaming.

## Step 1 — Read the board

```bash
bash ~/.claude/skills/board-sync/list-items.sh
```

Always read the board with `list-items.sh`, never `gh project item-list`: the gh command costs about 300 of GitHub's 5,000 hourly points per read on this board (measured 2026-11-25) and emptied the allowance for every terminal; `list-items.sh` returns the same JSON for about 2.

Each item carries: `title`, `status`, `area`, `key`, `next action`, `waiting on`, `where`, `last touched`, `priority` (missing when a card has none).

If the command fails or the board is empty, say exactly that and stop. Do not answer from
memory or from the current repo; a guess here sends a whole day in the wrong direction.

## Step 2 — Rank

**Top priority cards come first** (Gina, 2026-12-31, "do 2", to Claude's offer to change `/next` to
show Top cards first). Take every card whose `priority` is "Top priority" and that the Skip list
below does not rule out, and rank those with the order below. Only if that gives fewer than three,
fill up from the other cards with the same order.

Finishing comes before starting. The order:

1. **On Staging** cards that another card names in its `waiting on` (they unblock the most).
2. Other **On Staging** cards, oldest `last touched` first. The job is to run the staging test.
3. **On Production** cards: run the production test.
4. **In Progress**, oldest `last touched` first.
5. **Has Plan**, then **Backlog/Todo**. Inside each: Medium priority, then cards with no priority,
   then Low priority; oldest `last touched` first.

Skip:

- **Passed Staging Test** and **Passed Production Test**: nothing to do on the card itself.
- The roll-up cards whose Key ends `:note:release-backlog`: they are a count, not a task.
- Any card whose Next action begins "Deferred by owner". The owner already decided; do not re-raise it.
- Any card whose `waiting on` names a card that has not reached On Production. Say what it
  is waiting for only if the owner asks.

If the owner adds a word after the command (`/next mobile`, `/next backend`, `/next website`), rank only that Area.

## Step 3 — Answer

At most three items. For each: the card title, then its Next action in one plain sentence,
then where to do it (which repo or folder). No jargon, no code, no branch names unless the
Next action cannot be done without one.

Then one line of counts, for example:
`Board: 13 backlog · 3 has plan · 10 in progress · 21 on staging · 7 passed staging · 0 on production`

If **Passed Staging Test** holds cards and nothing is left in **On Staging**, say so in one
sentence: a release is the next step. Do not start one. Any push to `master` on the backend is
a production deploy and needs the owner's explicit yes.

If the newest `last touched` on the board is more than a week old, add one line: the board may
be stale, run `/board-sync`.

Nothing else. No headers, no explanation of the ranking.
