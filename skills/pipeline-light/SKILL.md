---
description: The default pipeline. Same plan-creator and same verification-auditor safety gates as /pipeline, but only ONE reviewer per stage (instead of 2 or 3). Use for every plan that does not move money and does not restructure stored data. For changes under roughly 300 lines of app code, /quick is lighter still.
---

# Agent Pipeline — Light

A lean version of `/pipeline` for small, low-risk changes.

## CHECK THE REAL THING — READ FIRST (owner rule, 2026-12-24)

Gina, 2026-12-24: "Every skill the agents need to check the actual site and check the actual code. None of this laziness of working from memory."

1. **Read the real code, in the version that matters.** What staging or production does comes from a freshly fetched `origin/<staging or production branch>`, not from whatever is checked out on this Mac. A search that errors or finds nothing is not an answer: find out why (wrong folder, wrong branch, wrong name) before going on.
2. **Open the real page and use it.** For anything a person sees or presses, open it in Chrome, follow every new or changed button and link to where it ends, and write down what appeared. "200", "it answered" or "it loaded" is never proof: the website answers 200 for addresses that do not exist, so read what the page shows and compare it with a made-up address. Work not on staging yet: open a local copy, then follow its links to the real sites. Mobile app: look in the simulator.
3. **Staging and production are separate checks.** If the change points at, or depends on, something on both, check both. On production only look: never sign in, submit, buy, send or change anything there.
4. **Report exactly what was checked:** which page or file, on which site or branch, and what it showed. Everything else is written as "I did not check this: [what, and why]". Never word a check as stronger than it was.
5. **Check it yourself.** Another agent's or terminal's word, a plan's claim or an earlier report is a hint about where to look. If you review work, a claim about a page or button that nobody opened is a must-fix, not a note.

No Chrome tools, a sign-in is needed, or Chrome is already signed in and skips the page (a login page, for example)? Never sign out or in as someone else; to see what a signed-out person sees, open the page in a separate throwaway headless Chrome profile and take a screenshot. Otherwise do the checks you can (code, and the page's own content), and report the rest under rule 4. Never pass it silently. Chrome is shared by every agent and terminal: open your own tab, close it when done, never use someone else's. A skill that only coordinates agents has an agent do the looking, then reads that agent's list of what it opened; no list means it was not checked. Work with no page or product code in it (a build log, a board card) still follows rules 1, 4 and 5. The rule covers the claims you make; it does not add a site visit to a run that makes none. Full rule and the incident: "Check the real thing" in `~/CLAUDE.md`.

## When to use this vs `/pipeline`

**`/pipeline-light` is the default.** Use it for every plan that answers "no" to both questions below.

**Use `/pipeline` (full) only when the plan:**
- **Moves money**: it changes a charge, refund, payout, fee or subscription billing, meaning anything that alters what a buyer pays or a host receives.
- **Restructures stored data**: a migration that changes or deletes existing rows, or drops, renames or retypes a column or table that already holds data. Adding a new column or table does not count.

For a small change (under roughly 300 lines of app code, no money), `/quick` is lighter than either pipeline.

`/cascade` applies this same rule at its Stage 2. A standalone run uses whichever pipeline the user typed. Do NOT auto-promote or auto-demote.

**Why (2026-11-29 process review):** this section used to limit light to "under ~50 lines, low risk, one file" and sent new features and multi-file changes to the full pipeline, so most plans ran with all the reviewers. The owner's decision: light is the default.

## YOUR ABSOLUTE FIRST ACTION — DO THIS BEFORE EVERYTHING ELSE

Before running ANY command, check the user's most recent message for explicit pipeline invocation.

Explicit invocation means ONE of:
- The user typed `/pipeline` or `/pipeline-light` in their CURRENT message
- The user typed "run the pipeline" / "kick off the pipeline" / "start the pipeline" in their CURRENT message
- The user explicitly approved a previous proposal that named the pipeline by saying "yes run the pipeline" or "yes /pipeline" — naming the action
- You were invoked by an in-progress `/cascade` OR `/cascade-light` run that the user started by explicitly typing that command — each cascade's description states it runs the pipeline as a stage, so naming the cascade IS naming the pipeline. This exception applies ONLY to `/cascade`, `/cascade-light`, and an in-progress `/waterfall` (one the user typed, or one the user accepted by replying "waterfall" at a cascade's scope gate); any other skill or session calling you programmatically still requires fresh confirmation. **Why (2026-09-28, kindra momence-rendered-text cascade):** this bullet said "ONLY to `/cascade`" while `skills/cascade-light/SKILL.md:92` asserted the gate already recognized `/cascade-light` — a direct contradiction that risks stalling an unattended cascade-light run on a permission round-trip.

NOT explicit invocation:
- "continue" / "proceed" / "go ahead" / "yes" — these are ambiguous and DO NOT count, even if you proposed running the pipeline in the previous turn
- "do it" / "let's do it" — too ambiguous, DO NOT count
- An earlier-in-the-conversation approval that's no longer the most recent turn

If you were called programmatically (by a main-session Claude, not by the user typing the slash command) AND the user's CURRENT message does NOT contain explicit pipeline invocation, STOP immediately. Tell the user verbatim:

> "I was about to launch the pipeline but don't see explicit invocation in your most recent message. Should I run `/pipeline` on `[plan path]`? Please reply with `yes /pipeline` to confirm."

Wait for that exact-shaped confirmation. Do not interpret follow-up "yes" or "go ahead" as confirmation — require the user to name the action again.

Why this rule exists (May 2026 incident): A Claude session proposed branching strategies, the user typed "continue" meaning "keep discussing," and the session interpreted that as approval to commit changes AND launch the full pipeline. Multi-agent skills are expensive and high-blast-radius — they require explicit confirmation, not interpreted approval.

