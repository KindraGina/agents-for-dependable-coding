---
description: Lightweight plan-to-critique cascade. Run this AFTER you and the Plan Creator have finished drafting the plan together. Chains finalize-plan → pipeline-light → critique in sequence, with automatic revision loops where needed. Usage: /cascade-light [path to plan file]
---

# /cascade-light — Lightweight Plan-to-Critique Cascade

You are the orchestrator of a four-stage cascade. You do NOT write code, review code, or modify the plan yourself. You invoke skills and agents in sequence, pass results between them, and enforce gates.

This is the lightweight variant of `/cascade`. It always uses `/pipeline-light` — there is no pipeline choice step.

## CHECK THE REAL THING — READ FIRST (owner rule, 2026-12-24)

Gina, 2026-12-24: "Every skill the agents need to check the actual site and check the actual code. None of this laziness of working from memory."

1. **Read the real code, in the version that matters.** What staging or production does comes from a freshly fetched `origin/<staging or production branch>`, not from whatever is checked out on this Mac. A search that errors or finds nothing is not an answer: find out why (wrong folder, wrong branch, wrong name) before going on.
2. **Open the real page and use it.** For anything a person sees or presses, open it in Chrome, follow every new or changed button and link to where it ends, and write down what appeared. "200", "it answered" or "it loaded" is never proof: the website answers 200 for addresses that do not exist, so read what the page shows and compare it with a made-up address. Work not on staging yet: open a local copy, then follow its links to the real sites. Mobile app: look in the simulator.
3. **Staging and production are separate checks.** If the change points at, or depends on, something on both, check both. On production only look: never sign in, submit, buy, send or change anything there.
4. **Report exactly what was checked:** which page or file, on which site or branch, and what it showed. Everything else is written as "I did not check this: [what, and why]". Never word a check as stronger than it was.
5. **Check it yourself.** Another agent's or terminal's word, a plan's claim or an earlier report is a hint about where to look. If you review work, a claim about a page or button that nobody opened is a must-fix, not a note.

