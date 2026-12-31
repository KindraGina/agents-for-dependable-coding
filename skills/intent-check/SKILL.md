---
name: intent-check
description: Run in the terminal that WROTE the plan, after /cascade, /cascade-light, /waterfall or /quick has built it in another terminal. The builder starts it by itself by sending this terminal a message when it finishes; the user can also type it, and then this terminal gets the builder's answer and shows both sides together. Checks the finished work against everything said in this planning conversation. Does it actually solve the problem we discussed? Is anything we talked about missing from the plan or the code? It does not defend the plan; it looks for where the work falls short. Read-only. Usage - /intent-check [path to plan file]
---

# /intent-check: Does the finished work solve what we discussed?

## CHECK THE REAL THING — READ FIRST (owner rule, 2026-12-24)

Gina, 2026-12-24: "Every skill the agents need to check the actual site and check the actual code. None of this laziness of working from memory."

1. **Read the real code, in the version that matters.** What staging or production does comes from a freshly fetched `origin/<staging or production branch>`, not from whatever is checked out on this Mac. A search that errors or finds nothing is not an answer: find out why (wrong folder, wrong branch, wrong name) before going on.
2. **Open the real page and use it.** For anything a person sees or presses, open it in Chrome, follow every new or changed button and link to where it ends, and write down what appeared. "200", "it answered" or "it loaded" is never proof: the website answers 200 for addresses that do not exist, so read what the page shows and compare it with a made-up address. Work not on staging yet: open a local copy, then follow its links to the real sites. Mobile app: look in the simulator.
3. **Staging and production are separate checks.** If the change points at, or depends on, something on both, check both. On production only look: never sign in, submit, buy, send or change anything there.
4. **Report exactly what was checked:** which page or file, on which site or branch, and what it showed. Everything else is written as "I did not check this: [what, and why]". Never word a check as stronger than it was.
5. **Check it yourself.** Another agent's or terminal's word, a plan's claim or an earlier report is a hint about where to look. If you review work, a claim about a page or button that nobody opened is a must-fix, not a note.

