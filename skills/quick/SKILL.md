---
description: The default way to build a small change. Run in a fresh terminal on a one-page plan the planning terminal wrote. Code with tests, one review, one full test run, a pull request to staging, then the planning terminal checks the work and the builder answers. No finalize rounds, no reviewer chain, no critique, no lessons step. Use for bug fixes and small features under roughly 300 lines of app code that do not move money. Usage - /quick [path to the short plan]
---

# /quick — Small change, start to pull request

You build this yourself, in this terminal. The only agent you launch is the one reviewer in Step 4. The build should take under an hour and need at most one or two replies from the owner. The check at the end (Step 8) comes on top of that.

**Two terminals, like the other build skills (Gina, 2026-12-26):** "we should still be able to do /quick this way as i found that /quick also makes mistakes and can benefit from a separate temrinal doing hte /intent-check." The planning terminal discusses the issue and writes the one-page plan; a fresh terminal builds it. `/quick` only decides how many steps the build has.

**Why this exists (2026-11-29 process review):** over five weeks, a typical fix was 20 to 700 lines of app code, but it travelled with a 1,300 to 6,000 line plan, 25 to 60 agent runs, and 4 to 10 hours of machine work spread over days. An 18-line fix took 27 agent runs. The heavy process stays available for risky work. This is the lane for everything else.

## CHECK THE REAL THING — READ FIRST (owner rule, 2026-12-24)

Gina, 2026-12-24: "Every skill the agents need to check the actual site and check the actual code. None of this laziness of working from memory."

1. **Read the real code, in the version that matters.** What staging or production does comes from a freshly fetched `origin/<staging or production branch>`, not from whatever is checked out on this Mac. A search that errors or finds nothing is not an answer: find out why (wrong folder, wrong branch, wrong name) before going on.
2. **Open the real page and use it.** For anything a person sees or presses, open it in Chrome, follow every new or changed button and link to where it ends, and write down what appeared. "200", "it answered" or "it loaded" is never proof: the website answers 200 for addresses that do not exist, so read what the page shows and compare it with a made-up address. Work not on staging yet: open a local copy, then follow its links to the real sites. Mobile app: look in the simulator.
3. **Staging and production are separate checks.** If the change points at, or depends on, something on both, check both. On production only look: never sign in, submit, buy, send or change anything there.
4. **Report exactly what was checked:** which page or file, on which site or branch, and what it showed. Everything else is written as "I did not check this: [what, and why]". Never word a check as stronger than it was.
5. **Check it yourself.** Another agent's or terminal's word, a plan's claim or an earlier report is a hint about where to look. If you review work, a claim about a page or button that nobody opened is a must-fix, not a note.

