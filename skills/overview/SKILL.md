---
name: overview
description: An overview of the work done in this terminal, in plain words - what was asked for, what was done, where each piece stands now, and what is still open. Read-only; changes nothing. Usage - /overview
---

# /overview: What was done in this terminal?

The owner has many terminals open and comes back to one after hours or days. This skill tells
her what this terminal was for and what happened in it, so she does not have to scroll.

It is different from its neighbours:

- `/tldr` is one sentence about where things stand right now.
- `/wrap` answers "can I close this terminal?" and puts loose ends on the Work Board.
- `/overview` tells the story of the work: what was asked, what was done, where it stands.

**Read-only.** Do not edit files, commit, push, write Work Board cards or start any work. Only
read-only commands (`git status`, `git log`, `gh pr view`).

## CHECK THE REAL THING — READ FIRST (owner rule, 2026-12-24)

Gina, 2026-12-24: "Every skill the agents need to check the actual site and check the actual code. None of this laziness of working from memory."

1. **Read the real code, in the version that matters.** What staging or production does comes from a freshly fetched `origin/<staging or production branch>`, not from whatever is checked out on this Mac. A search that errors or finds nothing is not an answer: find out why (wrong folder, wrong branch, wrong name) before going on.
2. **Open the real page and use it.** For anything a person sees or presses, open it in Chrome, follow every new or changed button and link to where it ends, and write down what appeared. "200", "it answered" or "it loaded" is never proof: the website answers 200 for addresses that do not exist, so read what the page shows and compare it with a made-up address. Work not on staging yet: open a local copy, then follow its links to the real sites. Mobile app: look in the simulator.
3. **Staging and production are separate checks.** If the change points at, or depends on, something on both, check both. On production only look: never sign in, submit, buy, send or change anything there.
4. **Report exactly what was checked:** which page or file, on which site or branch, and what it showed. Everything else is written as "I did not check this: [what, and why]". Never word a check as stronger than it was.
5. **Check it yourself.** Another agent's or terminal's word, a plan's claim or an earlier report is a hint about where to look. If you review work, a claim about a page or button that nobody opened is a must-fix, not a note.

No Chrome tools, a sign-in is needed, or Chrome is already signed in and skips the page (a login page, for example)? Never sign out or in as someone else; to see what a signed-out person sees, open the page in a separate throwaway headless Chrome profile and take a screenshot. Otherwise do the checks you can (code, and the page's own content), and report the rest under rule 4. Never pass it silently. Chrome is shared by every agent and terminal: open your own tab, close it when done, never use someone else's. A skill that only coordinates agents has an agent do the looking, then reads that agent's list of what it opened; no list means it was not checked. Work with no page or product code in it (a build log, a board card) still follows rules 1, 4 and 5. The rule covers the claims you make; it does not add a site visit to a run that makes none. Full rule and the incident: "Check the real thing" in `~/CLAUDE.md`.

## How to write it

Follow "A message for the human stands on its own" in `~/CLAUDE.md`. Write for someone who
remembers nothing from this terminal:

- Full sentences and everyday words. No shorthand, no internal labels, no code.
- Describe each piece of work by what changes for a real person on the screen ("a host who is
  not a leader now sees 'You don't have permission to refund this order'"), not by file names.
- The first time a kind of person is named, say who that is.
- Pull request numbers, branch names and plan file paths go last on a line, as "(For reference:
  ...)". They never carry the meaning.
- Say plainly what you don't know.
- Never credit your own wording to her. Anything shown as her words is copied character for
  character, with the date.

## Step 1 — Gather the facts (do not go from memory)

1. **Read back through this conversation** from the start. List, in order: what she asked for,
   what was done about each thing, what was decided and by whom, and what was started and not
   finished or dropped.
2. **If the conversation was summarized** (a compaction summary appears earlier), early details
   may be missing. Say so in the first lines of the overview, and say which part you are less
   sure of.
3. **Check where each piece of work stands now.** For every repo this terminal touched (not only
   the folder it is in):

   ```bash
   git -C <repo> status --short
   git -C <repo> branch --show-current
   git -C <repo> log --oneline @{upstream}..HEAD
   ```

   And for every pull request this terminal opened or worked on:

   ```bash
   gh pr view <number> --repo <owner>/<repo> --json state,mergedAt,baseRefName,isDraft,url
   ```

   If a lookup fails, write "I could not confirm this" on that line. Never call something merged,
   saved or on staging from memory.

## Step 2 — Write the overview

Use these headings, in this order. Write "None." under a heading rather than dropping it. Take
the room each part needs; do not shorten it to keep the message brief.

```
## Overview of this terminal: [one everyday sentence: what this terminal was for]

**Where things stand, in one or two sentences:** [the bottom line: is the work finished, and can
people see it yet?]

### What you asked for
[Numbered. Each request in her own words, in quotes, with the date. If she asked for it in
passing and there is no clear sentence to quote, write "You asked, in my words:" in front.]

### What was done
[Numbered, in the order it happened. For each piece of work:
 - what it is, as a real person would see it on the screen;
 - where it stands now, as one of these, in words:
   "only on this Mac, not saved anywhere else" /
   "saved to GitHub, no pull request yet" /
   "in a pull request waiting for you to merge" /
   "merged to staging, not tested by a person yet" /
   "merged to staging and tested" /
   "live for real users";
 - (For reference: repo, pull request number, plan file.)]

### What was not done
[Each thing that was asked for or started and then not finished, dropped or changed, with the
reason in one or two sentences. Include anything a real person still cannot do that she asked
for; start that line "Not true yet for [buyers / hosts / members]:".]

### Decisions along the way
[Two short lists.
 "You decided:" each decision in her quoted words, with the date.
 "I chose, and you have not said:" each choice Claude or a plan made without her words. Say so
 plainly; these are recommendations, not her decisions.]

### What is still open
[Numbered. Each open item written out in full: what it is about, why it is not done, who does
the next step and what that step is, and whether it can wait. If nothing is open, "None."]

### What I am not sure of
[Anything that could not be confirmed, and any part of the conversation that was summarized
away. "Nothing." if there is none.]
```

End with one line: "To check whether this terminal is safe to close, type /wrap."

## Rules

- **Report, do not start work.** If the overview turns up something unfinished, list it under
  "What is still open". Do not fix it, and do not ask "shall I do it now?".
- **No softening.** If something she asked for was not done, say so in "Where things stand", not
  only further down.
- **No multiple-choice questions.**

**Why this exists (owner request, 2026-12-22):** "can you create a new skill called /overview
which gives me an overview of what work was done in that terminal". The same day she said of
messages written for her: "There should be no shorthand. Things need to be explained very simply
and clearly."