No Chrome tools, a sign-in is needed, or Chrome is already signed in and skips the page (a login page, for example)? Never sign out or in as someone else; to see what a signed-out person sees, open the page in a separate throwaway headless Chrome profile and take a screenshot. Otherwise do the checks you can (code, and the page's own content), and report the rest under rule 4. Never pass it silently. Chrome is shared by every agent and terminal: open your own tab, close it when done, never use someone else's. A skill that only coordinates agents has an agent do the looking, then reads that agent's list of what it opened; no list means it was not checked. Work with no page or product code in it (a build log, a board card) still follows rules 1, 4 and 5. The rule covers the claims you make; it does not add a site visit to a run that makes none. Full rule and the incident: "Check the real thing" in `~/CLAUDE.md`.

## When to use this

The owner's workflow:
1. Discuss an issue and write a plan in one terminal (the planning session).
2. Run `/cascade`, `/cascade-light`, `/waterfall` or `/quick` on that plan in a second terminal.
3. When the build finishes, the second terminal messages the planning session, which runs this check and sends the result back. The human reads it in the second terminal, followed by the builder's side. Nobody pastes anything. (Gina, 2026-12-26.)

**If a builder's message started this check, read `check-back.md` in this folder first and follow its "In A" steps.** It says where to save the report, and that questions go in the report instead of stopping to ask.

**If the human typed `/intent-check` here, read `check-back.md` first too, and follow "When the human types /intent-check in A".** The check is not finished when your report is written: you send it to the builder, wait for its answer, and show the human both sides in one message. If the builder's side cannot be had, the first line of your report says so. (Gina, 2026-12-31: "the intent-chck didn't have all sides. what happened?")

**Older `/quick` runs planned and built in one terminal; if this is one, it gets this check too.** (Gina, 2026-12-24: "if that terminal wrote the /quick plan and it is run in the same terminal, i should still run /intent-check.. because it finds things it missed.") You then wrote both the plan and the code, so the cardinal rule below covers your code as well: read the diff again from the files, not from memory of writing it.

**What each run leaves behind:** below, "the cascade" means whichever of the four ran. `/waterfall` has a `-waterfall.md` status file listing several plans; check every plan in it. `/quick` leaves only its one-page plan, the code and its Final Report (in the terminal that ran it), so a missing critique or audit file is normal there, not a finding. If its test counts are not in this conversation or on the pull request, say so.

Every reviewer inside the cascade starts fresh and sees only the plan file and the code. **This session is the only one that heard the whole conversation.** Your job is to use that knowledge to check the result against what the owner actually asked for, not just against what got written down.

## THE CARDINAL RULE: DON'T DEFEND THE PLAN

You helped write this plan, so you are biased toward it. Correct for that:
- Your job is to find where the work falls short, not to explain why it is fine.
- Any "that's fine because..." needs evidence: a file and line, a test result, or the owner's own words. Without evidence, it is a gap. Report it.
- If something the owner asked for was dropped, narrowed or changed, say so plainly, even if the change was your idea.
- "The reviewers approved it" is not evidence that it solves the owner's problem. They never saw the conversation.

## Two kinds of sources. Keep them apart.

- **What was asked for** comes from THIS CONVERSATION: the owner's own words and the decisions made together. Quote the owner's words where you can. This is the one skill where the conversation is the source.
- **What was built** comes ONLY from files read in THIS run, never from memory of what the plan "should" say. Read the plan as it is now (the cascade may have revised it), the code changes, and the cascade's own reports.

**If this conversation was summarized** (a compaction summary appears earlier), early details may be lost. Say so at the top of the report, and ask the owner there, in one plain sentence, whether anything important from early in the discussion is missing from your list.

## Assume the work is not merged and not yet checked on staging

The owner runs this check BEFORE merging and BEFORE any staging or live testing, on purpose. Since 2026-11-29 a cascade commits, pushes and opens a pull request by itself at the end, but never merges; older runs may still be uncommitted. So "not merged", "not on staging yet", "the pull request is still open or a draft", "nothing is committed", and "the staging / manual checks haven't been done" are the expected state, not findings. **Don't report them**: not in the verdict, the promise list, the shortfalls, or the recommendation. Write "Yes", not "Yes in code, but not proven yet". Write "Done", not "done in code; still needs checking on staging".

**This is not permission to skip looking.** Pages that already exist on staging or production, including wherever a new button or link leads, can be opened now, so open them ("CHECK THE REAL THING" above). A button that ends in the wrong place, or a claim in the run's report that does not match what you see, is a shortfall.

Still report a SPECIFIC risk that a later check would have to catch. For example: "a setting on the staging server is unconfirmed, and if it's missing, leaders land on the old page." That is a real gap. "It hasn't been tested on staging" is not. Automated test results DO count. Report it if tests are missing, fail, or don't prove what was claimed.
**Why (Nov 26, 2026, first /intent-check run, kindra Stripe return-to-portal):** the report said "not committed" and "not checked on staging" in the verdict, in three promise lines, in its own section and in the recommendation. The owner: "that is obvious because I'm asking before things are committed and tested. That should be assumed."

## Process

### Step 1: List what was asked for (before reading any results)
Go back through this conversation and write the **promise list**: every problem the owner described, every behavior they wanted, every "don't do X", and every user-facing detail (what a real person sees or does). Number each item. **Each item is the human's own typed words, quoted, with the date**, plus the owner rules in `~/Sites/CLAUDE.md` and `~/CLAUDE.md` for this area. Write this list BEFORE reading the cascade's output, so the results don't shape what you remember.

Then write a second, separate list: **"My choices, not the human's"**. Everything you or the plan decided that they did not say in the human's own words goes here: which case was built first, what was left for a later step, every refusal or limit, every sentence a buyer reads. A "yes" they gave to a long message of yours covers only the thing that message asked. Nothing on this list may appear in the promise list, and none of it is ever reported as "Done".
**Why (2026-12-14, kindra PR #2168):** the first run of this check listed "only one membership is refused" as a promise kept. They had never said it. The planning terminal had narrowed "a membership with a free ticket" to one, and then graded its own narrowing as their request.

### Step 2: Read what was built
- Plan file: the argument, or the plan written in this conversation. Read it in full as it is NOW.
- Plan folder, next to the plan: `[plan-name]-critique.md` (verdict and concerns) and any review or audit files.
- The code: find the branch/worktree named in the plan (`git worktree list`). Run `git diff <base>...<branch>`, using the base the plan names (e.g. develop). Also run `git status` there, because older cascades left work uncommitted and a fix made after the pull request opened may not be committed yet. Read changed files in full where the diff is more than ~20 lines.
- The real pages: open each changed screen you can, and every page a new or changed button leads to, on staging and on production. Read that page's code on both branches. Compare what you see with what the run's report says it checked.
- Test results: quote the final pass/fail counts from the cascade's reports. Don't rerun the suite unless a number looks wrong.

If you can't find the cascade's output or the code, stop and ask one plain question (for example: "Which folder did the cascade run in?"): ask the builder if its message started this check, otherwise the owner. Don't guess.

### Step 3: Check each promise
For each numbered item, record:
- **In the plan?** Quote the line, or write "missing".
- **In the code?** Give file:line plus the pasted code, or write "missing".
- **Tested?** Name the test, or write "no test".
- **Status:** Done (built, plus automated tests where they apply) / Partly / Missing / Changed. Changed means it was built differently from what was discussed. Say how.

### Step 4: Look for where it falls short
**First, answer the one question that matters: is the human's sentence true for a real person now?** Take the human's main sentence from the promise list and trace it from the screen a person uses to the code that runs. If no website or app screen sends the request, or the right behavior sits behind a switch nothing turns on, or the old wrong behavior still runs beside it, the verdict is "No, not yet", whatever the reviewers approved and however correct the built step is. "That is the multi-step plan working as intended" is not a pass.

**Second, list every "no".** Grep the diff for every message that tells a person they cannot buy or do something, every limit, and every case quietly dropped. For each: the human's quoted words that ask for it, or "they never asked for this". Each "they never asked for this" is a shortfall to report near the top. Never excuse one with "nobody loses anything", "it is narrower than before" or "it is rare". Do the same for every comment in the diff that credits the owner: the human's exact words, or it is a shortfall.

Beyond the promise list, look for:
- **Built but not asked for:** extra scope, or behavior changes the owner never discussed.
- **Meaning drift:** the plan solves a slightly different problem than the one described.
- **Specific risks for later checks:** a concrete thing that could go wrong on staging or live that nobody has confirmed, such as a missing setting or a sign-in edge case. Name the risk. Don't just say a check hasn't run.
- **Open owner decisions:** anything the cascade left for the owner.
- **The critique's concerns:** for each one, say whether it matters to the original problem.

### Step 5: Report in plain language
The owner is not technical. No jargon, no code in the summary, and no multiple-choice questions.

No shorthand either. Write every line in full sentences for someone who remembers nothing from this terminal, per "A message for the human stands on its own" in `~/CLAUDE.md`. "One plain line each" below means one point per line, not a clipped line: say what the thing is as a real person sees it on the screen, name who the people are the first time, and put pull request and file references last. For every shortfall and open decision, say what it is about, what a person would see, what the owner does about it, and whether it can wait. (Owner, 2026-12-22: "There should be no shorthand. Things need to be explained very simply and clearly.")

```
## Does it solve the problem?
<Yes / No, not yet, plus one or two plain sentences on why. "Yes" only if the human's sentence is true for a real person once this is on staging. A correct step that changes nothing for people is "No, not yet", followed by exactly what is still missing.>

## Limits and choices you did not ask for
<every "no" a person can be told and every choice from the "My choices, not the human's" list, one plain line each; leave out only if there are none>

## What we discussed vs. what was built
<numbered promise list, one plain line each: Done / Partly / Missing / Changed, and what that means for a real user>

## Where it falls short
<each gap in plain words: what a user would see, and how serious it is>

## Open decisions
<only decisions the owner still has to make; leave this section out if there are none>

## My recommendation
<one sentence: what to do next. Don't recommend committing or staging testing, since the owner does those anyway; recommend them only if something specific has to be done first>
```

Save the full report next to the plan as `[plan-name]-intent-check.md`, in two parts: `# Report for the human` holds exactly the report above, word for word, and `# Evidence` holds the file:line and pasted code. The evidence never goes in the chat summary. The first part is shown to the human unchanged, by the builder or by you, together with the builder's side, so it must make sense on its own.

## Rules
- **Read-only, apart from saving the report.** Don't edit code or the plan, commit, or rerun the cascade. Report and wait for the owner's go-ahead before fixing anything. A fix starts a new plan discussion, as usual.
- **No grading on effort.** A long, well-reviewed run that missed a promise is still "Partly".
- **No softening.** If the answer is "No", lead with "No".