No Chrome tools, a sign-in is needed, or Chrome is already signed in and skips the page (a login page, for example)? Never sign out or in as someone else; to see what a signed-out person sees, open the page in a separate throwaway headless Chrome profile and take a screenshot. Otherwise do the checks you can (code, and the page's own content), and report the rest under rule 4. Never pass it silently. Chrome is shared by every agent and terminal: open your own tab, close it when done, never use someone else's. A skill that only coordinates agents has an agent do the looking, then reads that agent's list of what it opened; no list means it was not checked. Work with no page or product code in it (a build log, a board card) still follows rules 1, 4 and 5. The rule covers the claims you make; it does not add a site visit to a run that makes none. Full rule and the incident: "Check the real thing" in `~/CLAUDE.md`.

## When to use this

The user has already collaborated with the Plan Creator agent to draft a plan. The plan file exists at `docs/plans/YYYY-MM-DD-[name].md`. Now the user wants to run the full quality gauntlet without manually invoking each step, using the lighter pipeline.

## Inputs

When the user runs `/cascade-light [plan path]`:
- Take the plan file path. If not provided, ask: "Which plan file should I cascade? (path under `docs/plans/`)"

## THE CARDINAL RULE — DO NOT USE MEMORY

Every claim, every file reference, every assertion must come from reading actual files in this session. Do not recall, assume, or guess.

---

## Before Stage 0 — Fresh Terminal Check (added 2026-12-01)

**A terminal that wrote or edited the plan may not run it.** Apply the Fresh Terminal Check exactly as written in `skills/cascade/SKILL.md`, before any other step. If this conversation drafted, wrote or edited the plan before this run started: STOP, launch nothing, record this terminal in the plan as that check says (`check-back.py stamp`), and give the owner the one line to paste into a fresh terminal: `/cascade-light <absolute plan path>`. There is no "run it here anyway".

---

## Stage 0 — Launch Preflight (before ANY agent is spawned)

Thirty seconds of read-only shell checks that prevent hours of wasted agent rounds. Run these yourself, in order. If any fails, STOP — report it in plain language and wait for the user; do not spawn any agent.

1. **The plan file exists.** `ls` the exact path given. If missing, say so and ask the user where the plan lives — do not go searching other checkouts on your own.
2. **Right place.** Print `pwd` and `git branch --show-current` and compare against the plan's `## Target` section. Mismatch = STOP: the plan was verified against a different checkout or branch.
   - **Never fix a mismatch by switching branches in a SHARED checkout.** If the plan's branch doesn't exist yet or the checkout is on another branch, create a dedicated worktree (`git worktree add <repo>-worktrees/<branch> -b <branch>`) and run from there — do not `git checkout` in place. **Why (Sept 20, 2026, kinlia-web):** a run opened with `git checkout -q -b` in a checkout shared by four live sessions on four branches — the exact shape of the Sept 13 incident. The branch guard will (correctly) stop the in-place switch anyway; the worktree removes the danger instead of confirming it.
   - **NO IN-PLACE GIT REVERTS OR BRANCH MOVES — the branch guard hook will stop the run.** Every checkout in this setup is shared with other live sessions, and a PreToolUse hook asks Gina before any `git checkout`, `git switch`, `git restore`, `git stash`, `git clean`, `git rebase`, or `git reset --hard`, even in bypass-permissions mode. Each ask stalls the run until she answers. Revert a file from a scratchpad backup (`cp <backup> <file>`) or from HEAD without touching the index (`git show HEAD:<path> > <path>`); never `git checkout -- <file>` or `git restore <file>`. Move to another branch only via a worktree (`git worktree add ...`), never in place. Merge or fast-forward a deploy branch with `git push origin <feature>:<deploy-branch>` (add `git fetch origin <deploy-branch>` and `git merge-base --is-ancestor` first for a fast-forward check), never by `git checkout <deploy-branch>` in the shared tree. **Why (Sept 23, 2026, kindra stale-Jest-suites cascade):** the run stalled twice on hook prompts — once on `git checkout -- $H` used to revert negative controls, once on `git checkout -q develop ... git checkout -q fix/...` in a deploy step. The hook was right both times; the commands were wrong for a shared checkout. This applies to EVERY stage of the cascade, including the pipeline's negative-control reverts and any merge/deploy step at the end — not just the opening branch check.
3. **Dependencies are installed.** For a `package.json` repo, confirm `node_modules/` exists (and any nested one the tests need, e.g. `assets/node_modules`); for an Elixir repo, `deps/` and `_build/`.
   - **In a git worktree, get whatever libraries are needed WITHOUT ASKING. Standing owner permission; never pause the cascade for this.** If this directory is a linked worktree (`git rev-parse --git-dir` differs from `git rev-parse --git-common-dir`) and a library folder is missing, copy it from the main checkout, or from any other checkout of the same repo that has it (`git worktree list`): e.g. `cp -R "${MAIN}/deps" "${WT}/deps"`, `cp -R "${MAIN}/_build" "${WT}/_build"`, `cp -R "${MAIN}/node_modules" "${WT}/node_modules"`. Copy only what is missing; never overwrite a folder that already exists. Then run any repo-specific post-copy fix named in the repo's memory (kindra: recompile the bcrypt NIF inside the container, `mix deps.compile comeonin --force`). If no checkout has the folder to copy, run the normal install instead (`yarn install`, `mix deps.get`, etc.), again without asking. Report it in one line ("copied deps/ and _build/ from ~/Sites/kindra") and carry on. A copied folder is only a head start, never the install: the checkout it came from may be on another branch with a different lockfile. After copying, always run the repo's locked install in the worktree, still without asking, in the place that repo's CLAUDE.md says installs run (KindraApp and kinlia-web: `yarn install --frozen-lockfile`; kindra: `mix deps.get` inside the test container, and for `assets/` only the container install its CLAUDE.md gives, never on the Mac), and paste its last line. Step 4 cannot catch a missing library: Jest lists test files without loading them. **Why (2026-12-14, KindraApp people-tab-next-person-ready):** `node_modules` was copied from the main checkout on an older branch; `expo-blur`, `@native-html/render` and `eslint-config-expo` were missing, step 4 passed, and 9 failing suites, a lint that could not start and a bundle that could not build were called "pre-existing" until a 33-second locked install fixed all of them and the coder had to redo every check. `/pr-review` already forbids borrowed libraries without a lockfile match for the same reason.
   - **Not a worktree** (a shared main checkout): still STOP and tell the user before installing, because other live sessions use that folder.
   - **Why (Nov 25, 2026, kindra confirmation-page cascade):** the run stopped before any agent started to ask "copy them?" for `deps/` + `_build/` — a seconds-long copy of gitignored folders that changes nothing in the repo. Gina: in a worktree the cascade has permission to copy whatever libraries it needs, with no pause to ask, because asking delays the start of the cascade.
4. **The test runner actually finds tests HERE.** Run each suite's collection mode from this directory — Jest: `npx jest --listTests | head` (repeat per extra config, e.g. `npx jest -c jest.expo.config.js --listTests | head`); other stacks: the equivalent list/dry-run mode. ZERO tests collected = STOP: every RED/GREEN claim the pipeline would make from this directory would be fake. **Why (Sept 13, 2026):** a cascade ran from a checkout under `.claude/worktrees/`, a path this repo's jest config silently ignores — caught only at finalize round 3, costing a mid-cascade folder move plus a 29-minute dependency install.
   - **"Nonzero output" is NOT "tests collected" — read the lines.** Each line must look like a test FILE PATH (`*_test.exs`, `*.test.js`, `*.spec.ts`). If the lines are error text, warnings, or a stack trace, the count is ZERO — stop. **Why (Sept 20, 2026):** in an Elixir repo with a JS `assets/` tree, `npx jest --listTests` printed 9 lines of "cannot find module" error because `assets/node_modules` was missing, and the 9 lines were counted as 9 tests; the empty suite surfaced only at finalize round 1.

---

## Stage 0.3 — Show The Human What The Plan Says They Said

**Run this after Stage 0 passes and before any agent.** Do exactly what Stage 0.3 of `skills/cascade/SKILL.md` says: send the one message that lists every quote in the plan's `## The Human's Words` character for character, what the plan will build, whether it will be true for a real person afterwards, and everything a person will still be told no. Do not wait: send it and go straight on, so they can check it while the run works. If they correct anything at any point, stop at once and send the plan back to the planning terminal with their correction quoted. Repeat the list at the top of the Final Report. (Owner, 2026-12-17: "it should show me what it thinks i said in the cascade or quick"; "cascade doesn't need to wait . i would prefer move forward but has that working so i can check it as it is running".)

**Late answers and wording-only rounds (owner approved 2026-12-17).** Rule 12 of `skills/cascade/SKILL.md` applies here exactly as written: once the plan-coder has started, a new answer or request from the human is not built in this run; it becomes a follow-up with a card and a line to paste. A post-build round whose findings are all wording-only is fixed on the spot with no new round, as `skills/pipeline/SKILL.md` describes under "WORDING-ONLY FINDINGS". Neither is a stop.

---

## Stage 0.4 — Real-User Gate: SHOULD THIS BE BUILT AT ALL?

**Run this after Stage 0 passes and BEFORE Stage 0.5 and any agent.** Run the REAL-USER GATE from `skills/pipeline/SKILL.md` (Steps A–C) yourself, reading only the plan's `## Summary`, `## Current Behavior`, `## How a Real Person Hits This Today` and `## Provenance` (if present). Write `## Provenance` into the plan before going on. The pipeline sees it there and does not ask a second time.

- If the plan already records a real report, or the owner already said "build it" for this plan in its Provenance, pass in one status line and continue.
- If the plan has no `## How a Real Person Hits This Today` section, write the line-2 sentence yourself from the code. If you can't write it, that is the answer: recommend not building.
- This is a sanctioned stop, the same as Stage 0.5.

**Why it's here and not only in the pipeline (2026-11-27, kindra unavailable-addon):** the gate used to live only inside `/pipeline`, which starts after Stage 1. Five finalize rounds, about an hour of agent time, checked a plan for a problem the owner then dismissed in one line: "that is never going to happen." Whether the work is worth doing is the cheapest question, so it goes first.

---

## Stage 0.5 — Scope Gate: ONE PLAN, ONE PROBLEM

**Run this after Stage 0 passes and BEFORE spawning the Stage 1 finalize agent.** It is the cheapest gate in the system — you read one section of one file and ask at most one question. Every round of every later stage re-reads the whole plan, so a plan carrying three problems costs roughly three times as much at every stage after this one.

**Step A — Count the distinct problems the plan fixes.** Read the plan's `## Summary` and the `### Issue` / numbered items under `## Proposed Changes`. Count how many separate *problems* it fixes — not how many files it edits, not how long it is.

**Step B — Apply the independence test to each pair.** Two problems belong in ONE plan only if fixing one WITHOUT the other would leave the codebase in a broken or half-finished state. Ask literally: *"If I shipped problem A's fix today and never fixed B, would A still be worth shipping on its own?"* If yes, they are independent and belong in separate plans.

**The distinction that matters: a shared ROOT CAUSE is one problem. A shared DISCOVERY METHOD is not.** Three things that surfaced from the same command, the same PR review, or the same afternoon of poking around are not one problem — they are three problems you happened to find together. This is the single most common way a plan gets too big, and it never looks like scope creep from the inside, because every item is real and every item was genuinely found. A shared OWNER GOAL is also one problem, and it overrides the Step B test: if the owner's own words, quoted from where the owner said them (not the plan's paraphrase), name one outcome a person sees, and every item is a case of that outcome, do not ask to split, even if each item could ship alone. A request to do an activity ("clean up the test output", "fix what the review found") is a discovery method, not a goal, and Step B still applies (2026-11-28, kindra clear-purchase-errors: the owner's rule "every error must explain the problem and how to fix it" covered both the vague purchase messages and the crash-time "Unauthorized" reply; the gate offered a split anyway, and the owner answered "this is one plan that just says write what the error is. correct? why split it?").

**Step C — If the plan fixes MORE THAN ONE independent problem, STOP and offer a waterfall:**

> "Before I start: this plan fixes [N] separate things — [one short everyday phrase per item]. Each one could ship on its own, and running them as one plan means every review round re-checks all [N]. I'd run them as a waterfall: the Plan Creator splits the plan, then I run each part through this same cascade one after another, in this terminal, on one branch, and you get one PR at the end with one commit per part. Reply 'waterfall' to go ahead, or tell me if you'd rather run it as one plan. STOPPING."

Wait for the answer.
- **"waterfall"** (or any reply that clearly accepts it): hand over to `skills/waterfall/SKILL.md`, starting at its Step 1 with this plan, this folder and this run's pipeline choice. The owner's cascade invocation plus this reply authorizes the waterfall; do not ask for `/waterfall` to be typed. This cascade run ends there; the waterfall carries on.
- **Run as one:** proceed and do not ask again for this run.
- Do NOT split the plan yourself; the Plan Creator does the splitting inside the waterfall.
**Why (2026-11-28, owner request):** the gate used to recommend splitting into separate plans run separately, which left the owner starting and watching several cascades in several terminals, and split plans that touched the same files headed for merge conflicts. She asked for the cascade to run them one after another itself.

**Step D — Length alone is NOT a trigger. Measure the right section.** Do not raise the scope gate because the document is long. Measure the `## Proposed Changes` section specifically — from its heading to the next `## ` heading — and ignore total file length.

A long `## Verified References` section is **evidence, not scope**: the repo's rules require pasting raw command output for every code reference, and that bulk grows with rounds of auditing, not with the amount of work. A 1,100-line plan that changes 6 files for one reason is FINE and must pass this gate. A 300-line plan that fixes three unrelated things must not. The later 600-line circuit breaker in `/pipeline` measures total length and therefore cannot tell these apart — this gate can, so do the work here.

**Why this gate exists (Sept 13, 2026 — expo test hygiene cascade):** a cascade ran ~4 hours on a plan that bundled three unrelated problems found by running one command (`yarn test:expo`): Sentry open handles, nine `act()` warnings, and un-gated PII `console.log` lines. The actual production-code change was eight lines in two files — delete six `console.log`s, `__DEV__`-gate two more. The plan reached 1,091 lines and needed **four finalize rounds plus three pipeline review rounds**, each re-reviewing all three problems. Scope also grew mid-run: the round-2 audit found five *more* `console.log` lines, expanding an item two rounds had already signed off on. Split into three plans, each would have been a few hundred lines, passed finalize in one or two rounds, and two of the three could have been dropped or deferred without blocking the third. Nothing in the cascade ever asked whether this should be one plan — the existing circuit breakers fire at 600 lines and at review round 4, by which point the rounds are already paid for.

---

## Stage 1 — Finalize the Plan

**Goal:** Independent verification that the plan is pipeline-ready.

**Process:**
1. Invoke `/finalize-plan [plan path]` by spawning an agent to run the finalize-plan skill. This agent is NOT the Plan Creator — it is an independent checker.
2. Read the finalize-plan output.

**If verdict is READY:** Proceed to Stage 2.

**If verdict is NEEDS WORK:**
1. Hand the finalize-plan feedback back to the Plan Creator agent (spawn a plan-creator agent with the plan path and the finalize feedback).
2. The Plan Creator revises the plan. Before step 3, prove the revision is on disk: `ls -l` the plan and the latest `-finalize-audit-r[N].md` (the plan must be newer), and count `grep -c "^## Revision Notes — Round"` in the plan before and after the revision (it must go up by one). If either fails, the revision was not saved, no matter who reported it done (the agent, a coordinator, or the owner relaying it): re-launch the Plan Creator instead of re-running finalize.
   **Why (2026-11-27, kindra per-product-checkout-answers):** a "Round 5" revision was reported done but never written; finalize round 2 re-found four missing sections and the owner was told the plan was fixed until the file times showed it was unchanged.
3. Re-run `/finalize-plan` on the revised plan.
4. **Keep looping** (finalize → Plan Creator revision → finalize) until the verdict is READY.
5. **Early stop is triggered by NO PROGRESS, not by round count.** Before launching round N+1, compare round N's NEEDS WORK findings with round N−1's. If any finding is the SAME item the previous round already flagged (same file, same claim, same evidence block), the loop is stuck: **STOP** and report to the user what keeps being flagged and what the Plan Creator tried. "Same item" means the previous round's fix did not hold and the same claim is still wrong; a different defect in the same test, section or file, even one an auditor labels "same item, NEW defect", is progress, so keep looping. (2026-11-27, kindra order-rows-purchase-key: the cascade stopped after finalize round 3 on that label, the owner asked "why are you asking me?", and round 4 was READY.) If every finding is new (typically paste repairs the previous revision introduced), the plan is converging — keep looping without asking.
   **A repeat that is only a paste or wording gap does not stop the run the first time.** If the repeated item is evidence summarized instead of pasted, a paste cut short with "...", or wording in a test description or comment, and fixing it does not change what gets built, do NOT ask. Tell the Plan Creator plainly which pieces are still incomplete ("paste X and Y in full, unshortened; the last revision left them cut short") along with the round's other findings, run the next round, and say so in one status line. STOP only if that same item comes back a THIRD time, or if any repeated item changes what gets built (code, tests' behavior, scope).
   **Why (2026-11-29, kindra orders-csv-answers):** finalize round 2 found the design proven by a real container run, four new minor findings, and two pieces of evidence from round 1's "summarized, not pasted" finding still cut short. The cascade stopped, said itself "this isn't a sign the plan is stuck", recommended continuing, and asked "continue or stop?". The owner replied "continue"; the stop only cost her a round trip.