No Chrome tools, a sign-in is needed, or Chrome is already signed in and skips the page (a login page, for example)? Never sign out or in as someone else; to see what a signed-out person sees, open the page in a separate throwaway headless Chrome profile and take a screenshot. Otherwise do the checks you can (code, and the page's own content), and report the rest under rule 4. Never pass it silently. Chrome is shared by every agent and terminal: open your own tab, close it when done, never use someone else's. A skill that only coordinates agents has an agent do the looking, then reads that agent's list of what it opened; no list means it was not checked. Work with no page or product code in it (a build log, a board card) still follows rules 1, 4 and 5. The rule covers the claims you make; it does not add a site visit to a run that makes none. Full rule and the incident: "Check the real thing" in `~/CLAUDE.md`.

## When NOT to use it — say so and stop

Stop before writing anything and recommend `/cascade-light` or `/cascade` if the change:

- **Moves money**: charges, refunds, payouts, fees, or anything that changes what a buyer pays or a host receives.
- **Rewrites stored data**: a migration that changes or deletes existing rows. Adding a new column or table is fine here.
- **Is big**: you expect more than about 300 lines of app code (tests and docs don't count), or it is really several separate problems.

If you only discover this partway through, stop then, say what you found in one or two sentences, and recommend the heavier process. Do not quietly carry on.

## Fresh Terminal Check — before anything else

Did THIS conversation discuss the issue with the human, or write or edit the plan? Then it does not build it, however the run was started. Do Steps 1 and 2 only (the two lines and the one-page plan, written in the repo it is for), run `python3 ~/.claude/skills/intent-check/check-back.py stamp <absolute plan path>`, and say: "The plan is written. Open a fresh terminal in `<folder>`, start Claude, and paste this line:" followed by `/quick <absolute plan path>` on its own. Then say that nothing else is needed from them: when the build finishes, it contacts this terminal by itself, so leave this one open if they can. Stop there.

Otherwise this is the fresh terminal: carry on. If the plan path is missing, ask for it.

## Step 0 — Where am I (seconds, no questions)

1. Print `pwd` and `git branch --show-current`.
2. Never work on `main`, `master`, `develop`, `staging`, `testflight`, `production` or `release`. If you are on one, or on someone else's feature branch, create a worktree for this change (`git worktree add <repo>-worktrees/<short-name> -b fix/<short-name> origin/<staging branch>`) and work there. Never switch branches in a shared folder.
3. In a new worktree, copy or install the libraries it needs without asking. A copied `node_modules` or `deps/` is only a head start: then run the repo's locked install in the worktree, as in `/cascade` Stage 0 step 3.

## Step 1 — Is this worth building? (two lines)

Write these two lines in everyday words:

1. **Who saw it, and when?** A report, a screenshot, something the owner hit, or a feature she asked for. Otherwise: "Nobody. Found by reading code."
2. **How does a real person hit this today?** "A [buyer / host / member] hits this when they [ordinary action] on the [website / app]."

If line 1 is "Nobody" and line 2 needs a coincidence, two people acting at the same moment, or a request the product never sends: stop, recommend not building it, and offer a one-line note in `docs/TODO.md`. Otherwise carry on without asking.

## Step 2 — One-page plan

Read the real code first: the functions you will change and whoever calls them. Open the real page this is about, as it is on staging today, and every page a new button or link will lead to, on staging and on production. If the change sends a person to another page, read that page's code too: which step it opens on, and whether it already has an address that opens the right one. Then write `docs/plans/YYYY-MM-DD-<name>.md`, **60 lines at most**, with only these parts:

- **Status** — one line, updated at the end.
- **The human's words** — what they said about this, exactly as typed, with the date, plus any owner rule in `~/Sites/CLAUDE.md` or `~/CLAUDE.md` for this area. Quotes only. "None. Not decided by owner." if they said nothing. Then one line: "After this change, is the human's sentence true for a real person? Yes / Not yet, because ...".
- **What is wrong or wanted** — the two lines from Step 1, plus one or two sentences.
- **What will change** — the files, and what each change does, in sentences.
- **What must stay the same** — behaviour that other code or people rely on.
- **Tests** — the handful of tests you will add, one line each.
- **How to check it on staging** — numbered steps an intern can follow. Name the screen and button for each step only after grepping the website and app for the endpoint and reading the screen that calls it; an error or message you promise the tester will see must be text that screen actually displays, not a field in the server's reply. If no screen shows it, point the tester at the log line or history table that does. (2026-12-05, kindra staging SMS allow-list: the steps named a "send test" button the Reminders tab does not have and a reason no screen reads; testers would have been told to check their message length or add a phone number they already had.)

**This plan has no `Verified References` section and no pasted command output.** The builder opens every file itself before changing it. This is the stated exception to the plan-pasting rules in `~/Sites/CLAUDE.md`.

**In the fresh terminal, the plan already exists: use it as it is and do not expand it.** Read the real code and open the real page it is about anyway, before Step 3. If the plan is wrong about the code, fix the plan's line, and say so in the Final Report. If it is wrong about what the human said, stop and ask.

**Show the human what you think they said, before building.** In the fresh terminal, once you have read the plan and the code, send one short message:

```
This is what I understand you said:
1. "[each quote from The human's words, exactly as they typed it]" ([date])

What I will build: [one everyday sentence].
After it, will that be true for a real buyer (or host, member)? [Yes / Not yet: what is still missing]
What a person will still be told no: [each one, and whether they asked for it / "Nothing."]

Tell me if any of this is wrong. I'm carrying on.
```

Copy the human's words character for character; do not tidy or combine them. If you cannot quote them because they never said it, write "You have not said this; it is my assumption:" in front of that line. Then carry on without waiting. If they correct anything, stop, fix the plan and what is built, and show the list again. Put the same list at the top of the Final Report. **Why (owner, 2026-12-17: "it should show me what it thinks i said in the cascade or quick"):** no reviewer can tell their real words from a quote a terminal made up. They can, at a glance.

Do not stop for plan approval. Stop only if the plan needs a product decision that only the owner can make. Ask it as one short question in plain text.

## Step 3 — Build it

1. Write the failing test first, watch it fail, then write the code.
2. While working, run only the test files you touched.
3. Build for the ordinary case. Rare crash-timing or same-moment cases go in `docs/TODO.md` under Security as one line each, not into the code.
4. Stay inside the plan. If you find a neighbouring bug, add one line to `docs/TODO.md` and leave it.
5. Follow "What the human says is how it works" in `~/CLAUDE.md`. Where the code disagrees with the human's words, the code is the bug: remove the wrong behavior, and delete or flip the tests that pin it, instead of keeping it beside the new behavior. Never add or keep a refusal, limit or hidden option they did not ask for in the human's own words; if the change cannot work without one, stop and ask them one plain question. Never write "(owner, DATE)" in a comment unless the human's exact words follow.

## Step 3b — Use what you built, before the review

If a person can see or press the change, open it in Chrome from this branch. Follow every new or changed button and link to its end on staging and on production, and ask whether the person who just did the step before would want to land there. Add a **What I opened** list to the plan, one line each: the address, which site, and what it showed. A line that only says it answered or loaded does not count. Anything you could not open goes in the list as "I did not check this", with the reason. If a later fix changes a screen, look at it again.

## Step 4 — One review, one round

Launch **one** fresh `general-purpose` agent. Give it the plan path and tell it to read `git diff` against the staging branch and answer six questions, with a file and line (or the address opened) for each finding:

1. Does the code do what the plan says, and nothing more?
2. Does it break anyone who calls the changed code?
3. Would each new test fail if the fix were removed?
4. Is anything here unsafe for real users on an ordinary day?
5. Read the plan's "The human's words". List every message in the diff that tells a person they cannot buy or do something, every limit or silent drop, and every comment that credits the owner. Each one must match the human's quoted words exactly. One that does not is a must-fix. So is any old behavior the human's words call wrong that the diff keeps.
6. Is each line of the plan's "What I opened" list true? Open those pages yourself, press the new or changed buttons, and read the code of the page each one leads to on the staging and production branches. A button that ends on a missing, generic or wrong page, a claim that does not hold, or a page nobody opened is a must-fix. End with the list of what you opened and what it showed.

It reports **must-fix** items only, plus that list, in plain sentences, and writes no file. It does not run the full test suite. Fix the must-fix items. A question-5 item is fixed by removing the limit or making the case work, never by rewording the comment. There is no second review round. Mention what you fixed in the final summary.

## Step 5 — One full test run

Run the project's whole test suite **once**, after the review fixes, with a 45-minute limit. If something fails that you did not touch, run that one file again on its own. If it still fails, report it plainly and stop. Do not try more than two fixes for your own failures before stopping to say what is happening.

## Step 6 — Finish without asking

When the full run passes, do all of this without asking:

1. Update the plan's Status line.
2. Commit only the files this run changed, plus the plan.
3. Run the pre-flight merge check against the staging branch.
4. Push the branch (a plain push, never a force push) and open a pull request into the staging branch: `develop` for kindra, `staging` for kinlia-web, `testflight` for KindraApp. **Never into `main`, `master` or any production branch.**

Before step 4, apply rules 2, 3 and 5 of the "Before a pull request counts as ready" rules in `~/CLAUDE.md`: a fix made after the Step 4 review gets a second look from the reviewer, a concern left unfixed goes on the Work Board, and a change people can see gets one look in a browser (or the pull request's first line says "Not seen in a browser yet").

Do not merge. Merging is the owner's call, because merging is what deploys staging.

## Step 7 — The Final Report (short form)

Send this with every heading below. Only the check-back (Step 8) comes after it. Use "None." rather than dropping a heading. Write each heading's content in full sentences for someone who remembers nothing from this terminal, per "A message for the human stands on its own" in `~/CLAUDE.md`: no fragments, no shorthand, and as many lines as it takes to be clear. Anything under "Recommendations and decisions for you" or "Staging checks" that needs the human says what it is about, why it is open, the steps, and whether it can wait. Technical details the human does not act on (the commit id, the branch name) stay on the **Plan** and **Saved** lines only. If a stop came after Step 6 started (a merge clash, a question), send the full report once that is answered and the pull request is open, never a short "it's done" note. It is the short form of the Final Report in Stage 4 of `skills/cascade/SKILL.md`. **Why (2026-12-11, owner request):** runs had stopped ending with a clear overview, and the owner had to ask for the conclusion.

```
## /quick Complete: [plan name] — [one everyday sentence: what it fixes or adds]

**What I understood you said:** [their quotes, character for character, numbered; "my assumption" in front of anything they did not say]
**Is the human's sentence true for people now?** [Yes / Not true yet for buyers (or hosts, members): what is still missing and where it is planned. This is the first line whenever the answer is not Yes.]
**Plan:** [plan path] · **Repo / branch:** [repo] / [branch]
**What changes for people:** [1–3 bullets]
**Things a person is still told no:** [each refusal or limit in the changed code, with the human's quoted words that ask for it, or "not the human's rule: not built yet". "None."]
**Planned vs. done:** [each plan step: done / done differently (why) / not done (why)]
**Issues that came up:** [the reviewer's must-fix items and how each was fixed; any test failure and what it was]
**Tests:** full suite [N] tests, [N] failures; [N] new or changed tests
**What was opened and checked:** [each page and button: which site, what it showed, and whether the reviewer opened it too. Then everything not checked, as "I did not check this: ..., because ..."]
**Recommendations and decisions for you:** [numbered, each with my recommendation; leftovers and the Work Board card each went to]
**Staging checks for the interns:** [steps]
**Lessons:** none, because /quick has no lessons step. [If something in this run should become a lesson, say it in one line and suggest it.]
**Saved:** [committed as <sha>, pushed, pull request <link> into <staging branch>, NOT merged / not saved, because ...]
```

Put loose ends on the Kinlia Work Board.

## Step 8 — The check-back

Read `~/.claude/skills/intent-check/check-back.md` in full and do its "In B" steps now, without asking: the planning terminal runs `/intent-check` on your work, you show the human its report word for word, you give your side point by point, and you stop. The run is not finished until that is done.

## What this skill never does

- No `/finalize-plan`, no plan reviewers, no verification auditor, no `/critique`, no lessons step.
- No review or audit files. The only documents are the one plan and the two reports the check-back saves next to it.
- No "shall I proceed?" between steps. The sanctioned stops are: the Fresh Terminal Check, the change belongs in a heavier process, Step 1 says don't build, a product decision only the owner can make (a new "no" for a buyer is always one), or tests that still fail after two tries.

## Plain language

Every message to the owner is in everyday words and full sentences: no check numbers, no internal labels, no shorthand, no code unless she asks. Each message must make sense to someone who remembers nothing from this terminal; follow "A message for the human stands on its own" in `~/CLAUDE.md`. (Owner, 2026-12-22: "There should be no shorthand. Things need to be explained very simply and clearly.")

Say it once. A question or request to the human is written in full one time. When a background agent or command finishes and the human has not typed anything, do not repeat or mention open questions or requests: write one or two sentences about what changed, or nothing. A short reminder of what is waiting belongs only in a reply to a message the human typed. The full rule is "Say it once" in `~/CLAUDE.md`. (Owner, 2026-12-28: "Claude only has to say something once.")
