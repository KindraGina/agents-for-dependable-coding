---
description: Run several plans one after another in ONE terminal, each as a full cascade (finalize → pipeline → critique), on one branch, with one PR at the end. Usually started for you by /cascade or /cascade-light when the plan turns out to be several separate problems and you reply "waterfall". Can also be typed directly. Usage - /waterfall plan-a.md plan-b.md ... | /waterfall big-plan.md | /waterfall <waterfall status file> (to resume)
---

# /waterfall — Several Plans, One Terminal, One After Another

You are the orchestrator. You run each plan through the `/cascade` stages in turn, save each finished plan as its own local commit, and go on to the next one. The owner should not have to manage anything between plans. You do NOT write code, review code, or edit plans yourself. You invoke skills and agents, pass results between them, and enforce gates, exactly as `/cascade` does.

**Why this exists (2026-11-28, owner request):** when a plan turned out to be several problems, the cascade's scope gate offered to split it, and the owner then had to run and watch several cascades in several terminals. Plans 2, 4 and 5 of one split edited the same files and were heading for merge conflicts. The owner: "i don't like splitting the cascade because it is a pain to manage ... claude just runs them one after another and i don't have to fuss with managing the different cascades."

## CHECK THE REAL THING — READ FIRST (owner rule, 2026-12-24)

Gina, 2026-12-24: "Every skill the agents need to check the actual site and check the actual code. None of this laziness of working from memory."

1. **Read the real code, in the version that matters.** What staging or production does comes from a freshly fetched `origin/<staging or production branch>`, not from whatever is checked out on this Mac. A search that errors or finds nothing is not an answer: find out why (wrong folder, wrong branch, wrong name) before going on.
2. **Open the real page and use it.** For anything a person sees or presses, open it in Chrome, follow every new or changed button and link to where it ends, and write down what appeared. "200", "it answered" or "it loaded" is never proof: the website answers 200 for addresses that do not exist, so read what the page shows and compare it with a made-up address. Work not on staging yet: open a local copy, then follow its links to the real sites. Mobile app: look in the simulator.
3. **Staging and production are separate checks.** If the change points at, or depends on, something on both, check both. On production only look: never sign in, submit, buy, send or change anything there.
4. **Report exactly what was checked:** which page or file, on which site or branch, and what it showed. Everything else is written as "I did not check this: [what, and why]". Never word a check as stronger than it was.
5. **Check it yourself.** Another agent's or terminal's word, a plan's claim or an earlier report is a hint about where to look. If you review work, a claim about a page or button that nobody opened is a must-fix, not a note.