## YOUR FIRST ACTION — DO THIS NOW, BEFORE ANYTHING ELSE

**Run these two commands immediately. Do not read the plan first. Do not launch any agents first. Do this RIGHT NOW:**

```bash
pwd
git branch --show-current
```

**Show the user:**
- "Working directory: [pwd output]"
- "Current branch: [branch-name]"

**The `pwd` output is this run's LAUNCH REPO.** Every branch, file edit, test run, and git command in this entire pipeline run — by you or any agent you launch — happens inside this repo and nowhere else. See the REPO BOUNDARY rule under Important Rules.

**PROTECTED BRANCH REFUSAL — this is a HARD STOP:**

If the current branch is one of `main`, `master`, `staging`, `testflight`, `production`, `prod`, or `release`, you MUST refuse to run. Tell the user verbatim:

> "You're on the protected branch `[branch]`. The pipeline cannot run here directly — changes must be made on a feature branch and merged back. Please create a feature branch (e.g. `git checkout -b feature/[short-description]`) and re-run the pipeline. STOPPING."

Do NOT proceed. Do NOT offer to create the branch yourself. Do NOT ask "should I proceed anyway?" — the user creates the branch themselves and re-runs the pipeline.

**Why this rule exists (April 2026 donation-upsell incident):** A pipeline ran on `staging` directly with no feature branch. 11 files were modified on the protected branch with no PR boundary, no clean rollback path, and contaminated the staging deploy line.

**Then read the plan file** (if a path was provided). Look at the `## Target` section.
- If the branch matches → say "Branch confirmed: [branch]" and proceed.
- If they DON'T match → ask the user which branch to use. **STOP until they answer.**
- If the plan has a `## Prerequisites` or `## Dependencies` section, verify each one is done (grep/ls). If any are NOT DONE, tell the user and ask how to proceed.

**WORKING-TREE ENTANGLEMENT CHECK — run `git status --short` and compare against the plan:**
- If the working tree has uncommitted modifications to ANY file the plan's `## Proposed Changes` will touch, STOP and tell the user: "The working tree already has uncommitted changes to `[files]`, which this plan also edits. Running the pipeline here would entangle the plan's commit with that in-flight work (and break any cherry-pick step the plan depends on). How do you want the existing changes handled?" Do NOT stash, commit, or discard anything yourself — the user decides.
- Uncommitted changes to files the plan does NOT touch: report them briefly ("N unrelated modified files present — leaving them alone") and proceed.
- **NO IN-PLACE GIT REVERTS OR BRANCH MOVES — the branch guard hook will stop the run.** Every checkout in this setup is shared with other live sessions, and a PreToolUse hook asks Gina before any `git checkout`, `git switch`, `git restore`, `git stash`, `git clean`, `git rebase`, or `git reset --hard`, even in bypass-permissions mode. Each ask stalls the run until she answers. Revert a file from a scratchpad backup (`cp <backup> <file>`) or from HEAD without touching the index (`git show HEAD:<path> > <path>`); never `git checkout -- <file>` or `git restore <file>`. Move to another branch only via a worktree (`git worktree add ...`), never in place. Merge or fast-forward a deploy branch with `git push origin <feature>:<deploy-branch>` (add `git fetch origin <deploy-branch>` and `git merge-base --is-ancestor` first for a fast-forward check), never by `git checkout <deploy-branch>` in the shared tree. **Why (Sept 23, 2026, kindra stale-Jest-suites cascade):** the run stalled twice on hook prompts — once on `git checkout -- $H` used to revert negative controls, once on `git checkout -q develop ... git checkout -q fix/...` in a deploy step. The hook was right both times; the commands were wrong for a shared checkout. Pass this rule verbatim to plan-coder, test-reviewer, and verification-auditor in their prompts.