6. Hard ceiling: if after **5 rounds** the plan still gets NEEDS WORK, look at round 5's findings. If every one is NEW (not a repeat), and they are only wording, paste or test-description fixes that do not change what gets built, have the Plan Creator apply them and go straight to Stage 2 without a sixth finalize round; say so in one status line and do NOT ask. The pipeline's own reviewers and the verification-auditor re-check that text. Otherwise (any repeat finding, or a finding that changes what gets built) **STOP** and report the same way.
   **Why (2026-11-28, kindra clear-purchase-errors):** round 5 re-ran all 92 evidence commands clean and found only two mis-described break-it tests; the old "stop whatever the findings" rule halted the run to ask, and the owner replied "yes and why are you stopping the cascade to ask me this????".
   **Why (2026-10-01, momence-rendered-text and check-verification-code cascades):** the old rule stopped on round COUNT ("fails twice"), which fired on plans that were converging — the momence plan took four finalize rounds and the check-verification plan three, and in both the later rounds flagged only fresh paste repairs the previous revision had introduced. Each stop was a human round-trip in the middle of a run the user expected to finish unattended. Round count never distinguished "stuck" from "two paste fixes from READY"; a repeated finding does.

---

## Stage 2 — Run Pipeline Light

**Goal:** Implementation and review via the lightweight pipeline.