No Chrome tools, a sign-in is needed, or Chrome is already signed in and skips the page (a login page, for example)? Never sign out or in as someone else; to see what a signed-out person sees, open the page in a separate throwaway headless Chrome profile and take a screenshot. Otherwise do the checks you can (code, and the page's own content), and report the rest under rule 4. Never pass it silently. Chrome is shared by every agent and terminal: open your own tab, close it when done, never use someone else's. A skill that only coordinates agents has an agent do the looking, then reads that agent's list of what it opened; no list means it was not checked. Work with no page or product code in it (a build log, a board card) still follows rules 1, 4 and 5. The rule covers the claims you make; it does not add a site visit to a run that makes none. Full rule and the incident: "Check the real thing" in `~/CLAUDE.md`.

## How it starts

1. **From a cascade's scope gate (the usual way).** `/cascade` or `/cascade-light` found that the plan fixes several separate problems, offered a waterfall, and the owner replied "waterfall". The owner's `/cascade` (or `/cascade-light`) invocation plus that reply is the authorization. Carry over the cascade's choice: a waterfall started from `/cascade-light` runs every plan with `/pipeline-light`; one started from `/cascade` lets the Plan Creator choose per plan (cascade Stage 2).
2. **Typed directly with several plans:** `/waterfall plan-a.md plan-b.md plan-c.md`. Run them in the order given unless the Plan Creator reports that a later plan must land first (then reorder and say so in one status line).
3. **Typed directly with one big plan:** `/waterfall big-plan.md`. Do the split step below, then run the parts.
4. **Resuming:** `/waterfall <path to the -waterfall.md status file>`. Read the status file, skip every plan marked DONE, and continue from the first one that is not.

## Fresh Terminal Check — before anything else (added 2026-12-01)

**A terminal that wrote or edited the plans may not run them.** When the waterfall is typed directly or asked for in a sentence (ways 2 and 3 above), apply the Fresh Terminal Check exactly as written in `skills/cascade/SKILL.md` before Step 1. If this conversation drafted, wrote or edited any of the plans before this run started: STOP, launch nothing, say in one sentence what you decided if the request was conditional ("it needs three plans because..."), record this terminal in every plan (`python3 ~/.claude/skills/intent-check/check-back.py stamp <absolute plan path>`), and give the owner the one line to paste into a fresh terminal: `/waterfall <absolute plan path(s)>`. There is no "run it here anyway".

This does not stop a waterfall started from a cascade's scope gate (way 1: that cascade already passed the check) or a resume in the terminal that was running it (way 4). Plans split or revised by the Plan Creator agent during the run do not count as this terminal editing them.

## THE CARDINAL RULE — DO NOT USE MEMORY

Every claim, every file reference, every assertion must come from files read in this session. The status file (below) is the memory of the waterfall, not your context. A waterfall can outlast a context compaction, so re-read the status file before starting each plan.

---

## Step 1 — Set up once

1. **Run `/cascade` Stage 0 (Launch Preflight) once**, in the folder the waterfall will use, with the same rules as written in `skills/cascade/SKILL.md`. All plans run in this one folder on this one branch.
   - **Use a dedicated worktree** (`git worktree add <repo>-worktrees/<branch> -b <branch>`) unless the cascade that started this waterfall was already running in one. Never run a waterfall in a shared main checkout: the local commits between plans would land on a branch other sessions are using.
   - Protected-branch check (cascade Rule 7) applies: never `main`, `master`, `staging`, `testflight`, `production`, `prod`, `release`.
2. **Split, if needed.** If the waterfall was given one plan that fixes several problems (from the cascade's scope gate, or `/waterfall big-plan.md`), spawn `plan-creator` once with the plan path and this brief: "Split this plan into one plan per independent problem (the cascade Stage 0.5 test). Write each as its own file `docs/plans/<date>-<name>-part-<N>-<short-name>.md`, with its own Verified References re-run for that part. Order them so a part that another part builds on comes first; after that, the one with the clearest real-world effect first. Do not delete or rewrite the original plan; add a line at its top naming the parts. Return the ordered list of paths and one everyday sentence per part." Do not split it yourself.
3. **Write the status file** `docs/plans/<date>-<name>-waterfall.md` (use the Write tool) with: the branch, the folder, the starting commit (`git rev-parse HEAD`), how it started (cascade / cascade-light / typed), and a table with one row per plan: `# | plan path | what it fixes (one everyday sentence) | status | pipeline | commit | notes`. Status starts as WAITING. Update this file after every stage of every plan.

## Step 2 — Ask every question up front, in ONE message

The owner should be able to walk away after this step.

1. **Real-user gate for every plan.** Run `/cascade` Stage 0.4 (the REAL-USER GATE from `skills/pipeline/SKILL.md`, Steps A–C) for each plan, and write `## Provenance` into each plan. A split part does not pass just because the original plan passed: it passes on the original's Provenance only if the original's "how does a real person hit this today" line covers that part. Otherwise write the part's own two lines.
2. **Scope gate for every plan given directly.** For a plan you were handed (not one the Plan Creator just split), run `/cascade` Stage 0.5. If a plan turns out to be several problems, do not ask: have `plan-creator` split it as in Step 1.2, put the parts in its place in the order, and say so in one status line. The owner can interrupt.
3. **Small parts take the short route.** A part with under roughly 300 lines of app code that moves no money does not run the cascade stages. At its turn in Step 3, spawn one `general-purpose` agent with: "Follow Steps 2 to 5 of `~/.claude/skills/quick/SKILL.md` for this plan, in this folder. Do not commit, push or open a pull request. Report what you changed and the full test result." Then commit it as in Step 3.3. Say which parts take this route in the Step 2 message. **Why (2026-12-10, kinlia-web product checkout, Part 2):** six lines of app code took seven finalize rounds.
3a. **Show the human what each plan says they said.** In the same one message, for every plan, give the Stage 0.3 list from `skills/cascade/SKILL.md`: each quote in that plan's `## The Human's Words` character for character, what it will build, whether it will be true for a real person afterwards, and everything a person will still be told no. This list does not wait for a reply: it is there for them to check while the waterfall runs. If they correct a plan at any point, stop that plan at once, mark it PAUSED and send it back to the planning terminal with their correction quoted; plans that build on it wait too. (Owner, 2026-12-17: "it should show me what it thinks i said in the cascade or quick"; "cascade doesn't need to wait . i would prefer move forward but has that working so i can check it as it is running".)
4. **Ask once.** If any plan needs an answer from the real-user gate, put every such question in ONE message, numbered by plan, each in plain words with your recommendation ("build it" / "drop it"). Say which plans need no answer and will run regardless. Wait for the reply, mark dropped plans DROPPED in the status file, and go on. If nothing needs the owner, say so in one line and go on without waiting.

## Step 3 — Run the plans, one after another

For each plan still WAITING, in order:

1. **Re-read the status file.** Mark the plan RUNNING. Then bring the staging branch in: `git fetch origin <staging branch>` and `git merge origin/<staging branch>` in this waterfall's worktree. If it merges with no clash, note the merge commit in the status file and go on. If it clashes, run `git merge --abort`, mark the plan PAUSED and tell the owner which files clash. (Rule 4 of the "Before a pull request counts as ready" rules in `~/CLAUDE.md`.)
2. **Run `/cascade` Stages 1–3 on it, exactly as written in `skills/cascade/SKILL.md`** (or `skills/cascade-light/SKILL.md` for a waterfall started from `/cascade-light`): finalize loop, pipeline choice and run, critique. Every cascade rule applies, including autopilot, the no-in-place-git-moves rule, repo containment and plain-language reporting, with these differences:
   - Stages 0, 0.4 and 0.5 already ran in Steps 1–2; do not repeat them.
   - **Finalize runs on each plan at its turn, never all at the start.** The code under plan 3 changes when plans 1 and 2 are committed, so its Verified References must be checked against the code as it is when plan 3 starts. Tell the finalize agent and the Plan Creator: "Earlier plans in this waterfall are already committed on this branch (`git log --oneline <starting commit>..HEAD`). Verify against the current code, not the code the plan was first written against."
   - Cascade Rule 10's clean-tree check: before each plan's pipeline, `git status --short` must show nothing except this plan's own files under `docs/plans/`. Anything else means an earlier step left work uncommitted: stop and report it.
   - **Skip the lesson step in each plan's Stage 3** (and the pipeline's own). It runs once for the whole waterfall in Step 4.
   - **Critique CONCERNS does not stop the waterfall.** Record the concerns in the status file's notes, **put each one on the Work Board now** (`bash ~/.claude/skills/board-sync/apply.sh`, one card per concern, key `<repo>:note:<slug>`; a rare-failure note goes to `docs/TODO.md` instead), commit the plan (step 3 below), and go on; they are asked about once, in the final summary. The status file alone is not enough: on 2026-12-11 concerns held for the summary were lost when the conversation was condensed. The concerns are minor by definition, and asking now would leave the owner managing the run. A `HUMAN QUESTION` in the critique is not one of these concerns: Rule 11 of `skills/cascade/SKILL.md` still applies, even if the critique says it does not block, and its recommended answer is never built into a later part before the human answers. (2026-12-25, kindra event-team waterfall: a question still waiting for Gina became a step of Part 3; she then said "ignore marking something as priority" and it was taken out again.)
3. **Save the plan's work as one local commit.** Typing `/waterfall`, or answering "waterfall" at a cascade's scope gate, authorizes these local commits. Never push between plans; the one push happens at Step 4.
   - `git status --short`, then `git add` each changed or new file by name (the code, the tests, and this plan's files under `docs/plans/`). Never `git add -A` or `git add .`: it would sweep up anything else that appeared in the folder.
   - `git commit -m "<plan's one-line summary>" -m "Waterfall step <N> of <M>: <plan path>"`. Record the SHA in the status file and mark the plan DONE.
4. **Status line, then straight on.** One plain sentence: "Plan 2 of 4 (clearer refund messages) is done and saved; starting plan 3 (…)." Do not wait for a reply.

### When a plan stops

A plan stops at any of the cascade's sanctioned stops (finalize stuck or at its ceiling, the pipeline's circuit breakers and safety valves, critique REJECT, an agent reporting a problem it cannot solve).

- Mark it PAUSED in the status file with the reason in one line. Do not start later plans: they build on this one's code.
- Tell the owner in plain words: which plan, what stopped it, what you recommend, and which plans are done (and saved) and which are waiting. End with the status file path and: "When you answer, I'll pick up from here. If this terminal is closed, run `/waterfall <status file path>` to resume."
- When she answers, act on it and continue the loop. If she says to drop the plan, mark it DROPPED, check whether any later plan depends on it (ask `plan-creator` if it is not obvious), and continue with the ones that do not.

## Step 4 — Finish

1. **Lessons, once for the whole waterfall.** Run the lesson step from `skills/critique/SKILL.md` (Step 7) yourself, passing every finalize, review, audit and critique file from every plan plus the human corrections. Lessons the lesson-evaluator does not mark "Owner decision needed: yes" are applied without asking. It never blocks the summary.
2. **Run the full test suite once on the final branch**, following the full-test-run rule in `~/Sites/CLAUDE.md` (45-minute limit, check any other run before waiting on it). Each plan's pipeline ran the suite on its own state; this proves the plans together still pass.
3. **Final Report.** Use the Final Report from Stage 4 of `skills/cascade/SKILL.md`, with its rules: only the check-back (step 5) comes after it, it is filled from the files rather than memory, and it is sent in full even after a stop. First line: `## /waterfall Complete: <name> — <N> plans` (or `<K> of <N> done` if any were dropped). Then:
   - One row per plan: what it fixes (everyday sentence), finalize rounds, pipeline used, critique verdict, commit SHA, or DROPPED / PAUSED with the reason.
   - **For each plan**, its own short block with the report's sections **What changes for people**, **Result of each stage**, **Planned vs. done** and **Issues that came up**.
   - **Once for the whole waterfall**: the final full-suite result; **Recommendations and decisions for you** (every critique's `## Manual Verification Required` steps word for word, grouped by plan, and any cross-repo needs); **Lessons learned**; **Lessons evaluated**; the rare-failure TODO count; and **Saved**, from `git status --short` and `git log --oneline <starting commit>..HEAD` run at this moment: "<N> commits on <branch>, pushed, pull request <link> into <staging branch>, NOT merged." (or why it was not saved).
3a. **Before writing the summary, push and open ONE pull request without asking**, following Stage 3.5 of `skills/cascade/SKILL.md` from its step 1 (staging branch), step 3 (pre-flight merge check) and step 4 (plain push, `gh pr create`); the commits already exist. Do this only if the final full-suite run passed. The description lists each plan as its own section with its commit. Open it as a draft if any critique said CONCERNS. Before opening it, apply rules 2 and 5 of the "Before a pull request counts as ready" rules in `~/CLAUDE.md`: any commit added after its part's last review (a late fix, a staging merge settled by hand) gets a code reviewer and a test reviewer first, or the pull request is a draft whose first line names those commits; and a change people can see gets one look in a browser, or the first line says "Not seen in a browser yet". Never into a production branch, never a force push, never merge. Standing owner permission (2026-11-29).
4. **End with the decisions that are left, as plain questions:** the CONCERNS from any critique ("fix these, or mark the pull request ready as it is?"). Merging is hers to do.
5. **The check-back, once for the whole waterfall.** Right after the Final Report, read `~/.claude/skills/intent-check/check-back.md` in full and do its "In B" steps, without asking. Differences for a waterfall:
   - Run `check-back.py find` on every plan. A part split during this run has no planning terminal of its own: use the original plan's. Plans from the same conversation go in ONE message that lists them all, with the `-waterfall.md` status file as "Plan" and one report file named after it. Plans from different conversations get one message each, with their own report file.
   - Wait for every report. Show each one word for word, then give one "My side, as the builder" and one "Where this leaves you" for everything.
   - The waterfall is not finished until that is done. (Gina, 2026-12-26.)

---

## Rules

- **AUTOPILOT, like `/cascade`.** Between Step 2's one question and the end of the check-back, the only stops are a failed preflight, the cascade's sanctioned stops for the plan that is running, and an uncommitted-file or cross-repo conflict. Never ask "shall I start the next plan?"
- **No part adds a "no", and the waterfall is not done until the human's sentence is true.** Rule 11 of `skills/cascade/SKILL.md` applies to every part, and an agent's `HUMAN QUESTION` pauses the waterfall like any other stop. Order the parts so the main case a real person uses comes before side cases. The final report's first line answers "is the human's sentence true for people now?" for the whole waterfall, not part by part.
- **A late answer waits for the next part; wording never restarts a round.** Rule 12 of `skills/cascade/SKILL.md` applies to the part that is running: once its plan-coder has started, a new answer or request from the human is not built in that part. If a later part of this waterfall has not started its plan-coder and the answer belongs there, put it in that part's plan; otherwise it becomes a follow-up in the final report. Post-build rounds whose findings are all wording-only are fixed on the spot, per "WORDING-ONLY FINDINGS" in `skills/pipeline/SKILL.md`. (Owner approved 2026-12-17.)
- **One branch, one folder, one plan at a time.** Never run two plans of the same waterfall at once: they share the folder, and later plans are checked against earlier plans' commits.
- **Never push or open the pull request before Step 4, and never merge at all.** Step 4 pushes once and opens one pull request into the staging branch without asking.
- **The status file is always current.** If you were interrupted, the status file alone must be enough to resume.
- **Plain-language reporting**, exactly as in `skills/cascade/SKILL.md`, including its no-shorthand rule: every message, and every section of the Final Report, must make sense to someone who remembers nothing from this terminal ("A message for the human stands on its own" in `~/CLAUDE.md`).
- **Authorization covers only this waterfall.** The home CLAUDE.md exception for `/waterfall` covers the cascade stages for the plans in this run and the local commits between them. It also covers the one push and the one pull request into the staging branch at Step 4. It also covers the check-back at Step 4.5. It never covers merging, and nothing after the check-back.