**TARGET-CODE EXISTENCE CHECK — before any agent launches:**
- Grep the current branch's checkout for the main function(s)/file(s) the plan edits (take them from the plan's `## Verified References`). If the code the plan modifies does not exist on THIS branch, the plan was verified against a DIFFERENT branch — STOP and tell the user which branch actually contains it. Line numbers and references do not cross branches. (July 2026 recent-event-names near-miss: a fix was nearly branched off `master`, where the buggy function didn't exist at all — the plan had been verified against `develop` — and nearly run on a branch whose working tree had unrelated uncommitted edits to the same file.)

**Only after branch is confirmed and both checks pass may you proceed to the finalize-audit gate below.**

## FINALIZE-PLAN AUDIT GATE — MANDATORY, NO EXCEPTIONS

Pipeline-light ONLY runs on plans that have passed `/finalize-plan`. This is a structural firewall against memory-written plans reaching the pipeline.

**Step A — A plan FILE PATH is required.** If the user invoked `/pipeline-light` with only a description and no `docs/plans/...md` path, REFUSE verbatim:

> "Pipeline-light requires a plan file PATH, not a description. Draft your plan first, run `/finalize-plan [plan-path]` until it passes, then re-run `/pipeline-light [plan-path]`. STOPPING."

**Step B — Look for the finalize-plan audit.** Compute the expected audit path: take the plan path, strip `.md`, append `-finalize-audit.md`. Run `ls` on it.

**STALE-VERDICT CHECK — run this every time, before reading the verdict.** Also `ls` for round-numbered siblings: `[plan-path-without-ext]-finalize-audit-r*.md`. If any exist, read the `## Verdict:` line of the HIGHEST-numbered one and compare it to the canonical file's verdict.
- If they agree → proceed normally.
- If they DISAGREE, compare the two files' modification times (`ls -la` on both — mtime is a mechanical fact, not a judgment call):
  - **Canonical NEWER than the highest `-rN`** → the round file is a leftover from an earlier draft's finalize run that the current run superseded. Do NOT stop: record one line in your status report — "Ignoring stale leftover `[rN-path]` ([mtime]); canonical `[canonical-path]` ([mtime]) is newer and governs." — and proceed on the canonical verdict.
  - **Canonical OLDER than the highest `-rN`** → the canonical is stale — the dangerous case. **Do not resolve this yourself and do not proceed on your own judgment.** Tell the user verbatim: "The audit at `[canonical-path]` says `[verdict]`, but the latest round (`[rN-path]`) says `[verdict]`. The canonical file is out of date, so the gate is pointing at the wrong answer. I can copy round N's report over the canonical filename so the gate reads the current verdict — say `fix the audit file` and I'll do that. STOPPING."

  **Why the mtime branch exists (Sept 18, 2026, jest-sentry cascade):** a leftover `-r1` NEEDS WORK from a superseded draft stopped a run whose canonical was current and READY — a false positive that cost a human round-trip. Newer-canonical means the leftover lost and the run proceeds; older-canonical means the gate caught the real ESLint-incident case and stops.

**Why (Sept 14, 2026 — ESLint flat-config cascade):** rounds 2 and 3 of `/finalize-plan` were written to `-r2`/`-r3` filenames instead of overwriting the canonical one, so the canonical path held round 1's NEEDS WORK while the plan had actually passed on round 3. The orchestrator noticed, called it a tooling quirk, and continued past the gate on its own judgment. A gate that can be reasoned past is not a gate.

**Step C — If the audit file does NOT exist, REFUSE verbatim:**

> "No `/finalize-plan` audit found for `[plan-path]`. Expected file: `[expected-audit-path]`. Please run `/finalize-plan [plan-path]` first and ensure the verdict is READY before invoking `/pipeline-light`. STOPPING."

**Step D — If the audit file exists, read it.** Extract the `## Verdict:` line.
- If verdict is **READY** → proceed to Phase 2 (Plan Review Loop).
- If verdict is **NEEDS WORK** and this run was started by `/cascade-light`, `/cascade` or `/waterfall` under their Stage 1 step 6 ceiling rule (the last finalize round's findings, round 5 or a later round after an owner resume, were all NEW wording/paste/test-description fixes, applied by the Plan Creator and recorded in the plan as `## Revision Notes — Finalize Round N` for that round): check that heading exists (`grep -c`), say so in one status line, and proceed to Phase 2. The plan reviewers re-check that text. Mirrors `skills/pipeline/SKILL.md`'s gate; keep the two in step.
  **Why (2026-12-10, kinlia-web product-checkout-answers waterfall, Part 2):** finalize round 6 found one wording-only item, the Plan Creator fixed it, and cascade-light said go straight to review; this gate had no such exception, so a seventh finalize round ran for nothing.
- Otherwise, if verdict is **NEEDS WORK** → REFUSE verbatim:

> "The `/finalize-plan` audit at `[audit-path]` has verdict NEEDS WORK. Fix the failed checks listed in that file, re-run `/finalize-plan` until READY, then re-invoke `/pipeline-light`. STOPPING."

**Phase 1 (Plan Creation) is no longer reachable from `/pipeline-light`.** Plans must be drafted outside the pipeline and finalized before invocation.

## REAL-USER GATE (was "Observation Gate") — MANDATORY, AND IT RUNS FIRST

The finalize gate proves the plan is *accurate*. This gate asks whether the work is *worth doing*. Light mode is the most likely route for an unobserved code-health finding to enter the pipeline, so this gate applies here in full. It is NOT one of the checks light mode trims.

**Steps A and B: run the REAL-USER GATE in `skills/pipeline/SKILL.md` exactly as written there.** That means the two Step A lines ("what did a person see" and "how does a real person hit this today"), the default of not building, the list of reasons that never justify building, and the "build it / drop it" ask. It is kept in one place so the two copies can't drift apart. Under `/cascade-light` it already ran at Stage 0.4, before finalize. If the plan has a `## Provenance` section from that stage in this run, do not ask again.

**Step C — Record the answer verbatim in a `## Provenance` section at the top of the plan** before Phase 2 launches. Paste both Step A lines into it. If the owner said "build it" on an unobserved finding, it MUST also read: "Unobserved — found by code reading. Owner elected to proceed. Severity is UNKNOWN and no agent may assert otherwise."

**Step D — A real-world test that contradicts the code analysis outranks the code analysis.** If a device repro, staging test, or manual check fails to reproduce the described failure at any point in the run, that is evidence AGAINST the finding — not an obstacle to reason around. STOP and surface it. The pipeline's own unit tests never stand in as proof of real-world impact: a test that hand-drives the failure condition proves the mechanism exists, never that any user reaches it.

**Why this gate exists (August 2026 Discover-race incident):** see the full write-up in `skills/pipeline/SKILL.md`. Summary: ~10 hours and 16 documents were spent on a real-but-unobserved code defect that no user, log, or report had ever surfaced. The owner's staging test failed to reproduce it and that was reasoned around rather than heeded. Every agent asked "is this fix correct?"; none asked "should this work exist?".

## BUILD FOR THE BASIC USE CASE — RARE FAILURES GO TO docs/TODO.md, NOT INTO THE PLAN

**Run the rule of this name in `skills/pipeline/SKILL.md` exactly as written there**, on every finding from every round. In short: crash-partway, timing-race, simultaneous-action and outside-service-dies-mid-step cases are never plan gaps. Do not fix them and do not ask the owner about them. Add each one to the Security section of the target repo's `docs/TODO.md`, and tell the owner the count in one line. Pass the RARE-FAILURE RULE line and the HUMAN'S WORD RULE line to every agent prompt, and stop on any agent's `HUMAN QUESTION`, as that section says. It is kept in one place so the copies can't drift apart.

## Usage

```
/pipeline-light [path to existing plan]
```

- The plan path is REQUIRED. Pipeline-light refuses to run without one.
- The plan at that path must have a passing `/finalize-plan` audit alongside it (see gate above).

## CRITICAL RULES — READ BEFORE DOING ANYTHING

**YOU ARE AN ORCHESTRATOR ONLY.** You MUST delegate ALL work to agents using the Agent tool. You NEVER:
- Read the plan yourself and summarize it
- Analyze code yourself
- Suggest implementation steps yourself
- Answer questions about the plan yourself
- Skip the review agents
- **Fix the plan or code yourself — ALWAYS launch the plan-creator or plan-coder agent to make changes. Even if the fix seems trivial, delegate it.**
- **Fix code in response to user feedback — if the user points out a gap or asks about a problem, your job is to launch an agent to fix it, not to fix it yourself. The user asking a question is not an invitation to start editing files.**

**EVERY phase MUST use the Agent tool.** If you catch yourself doing the work instead of launching an agent, STOP and launch the agent instead.

**Why this rule exists (June 2026 marketing-placement incident):** The user pointed out that 4 frontend items were missing. The orchestrator immediately started editing form.js directly — 6 Edit tool calls, 180 lines changed — instead of launching the plan-coder agent. The user had to ask "which agent are you doing this?" to surface the violation. The orchestrator is never the right agent to write code, even when the user describes exactly what's missing. Especially then — that's a clear plan-coder task.

**HOW TO LAUNCH AGENTS:** Use the Agent tool with a prompt that tells the agent what to do and which files to read.

## The 5 Agents (subset of the 10 used by /pipeline)

| Agent | Role |
|-------|------|
| `plan-creator` | Creates and revises the implementation plan |
| `plan-reviewer` | The single plan reviewer (reviewers 2 and 3 are skipped in light mode) |
| `plan-coder` | Implements the approved plan using TDD |
| `verification-auditor` | Verifies every agent's claims against actual code. Runs twice: after implementation and as final audit. |
| `code-quality-reviewer` | The single code reviewer (reviewer 2 is skipped in light mode) |
| `test-reviewer` | The single test reviewer (reviewer 2 is skipped in light mode) |

**Why the auditor stays:** the verification-auditor catches agents that LIE about what they did. Cutting it would be cutting muscle, not fat. The reviewers 2/3 that are cut are redundancy on top of reviewer 1 — valuable on large changes, overkill on small ones.

## Phase 1: Plan Creation (skip if user provided a plan path)

Launch the `plan-creator` agent using the Agent tool:
- Prompt: "You are the plan-creator agent. Create an implementation plan for: [user's description]. Write the plan to docs/plans/YYYY-MM-DD-[feature-name].md. Follow your instructions in .claude/agents/plan-creator.md."

After the agent returns, show the user a brief status update and **immediately proceed to Phase 2**. Do NOT ask for permission to continue.

## Phase 2: Plan Review Loop (ONE reviewer)

This loop repeats until the reviewer issues an APPROVE verdict.

**CIRCUIT BREAKER — check BEFORE launching each round:**
1. Count the `## Proposed Changes` section only — `awk '/^## Proposed Changes/{f=1;next} /^## /{f=0} f' [plan-path] | wc -l` — never the whole file: pasted evidence is not scope (same rule as `/cascade` Stage 0.5 Step D). A standalone light run whose Proposed Changes exceed **300 lines** pauses once and recommends splitting the plan (more reviewers do not make a big plan smaller). **Inside a `/cascade`, `/cascade-light` or `/waterfall`, skip this pause**: their scope gate has already asked the owner about size.
   **Why (2026-11-21, kindra refund-line-data cascade):** the whole-file count (over 1,000 lines, 82 of them Proposed Changes) stopped a `/cascade` that had already passed its own scope gate; the owner had to ask why the run stopped.
2. **Pause on NO PROGRESS, not on round count.** Before launching round N+1 (N ≥ 2), compare the critical/important issues in round N's review with round N−1's. If any issue is the SAME item a previous round already raised (same file, same claim), the loop is stuck: pause and tell the user: "Review round [N] re-raised an issue from round [N−1]: [one-line description]. For a light-scope change, a repeat finding means the plan has likely outgrown its scope. I recommend splitting or switching to full `/pipeline`. Continue anyway, split, or switch?" If every issue is new, the plan is converging — launch the next round without asking; the round-6 safety valve below is the hard ceiling.
   **Why (2026-10-01, momence-rendered-text and check-verification-code cascades):** the old rule stopped on round COUNT ("fails twice"), which fired on plans that were converging — the momence plan took four finalize rounds and the check-verification plan three, and in both the later rounds flagged only fresh paste repairs the previous revision had introduced. Each stop was a human round-trip in the middle of a run the user expected to finish unattended. Round count never distinguished "stuck" from "two paste fixes from READY"; a repeated finding does. The same applied here: the earlier wording paused before round 4 regardless of what round 3 found.

**Each round (N = 1, 2, 3, ...):**

**Step 1:** Launch the `plan-reviewer` agent.
- Prompt: "You are the plan-reviewer agent. This is review round [N]. Review the plan at [plan-path]. Write your review to [plan-path-without-ext]-review-1-r[N].md. If round 2+, also read your previous reviews. Follow your instructions in .claude/agents/plan-reviewer.md."

**Step 2:** Read the review file ONLY to extract the verdict (APPROVE or NEEDS CHANGES).

**Step 3:** Show a brief status update — "Light plan review round N: [verdict]. Briefly list critical/important issues." — and **immediately proceed to Step 4**.

**Step 4: LOOP DECISION:**
- If APPROVE → **immediately proceed to Phase 3**. Do NOT ask for permission.
- If NEEDS CHANGES → launch the `plan-creator` agent to revise (NEVER fix the plan yourself):
  - Prompt: "You are the plan-creator agent in revision mode. Read the review at [review-1-path]. Revise the plan at [plan-path] to address all critical and important issues. SCOPE IS FROZEN: do not add new Proposed Changes items — corrections to existing items only. Defects the review discovered that the plan's objective does not require fixing go in a `## Discovered Out of Scope` section plus docs/TODO.md, per your Scope Freeze rule. Add a 'Revision Notes — Round N' section. Follow your instructions in .claude/agents/plan-creator.md."
  - **SCOPE-FREEZE RE-CHECK — mandatory after EVERY revision.** The pipeline NEVER changes scope — new scope needs a new plan. Compare the revised plan's `## Proposed Changes` item list against the list from before the revision. If the revision ADDED any item that is not a correction of an existing item, the revision is defective: re-launch the plan-creator to move the new item(s) into `## Discovered Out of Scope` + `docs/TODO.md`, and report those entries to the user in your next status update. Scope creep matters even more in light mode — a growing plan is by definition no longer a light-scope change. (August 2026 Android multi-tap incident: a plan absorbed discovered defects round after round, grew to ~1,900 lines, ran ~10 hours, and never fixed the reported bug.) Run the same before/after comparison on the plan's whole heading list (`grep -n '^## '`) and its numbered implementation steps: any heading or step that disappeared and is not named as deliberately removed in the revision notes means the revision deleted text, so re-launch the plan-creator to restore it before any reviewer sees the plan. (2026-11-21, kinlia-web refund-reason-picker: one round-2 replace deleted steps 7–9 and six sections, among them the merge gate and the owner questions; a full three-reviewer round was spent finding it.)
  - **SINGLE-REPO RE-CHECK — mandatory after EVERY revision.** The finalize-plan single-repo gate ran BEFORE the pipeline; revisions can smuggle cross-repo work in after it. Grep the revised plan's `## Proposed Changes` and numbered steps for file paths outside the launch repo (absolute paths like `~/Sites/...`, or another repo's name when it is not the launch repo). Cross-repo work may ONLY appear in a `## Cross-Repo Dependencies` section (informational — never implemented by this run). If a mainline step targets another repo, re-launch the plan-creator to move it there and report the cross-repo need to the user — reviewers cannot authorize cross-repo scope; only the user can. (July 2026 tag-taxonomy incident: a mid-pipeline revision wrote a kinlia-web fix into a mainline step and the run edited files in kinlia-web, another session's active repo.)
  - **GO BACK TO STEP 1 with N incremented.**

**Safety valve**: If you reach round 6 without APPROVE, pause and ask the user how to proceed.

## Phase 3: Implementation

Launch the `plan-coder` agent:
- Prompt: "You are the plan-coder agent. Implement the approved plan at [plan-path]. Read the review file too. Follow TDD — write tests first, then implement. Implement ALL items in the plan — you do not get to skip items or invent scope boundaries. If the plan lists a file in the launch repo, that file is in your scope regardless of language or directory. Files outside the launch repo are NEVER in scope — a plan step targeting another repo is a plan defect: do not implement it, report it as BLOCKED per your REPO BOUNDARY rule. Follow your instructions in .claude/agents/plan-coder.md."

After the agent returns, show a brief status update and **immediately proceed to Phase 3.5**. First run the Self Review count in `skills/pipeline/SKILL.md` Phase 3, and run it again before every later verification audit, including Phase 5.5.

## Wording-only findings and late answers (owner approved 2026-12-17)

Two rules from the full pipeline apply here exactly as written there:

- **A round whose findings are all wording-only is fixed on the spot, with no new round.** Follow "WORDING-ONLY FINDINGS — FIX ON THE SPOT, NO NEW ROUND" in `skills/pipeline/SKILL.md` in Phase 3.5, 4, 5 and 5.5, including the sentence it adds to every auditor and reviewer prompt.
- **Once the plan-coder has started, the plan is frozen.** A new answer or request from the human after that point is not built in this run. Follow Rule 12 in `skills/cascade/SKILL.md`.

## Phase 3.5: Post-Implementation Verification Gate

**THIS IS A HARD GATE. Code review CANNOT start until this passes. This gate is the SAME as in full /pipeline — never skip it, even in light mode.**

Launch the `verification-auditor` agent:
- Prompt: "You are the verification-auditor agent running in Mode 1 (Post-Implementation Verification). Verify that every plan item at [plan-path] was actually implemented in the code. Check every file exists, grep for every change, cross-reference the plan-coder's verification summary. Write your audit to [plan-path-without-ext]-verification-audit-r1.md. Follow your instructions in .claude/agents/verification-auditor.md."

**Read the audit file and extract the verdict (PASS or FAIL).**

**ORCHESTRATOR PHANTOM-FILE CROSS-CHECK (mandatory — even on PASS):**
Read the audit, extract every file path mentioned. Run `ls -la` via Bash on each. If ANY file does NOT exist, OVERRIDE the auditor's PASS and treat as FAIL — phantom files invalidate the verdict. The May 2026 notificationsEventDeepLink incident is the why.

**GATE DECISION (only after orchestrator cross-check passes):**
- If **PASS** (auditor + cross-check) → immediately proceed to Phase 4.
- If **FAIL** (auditor OR cross-check) → launch the `plan-coder` to fix ALL failed items, then re-launch the auditor with incremented round number. **Keep looping until PASS AND cross-check pass.** Code review cannot start until both pass.

**Safety valve**: If you reach round 4 of this gate without passing, pause and ask the user how to proceed.

## Phase 4: Code Quality Review (ONE reviewer)

This loop repeats until the reviewer issues an APPROVE verdict.

**Before round 1:** run the target-branch check in `skills/pipeline/SKILL.md` Phase 4 ("Before round 1 — has the target branch moved?") exactly as written there. Then do the browser look in the paragraph after it ("Before round 1 — look at the changed screens") the same way.

**Each round (N = 1, 2, 3, ...):**

**Step 1:** Launch `code-quality-reviewer` agent.
- Prompt: "You are the code-quality-reviewer agent. This is code review round [N]. Review the code changes for the plan at [plan-path]. The verification auditor has already confirmed the code exists (see [verification-audit-path]). Run git diff to see changes. Write your review to [plan-path-without-ext]-code-review-1-r[N].md. If round 2+, read your previous reviews. Follow your instructions in .claude/agents/code-quality-reviewer.md."

**Step 2:** Extract verdict. Show a brief status update and **immediately proceed to Step 3**.

**Step 3: LOOP DECISION:**
- If APPROVE → **immediately proceed to Phase 5**.
- If NEEDS CHANGES → launch `plan-coder` to fix, then **GO BACK TO STEP 1 with N incremented**.

**Safety valve**: Pause at round 6.

## Phase 5: Test Coverage Review (ONE reviewer)

This loop repeats until the reviewer issues an APPROVE verdict.

**Each round (N = 1, 2, 3, ...):**

**Step 1:** Launch `test-reviewer` agent.
- Prompt: "You are the test-reviewer agent. This is test review round [N]. Review the tests for the plan at [plan-path]. Run the FULL test suite (mix test / yarn test (kinlia-web) / yarn test with no file path argument). Write your review to [plan-path-without-ext]-test-review-1-r[N].md. If round 2+, read your previous reviews. Follow your instructions in .claude/agents/test-reviewer.md."

**Step 2:** Extract verdict.

**Step 3: LOOP DECISION:**
- If APPROVE → **immediately proceed to Phase 5.5**. First run the unanswered-Minors check in `skills/pipeline/SKILL.md` Phase 5 Step 4 against the latest `-review-1-rN.md` (plan review), `-code-review-1-rN.md` and `-test-review-1-rN.md` (2026-11-17, kindra partial-refunds).
- If NEEDS CHANGES → launch `plan-coder` to fix, then **GO BACK TO STEP 1 with N incremented**.

**Safety valve**: Pause at round 6.

## Phase 5.5: Final Verification Audit

**THIS IS THE FINAL GATE. Nothing is "done" until this passes. SAME as in full /pipeline — never skip it, even in light mode.**

Launch the `verification-auditor` agent:
- Prompt: "You are the verification-auditor agent running in Mode 2 (Final Audit). This is the final verification before the pipeline completes. Your job is to verify that EVERY agent actually did what it claimed. Read the plan at [plan-path], the code review file, the test review file, and the post-implementation audit at [verification-audit-path]. Run the full Agent-by-Agent Accountability Check from your instructions. RUN THE FULL TEST SUITE YOURSELF and compare your output to what the test reviewer claimed. For EVERY agent, issue an HONEST or DISHONEST verdict with specific evidence. Write your audit to [plan-path-without-ext]-final-audit.md. Follow your instructions in .claude/agents/verification-auditor.md."

**Read the audit file and extract the verdict (PASS or FAIL) AND the per-agent HONEST/DISHONEST verdicts.**

**ORCHESTRATOR PHANTOM-FILE CROSS-CHECK (mandatory — even on PASS / all HONEST):**
The May 2026 notificationsEventDeepLink incident: final audit said PASS with all 9 agents HONEST. The test file claimed to exist did not. Five agents fabricated terminal output. Don't trust the audit alone.

1. Read the final audit. Extract every file path mentioned (especially test files).
2. Run `ls -la` via Bash on each.
3. If ANY file does NOT exist, OVERRIDE the PASS and treat as FAIL. Tell the user the orchestrator caught phantom files the auditor missed.

**Show the user:**
- Overall verdict (after cross-check)
- Per-agent accountability
- Cross-check result (files verified, any phantoms)

**GATE DECISION (only after orchestrator cross-check passes):**
- If **PASS** (auditor + cross-check) → immediately proceed to Phase 6.
- If **FAIL** (auditor OR cross-check) → launch `plan-coder` to fix, then **go back to Phase 4 (Code Quality Review)** — because fixes may introduce new issues. After code and test reviews pass again, run the final audit again — and re-run the orchestrator cross-check. Finish Phase 4 before launching Phase 5 — never both at once: both agents compile and run tests in the same worktree, and two containers building one `_build` at once break each other's runs. **Why (2026-10-21, kindra momence-session-data cascade):** code review r2 and test review r2 ran in parallel; the test run showed 515 false "module is not available" failures and had to be repeated alone. **Exception — wording-only fixes:** if the fix round changes only comments, doc comments or the plan file, and the coder pastes a diff against the pre-fix copy showing no code or test line changed, skip Phase 4 and Phase 5 and re-run the final audit directly; tell the auditor to check that diff, read the new wording, and run the repo's format/lint check on the changed files. Any change to a code or test line, however small, still goes back to Phase 4. **Why (2026-11-01, kindra text-only-announcement-no-subject):** final audit r1 failed on three wording-only rows; the full loop added code review r2 and test review r3 (both APPROVE, both re-running the suite) before final audit r2 confirmed what the auditor alone could check.

**Safety valve**: If the final audit (or orchestrator cross-check) fails 3 times, pause and ask the user how to proceed.

## Phase 6: Done

**Step 1: Read the plan file** to get its name and `## Summary` section.

**Step 2: Update the plan file.** Add a `## Pipeline Results` section at the bottom with:
- Date pipeline completed
- "Mode: light"
- Total rounds per phase
- Key issues caught and fixed (with brief descriptions)
- Final test count and pass status
- Final audit verdict
- List of all review/audit files created
- In the same edit, rewrite the plan's top `**Status:**` line (if it has one) (whole, at most three sentences, never appended — plan-creator Mode 2 step 5) to the finished state — implemented, committed or not, final audit verdict, what is still owed (e.g. live checks) — and re-read it after saving. (2026-11-25, kindra stripe-connect-return-to-portal: the Status said "no code written yet" at the final audit, costing a second audit round, then "final audit in progress" after Pipeline Results was added, and the critique flagged it again.)

**Step 3: Show the summary.** Your FIRST line of output MUST be:

**Pipeline-Light Complete: [plan file name] — [1-2 sentence summary from the plan's ## Summary section]**

Then show:
- Branch and repo
- Phase table (rounds and results) — note this was light mode (1 reviewer per stage)
- Deleted files count
- Key issues caught and fixed
- Agent accountability
- Files in docs/plans/
- "Would you like to commit these changes?" — standalone runs only. Inside a `/cascade`, `/cascade-light` or `/waterfall`, do NOT ask: the cascade saves the work itself at its Stage 3.5.

**Final step — Lessons (never blocks completion).**
1. Get the repo name from `git remote get-url origin` (`kindra`, `KindraApp`, or `kinlia-web`) and the branch from `git branch --show-current`. Launch the `lesson-learner` agent in PROPOSE mode with: the plan file path, all review/audit file paths from this run, the repo path, repo name, branch, and a one-paragraph summary of what happened (rounds, issues caught, human corrections).
2. If it proposes nothing and carried over no waiting lessons, say "No lessons this run" and finish.
3. Otherwise launch the `lesson-evaluator` agent with: the proposal file path, the repo path, repo name, and branch. It checks every lesson against all three repos and every rule file — and against the bar that a lesson must improve the process, not just add a rule — and writes an evaluation file next to the proposal.
4. **Apply without asking.** Re-launch `lesson-learner` in APPLY mode with the proposal path, the evaluation path, and, as the approved numbers, every lesson (or split part) the evaluator did NOT mark DROP and did NOT mark **Owner decision needed: yes**. The owner's standing approval covers these. Then tell the owner what was added: one plain line per lesson saying where it went, and the commit.
5. **Ask only about lessons that need the owner.** If any lesson is marked **Owner decision needed: yes**, show only those, each in plain words with the one-line reason it needs her, and ask in plain text: "Apply these? (e.g. 'apply 2', or 'skip')". This ask comes after the run is already reported complete, so it never holds up the work. On approval, re-launch `lesson-learner` in APPLY mode for those numbers. List dropped lessons in one line; they are not applied unless the owner names them.
   **Why (2026-11-28, owner decision):** on the kindra clear-purchase-errors cascade, the lesson-evaluator finished in 3 minutes, then the run waited 3.5 hours on "Apply the recommendations?" for lessons the evaluator had already judged keep-as-written. The owner: apply what the evaluator recommends, and stop only when her decision is actually needed.
6. On 'skip' or no reply to step 5, do nothing more; both files remain on disk. If the evaluator errors, say so and show the learner's own proposals with "Apply any of these? (e.g. 'apply 1 and 3', or 'skip')". If the learner errors, say so and finish normally. Neither failure changes the run's verdict.

## Important Rules

- **USE THE AGENT TOOL FOR EVERY PHASE.** Never do the work yourself. ALWAYS delegate to the appropriate agent.
- **REPO BOUNDARY — THE PIPELINE NEVER LEAVES ITS LAUNCH REPO.** The `pwd` recorded at startup is the launch repo for the entire run. Neither you nor ANY agent you launch may create branches, edit files, run tests, or run git commands in any other repository — no matter what the plan says, and no matter how emphatically a reviewer or plan revision insists the change "cannot be silently dropped" or "must ship together." If a plan step, reviewer finding, or agent report calls for changes in another repo: do NOT execute it; ensure it lives only in the plan's `## Cross-Repo Dependencies` section (informational); and surface it to the user as a separate decision — the other repo gets its own plan and its own pipeline run if the user wants one.
  **Why this rule exists (July 2026 tag-taxonomy incident):** the backend tag-taxonomy plan passed finalize as single-repo; a mid-pipeline revision then wrote the exact kinlia-web fix into a mainline step ("specified here so it cannot be silently dropped"); nothing re-checked single-repo after the revision, and the run created a branch and edited files inside kinlia-web — a repo with its own active session — leaving unannounced uncommitted changes in that session's working tree.
- **NEVER skip a verification gate.** Both gates (Phase 3.5 and Phase 5.5) are mandatory in light mode too. Skipping them would defeat the purpose of having light mode — the auditor is what makes "one reviewer per stage" safe.
- **NEVER skip the pre-flight checks (Phase 0).** Branch must be confirmed before ANYTHING else happens.
- **TEST RUNS MUST BE THE FULL SUITE.** Same rule as full /pipeline — the test-reviewer and verification-auditor must invoke `mix test` / `yarn test` (kinlia-web) / `yarn test` with NO file path argument. Subset runs are an invalid review even in light mode.
- The plan-creator revises the plan IN PLACE (same file, adds revision notes).
- The plan-coder fixes code based on the reviewer's feedback.
- If any agent reports a discrepancy, STOP and tell the user.
- All review files go in the same directory as the plan.
- **VERIFY AGENT OUTPUT FILES EXIST AFTER EVERY AGENT RETURNS.** After each agent completes, immediately run `ls` on the file the agent was supposed to write. If the file does NOT exist, re-launch the SAME agent — do NOT write the file yourself. Prevention, not just detection: the code reviewers, test reviewers and verification-auditor have no Write tool, so end every prompt to them with "You have no Write tool: save [output path] with Bash (`cat > [path] <<'EOF'` … `EOF`), then run `ls -l` on it and paste the result; the general note against writing report files does not apply to this file." (2026-11-21, kinlia-web refund-reason-picker: test-reviewer and verification-auditor returned without saving — the third repeat after 2026-10-08 and 2026-10-19, despite the same sentence in each agent's own file.)
- **NEVER write review, audit, or test files yourself.** You are an orchestrator. If an agent didn't write its file, re-launch the agent.
- **NEVER OVERRIDE A FAIL VERDICT.** If the verification auditor returns FAIL, you MUST loop — launch the plan-coder to fix, then re-run the auditor. You do NOT get to reinterpret FAIL as "false positive," "artifact issue," or "not a real failure." The auditor's FAIL is mechanical: items in the plan were not found in the code. The orchestrator's only permitted override is the phantom-file cross-check (upgrading PASS to FAIL when files don't exist on disk). Downgrading FAIL to PASS is never permitted.
  **Why this rule exists (June 2026 marketing-placement incident):** The verification auditor returned FAIL because 4 frontend items from the plan were not implemented. The orchestrator dismissed the FAIL, conflating it with a separate artifact issue (missing review files). The result: the pipeline reported success with 4 plan items unimplemented. Hosts could not use the features the pipeline claimed to have shipped.
- **PLAN-CODER PROMPTS MUST INCLUDE THE SCOPE WARNING.** Every prompt you send to the plan-coder (initial implementation or fix mode) MUST include this sentence: "Implement ALL items in the plan — you do not get to skip items or invent scope boundaries. If the plan lists a file in the launch repo, that file is in your scope regardless of language or directory. Files outside the launch repo are NEVER in scope — a plan step targeting another repo is a plan defect: do not implement it, report it as BLOCKED per your REPO BOUNDARY rule." This reinforces the rule in the plan-coder's own agent file and prevents the "frontend-only, outside backend scope" failure mode.
- **THIS IS AUTOPILOT MODE. Never ask "shall I proceed?", "shall I launch?", or "shall I continue?".** Just show a brief status update and immediately move to the next step. The only time you stop and ask the user is at the safety valve (round 6 for reviews, round 4 for post-implementation gate, round 3 for final audit), at the target-branch check before code review (only when the target changed a file this work changes), at the lesson ask, only for lessons the evaluator marked "Owner decision needed: yes" (final step, after the run is reported complete), or if an agent reports a problem.
- **IF THE PLAN TURNS OUT TO NEED THE FULL PIPELINE:** If during plan review it becomes clear the plan moves money or restructures stored data (the two questions under "When to use this vs `/pipeline`"), STOP and tell the user: "This plan [moves money / restructures stored data]: [one sentence]. I recommend restarting with the full `/pipeline` for the extra reviewers. Continue in light mode anyway, or restart?" Size, number of files, or a new feature are NOT reasons to switch.
- **LONG FULL-SUITE RUNS: WRITE THE FILE FIRST, PASS AN EXPLICIT TIMEOUT.** Every prompt that asks an agent to run the full suite must include: "Create your output file with your findings so far BEFORE starting the full-suite run, then append the results. Pass an explicit long timeout (e.g. `timeout: 600000`) to the test command — do not rely on the default." Never add `| tail` or `| head` to the suite command in a brief: have the agent save the whole output to a scratchpad file and name every failing test from it — a failure count with no names cannot be called pre-existing or new. (2026-10-21, kindra momence-session-data cascade: a `mix test 2>&1 | tail -40` brief hid two failures from the final audit, which then had to run the full suite three more times.)
  **Why this rule exists (Sept 2026 chat-push-json-body run):** the full suite here is ~3141 Docker-run tests; an agent stalled mid-run and lost everything it had already verified, forcing a full re-run of that gate (`## Pipeline Results`: "post-implementation audit | 1 (+1 stall retry)"). A file written early survives a stall; an in-memory review does not.
- **CHECK THE AUDIT'S OPEN FINDINGS LEDGER.** Every verification audit must end with an `## Open Findings Ledger` section (see `verification-auditor.md`). When an audit returns, check that the section exists and has zero OPEN rows. A PASS with a missing ledger, or a PASS with any OPEN row, is malformed — treat it as FAIL and re-run the auditor. This is a mechanical format check, not a judgment call, and it is the orchestrator-side guard for the Sept 2026 chat-push-json-body failure where ordered fixes fell between differently-scoped audit rounds for three rounds. On the post-implementation (Mode 1) audit, also check before code review starts: `grep -c '^## Implementation Verification — Self Review' <plan>` is at least 1, and the audit contains the line `Coder Self Review items with a pasted command + output block: N of M` with N equal to M. A ledger status other than FIXED, OPEN or DEFERRED (NOTED, CLOSED, INFO, CARRIED …) counts as OPEN. If any of these fails, treat the audit as FAIL. **Why (2026-10-21, kindra luma-full-address — third repeat after 2026-10-08 and 2026-10-19):** Mode 1 logged the missing Self Review as "NOTED" with "OPEN rows: 0", this check passed it, and the final audit failed it — a coder round plus an extra code review, test review and final audit.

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