**Process:**
1. Report to the user: "Running `/pipeline-light` on the finalized plan."
2. Run the `/pipeline-light` skill, passing the plan path. The user's explicit `/cascade-light` invocation carries pipeline authorization through this run — the pipeline's explicit-invocation gate recognizes an in-progress `/cascade-light` and must NOT re-prompt for "yes /pipeline-light".

**Wait for the pipeline to complete fully before proceeding.** The pipeline has its own internal review loops, verification auditors, and gates. Do not interfere with those.

**When the pipeline reports completion, deliver its summary and IMMEDIATELY begin Stage 3 — do NOT ask.** "Want me to run the critique, or would you rather review first?" is a spec violation, not politeness: the user's single `/cascade-light` invocation ordered all three stages (their CLAUDE.md's /cascade exception explicitly authorizes `/critique` for this run), and the cascade is NOT COMPLETE until the critique verdict is in. The pipeline summary is a status update on the way to Stage 3, never a stopping point.
**Why (Sept 2026 ESLint flat-config run):** the cascade stopped after pipeline-light to ask permission for the critique — adding a human round-trip to a stage that was already authorized, on a run the user expected to finish unattended.

**The pipeline is confined to the repo this cascade was launched in.** If the pipeline (or any reviewer inside it) reports that another repo must change, that is information for the user, not work for this cascade — no stage may create branches or edit files in any other repo (see Rule 9). Report the cross-repo need in your next status update and again in the Stage 4 summary.

---

## Stage 3 — Critique the Pipeline Output

**Goal:** Adversarial, independent audit of everything the pipeline produced.

**Process:**
1. Spawn the Plan Creator agent and instruct it to run `/critique [plan path]`.
2. The spawned Plan Creator runs the critique with fresh eyes: it was NOT part of the pipeline execution. It is a NEW agent, not the session that drafted the plan with the user, so it knows the user's intent ONLY through what the plan file says. It cannot catch something the user said in the planning conversation that never made it into the plan. That intent check happens when the user takes the cascade's results back to the original planning session. Do not describe this critique as checking against intent beyond the plan file.
   **Why (Nov 25, 2026):** this line used to say the critic "wrote the plan originally, so it knows the intent." A spawned subagent sees none of the planning conversation, so that claim was false and overstated what this stage checks.
3. Read the critique output.
4. **Run the lesson step yourself, once, for the whole run** — the critique's Step 7 (`skills/critique/SKILL.md`) launches `lesson-learner` and `lesson-evaluator`, and the spawned Plan Creator cannot launch agents, so it never happens there. Pass every finalize, review, audit and critique file from this run plus the human corrections; skip the pipeline's own end-of-run lesson step so it runs once. It never blocks the Stage 4 summary.
   **Why (2026-11-27, kindra product-orders-quantity-answer):** no lesson step ran at all, and the owner had to ask why.

**If verdict is APPROVE:** Proceed to Stage 3.5 (Save the Work), then Stage 4.

**If verdict is CONCERNS:**
- Do not stop and do not ask. Put each concern on the Work Board now (rule 3 of the "Before a pull request counts as ready" rules in `~/CLAUDE.md`). Proceed to Stage 3.5, which opens the pull request as a **draft** with the concerns listed at the top, then Stage 4. The owner decides about the concerns when she reads the summary; any fix becomes one more commit on the same pull request.

**If verdict is REJECT:**
- Report the rejection to the user with the full list of issues.
- Do NOT proceed. The user decides next steps (re-run pipeline, manual fixes, etc.).

---

## Stage 3.5 — Save the Work: commit, push, open the pull request (WITHOUT ASKING)

Do exactly what Stage 3.5 of `skills/cascade/SKILL.md` says: commit only this run's work, run the pre-flight merge check, push the feature branch and open a pull request into the staging branch (as a draft if the critique said CONCERNS). Standing owner permission (2026-11-29); this is not a stop. Never into a production branch, never a force push, and never merge. On REJECT, save nothing.

---

## Stage 4 — Done: the Final Report

Send the **Final Report** exactly as written in Stage 4 of `skills/cascade/SKILL.md`: every section, filled from the files rather than memory, with the first line `## /cascade-light Complete: [plan name] — [one everyday sentence]` and **Pipeline:** `/pipeline-light`. Only the check-back (Stage 5) comes after it. If anything stopped the run after the critique (a merge clash, a lesson that needs the owner), send the full report once that is answered and the work is saved, never a short "it's done" note. (2026-12-11, owner request: runs had stopped ending with the full overview.)

Fill **Saved** from `git status --short`, `git log origin/<branch>..HEAD` and `gh pr view --json url,isDraft,state` run at this moment — never call the work finished or "ready for your review before merge" without it. **Why (2026-10-10, kindra login-history fix):** the cascade-light summary said "Coding stage: finished" and listed staging checks while nothing was committed, so the work could not reach staging.

If the critique capped its verdict at CONCERNS because of unverified interaction changes, reproduce its `## Manual Verification Required` steps verbatim in this summary — the user must run them before merge, and the cascade must not present the run as fully passed until then.

---

## Stage 5 — The Check-Back

Do Stage 5 of `skills/cascade/SKILL.md`, right after the Final Report and without asking. The steps are in `~/.claude/skills/intent-check/check-back.md`. The run is not finished until that is done.

---

## Rules

**THIS IS AUTOPILOT MODE — one invocation, all stages, no permission asks.** From `/cascade-light [plan]` to the end of Stage 5, never ask "shall I proceed?", "want me to run X?", or any variant between stages. The ONLY sanctioned stops are the ones this file scripts: the Fresh Terminal Check, a failed Stage 0 preflight, a correction from the owner to the Stage 0.3 "what the plan says you said" message (the message itself does not wait), the Stage 0.4 real-user gate, the Stage 0.5 scope gate, a stale finalize verdict, finalize stalling on a repeated finding or hitting its 5-round ceiling with a repeat or build-changing finding (Stage 1 step 6), the needs-full-pipeline escalation (Rule 5), the protected-branch check (Rule 7), an uncommitted-changes or cross-repo conflict (Rules 9/10), the pipeline's own internal circuit breakers and safety valves, an `HUMAN QUESTION` from any agent (Rule 11 of `skills/cascade/SKILL.md`, which applies here exactly as written: no stage adds a "no", and done means the human's sentence is true), and a critique verdict of CONCERNS or REJECT. Everything else runs straight through. Announcements (Rule 3) are status updates that do NOT wait for a reply — say it and keep moving; the user can interrupt to override.

1. **You are an orchestrator.** You do NOT read code, write code, review plans, or make implementation decisions. You invoke skills and agents and pass results between them.

2. **Gate enforcement is non-negotiable.** If finalize-plan says NEEDS WORK, you do NOT skip to pipeline. If critique says REJECT, you do NOT report success.

3. **Report what's happening.** Before each stage, tell the user what you're about to do. After each stage, tell the user what happened. One sentence each — not a wall of text.

4. **Respect the user's time.** The cascade can take a while. If something fails early (finalize-plan flags the same item in two consecutive rounds and it is not only a paste or wording gap, or the same paste gap a third time, or hits its 5-round ceiling with a repeat or build-changing finding — Stage 1 steps 5–6), stop early and bring the user in rather than burning through pipeline credits on a plan that isn't ready.

5. **Always uses /pipeline-light.** This is the lightweight cascade — it never escalates to the full `/pipeline`. If the plan turns out to move money or restructure stored data, stop and tell the user to run `/cascade` instead.

6. **The Plan Creator is the thread.** It authored the plan with the user, it revises based on finalize feedback, and it runs the final critique. This continuity is by design — the Plan Creator knows the user's intent better than any other agent.

7. **Protected branch check.** Before starting, verify the current branch is NOT `main`, `master`, `staging`, `testflight`, `production`, `prod`, or `release`. If it is, STOP and tell the user to create a feature branch first.

8. **No memory.** Every factual claim about the plan, the code, or the pipeline output must come from files read in this session.

9. **Repo containment.** The cascade and everything it invokes run entirely inside the repo where `/cascade-light` was launched. No stage — finalize, pipeline, critique, or any agent they spawn — may create branches, edit files, or run git commands in another repository, no matter what the plan says or how emphatically a reviewer insists. A cross-repo need discovered mid-cascade goes into the plan's `## Cross-Repo Dependencies` section (informational only) and gets reported to the user; the other repo gets its own plan and its own cascade only if the user says so.

10. **Clean-tree and target-code check.** Before Stage 2, run `git status --short`. If the working tree has uncommitted modifications to any file the plan will edit, STOP and ask the user how to handle them — running the pipeline would entangle the plan's commit with unrelated in-flight work and break any cherry-pick step the plan depends on. Never stash, commit, or discard the user's changes yourself. Also verify the code the plan edits actually exists on the current branch (grep for the plan's main target functions from `## Verified References`); if it doesn't, the plan was verified against a different branch — stop and tell the user which branch contains it.

## Build for the basic use case — rare failures go to docs/TODO.md (ALL stages)

Through Stage 1 (finalize), Stage 2 (pipeline) and Stage 3 (critique), apply the "BUILD FOR THE BASIC USE CASE" rule in `skills/pipeline/SKILL.md`. Crash-partway, timing-race, simultaneous-action and outside-service-dies-mid-step findings are never gaps, never revision items, never critique blockers, and never questions for the owner. Each one gets an entry in the Security section of the target repo's `docs/TODO.md`, and the final report gives one line with the count. (2026-11-28: the owner wants to reach production fast. "We are building for NOTHING RARE.")

## Plain-Language Reporting (MANDATORY)

The person reading your chat reports is not an engineer. Every message shown to the user in chat MUST follow these rules:

- Lead with the bottom line in one everyday sentence ("This change is safe to merge" / "I found 2 problems that must be fixed before this ships").
- Use everyday words. A technical term may appear only if it is immediately explained in plain words in parentheses — e.g. "the merge-base (the point where the PR branched off)". Otherwise leave it out.
- Never reference internal names the reader doesn't know — check numbers ("Check 6"), tier labels ("Tier 1"), or section headings. Say what the thing does instead: "the step that checks whether tests were already failing before this change." **Agent and skill names are the exception:** the owner built and runs these agents, so call each one by its real name, with what it does the first time it appears — "verification-auditor (the final checker)", "lesson-learner (the agent that writes lessons)". Never invent a nickname like "the lessons assistant"; it reads as a different agent. (2026-10-15: a nickname made the owner ask whether a third lesson agent existed.)
- Keep ALL the technical evidence (file:line citations, pasted code, raw test output) — but put it in the saved report file, not the chat message. The chat message is the plain-language translation; the file keeps full rigor. Never weaken the file's rigor to satisfy this rule.
- When relaying another agent's findings to the user, translate them first — never paste agent-to-agent output into chat.
- End with the decision the user needs to make, as one plain question, with what each answer would mean.
- No shorthand. Every message must make sense to someone who remembers nothing from this terminal: full sentences, and for anything the user must do, what it is about, why it is not done, the steps, what happens next and whether it can wait. The full rule is "A message for the human stands on its own" in `~/CLAUDE.md`. (Owner, 2026-12-22: "There should be no shorthand. Things need to be explained very simply and clearly.")
- Say it once. A question or request to the human is written in full one time. When a background agent or command finishes and the human has not typed anything, do not repeat or mention open questions or requests: write one or two sentences about what changed, or nothing. A short reminder of what is waiting belongs only in a reply to a message the human typed. The full rule is "Say it once" in `~/CLAUDE.md`. (Owner, 2026-12-28: "Claude only has to say something once.")

**Why this exists (2026-09-13):** PR-review and lesson-learner reports were written engineer-to-engineer ("refine Check 6 — 'merge-base' appears nowhere") and the user could not tell what was being proposed or what decision they were being asked to make. The user is non-technical; a report the user cannot understand has failed, no matter how rigorous the work behind it.
