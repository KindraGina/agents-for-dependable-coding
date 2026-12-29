---
description: Run the full plan → review → code → verify → review → verify pipeline with iterative loops. Agents review each other's work in rounds until all approve. Includes verification auditor gates to catch phantom implementations.
---

# Agent Pipeline

Run the full iterative agent pipeline for a feature, bug fix, or refactor.

## CHECK THE REAL THING — READ FIRST (owner rule, 2026-12-24)

Gina, 2026-12-24: "Every skill the agents need to check the actual site and check the actual code. None of this laziness of working from memory."

1. **Read the real code, in the version that matters.** What staging or production does comes from a freshly fetched `origin/<staging or production branch>`, not from whatever is checked out on this Mac. A search that errors or finds nothing is not an answer: find out why (wrong folder, wrong branch, wrong name) before going on.
2. **Open the real page and use it.** For anything a person sees or presses, open it in Chrome, follow every new or changed button and link to where it ends, and write down what appeared. "200", "it answered" or "it loaded" is never proof: the website answers 200 for addresses that do not exist, so read what the page shows and compare it with a made-up address. Work not on staging yet: open a local copy, then follow its links to the real sites. Mobile app: look in the simulator.
3. **Staging and production are separate checks.** If the change points at, or depends on, something on both, check both. On production only look: never sign in, submit, buy, send or change anything there.
4. **Report exactly what was checked:** which page or file, on which site or branch, and what it showed. Everything else is written as "I did not check this: [what, and why]". Never word a check as stronger than it was.
5. **Check it yourself.** Another agent's or terminal's word, a plan's claim or an earlier report is a hint about where to look. If you review work, a claim about a page or button that nobody opened is a must-fix, not a note.

No Chrome tools, a sign-in is needed, or Chrome is already signed in and skips the page (a login page, for example)? Never sign out or in as someone else; to see what a signed-out person sees, open the page in a separate throwaway headless Chrome profile and take a screenshot. Otherwise do the checks you can (code, and the page's own content), and report the rest under rule 4. Never pass it silently. Chrome is shared by every agent and terminal: open your own tab, close it when done, never use someone else's. A skill that only coordinates agents has an agent do the looking, then reads that agent's list of what it opened; no list means it was not checked. Work with no page or product code in it (a build log, a board card) still follows rules 1, 4 and 5. The rule covers the claims you make; it does not add a site visit to a run that makes none. Full rule and the incident: "Check the real thing" in `~/CLAUDE.md`.

## YOUR ABSOLUTE FIRST ACTION — DO THIS BEFORE EVERYTHING ELSE

Before running ANY command, check the user's most recent message for explicit pipeline invocation.

Explicit invocation means ONE of:
- The user typed `/pipeline` or `/pipeline-light` in their CURRENT message
- The user typed "run the pipeline" / "kick off the pipeline" / "start the pipeline" in their CURRENT message
- The user explicitly approved a previous proposal that named the pipeline by saying "yes run the pipeline" or "yes /pipeline" — naming the action
- You were invoked by an in-progress `/cascade` run that the user started by explicitly typing `/cascade` — the cascade's description states it runs the pipeline as Stage 2, so naming `/cascade` IS naming the pipeline. This exception applies ONLY to `/cascade` and to an in-progress `/waterfall` (one the user typed, or one the user accepted by replying "waterfall" at a cascade's scope gate); any other skill or session calling you programmatically still requires fresh confirmation.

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

**Why this rule exists (April 2026 donation-upsell incident):** A pipeline ran on `staging` directly with no feature branch. 11 files were modified on the protected branch with no PR boundary, no clean rollback path, and contaminated the staging deploy line. The pipeline confirmed the branch at startup but didn't refuse to run on it.

**Then read the plan file** (if a path was provided). Look at the `## Target` section.
- If the branch matches → say "Branch confirmed: [branch]" and proceed.
- If they DON'T match → ask the user which branch to use. **STOP until they answer.**
- If the plan has a `## Prerequisites` or `## Dependencies` section, verify each one is done (grep/ls). If any are NOT DONE, tell the user and ask how to proceed.

**WORKING-TREE ENTANGLEMENT CHECK — run `git status --short` and compare against the plan:**
- If the working tree has uncommitted modifications to ANY file the plan's `## Proposed Changes` will touch, STOP and tell the user: "The working tree already has uncommitted changes to `[files]`, which this plan also edits. Running the pipeline here would entangle the plan's commit with that in-flight work (and break any cherry-pick step the plan depends on). How do you want the existing changes handled?" Do NOT stash, commit, or discard anything yourself — the user decides.
- Uncommitted changes to files the plan does NOT touch: report them briefly ("N unrelated modified files present — leaving them alone") and proceed.
- **NO IN-PLACE GIT REVERTS OR BRANCH MOVES — the branch guard hook will stop the run.** Every checkout in this setup is shared with other live sessions, and a PreToolUse hook asks Gina before any `git checkout`, `git switch`, `git restore`, `git stash`, `git clean`, `git rebase`, or `git reset --hard`, even in bypass-permissions mode. Each ask stalls the run until she answers. Revert a file from a scratchpad backup (`cp <backup> <file>`) or from HEAD without touching the index (`git show HEAD:<path> > <path>`); never `git checkout -- <file>` or `git restore <file>`. Move to another branch only via a worktree (`git worktree add ...`), never in place. Merge or fast-forward a deploy branch with `git push origin <feature>:<deploy-branch>` (add `git fetch origin <deploy-branch>` and `git merge-base --is-ancestor` first for a fast-forward check), never by `git checkout <deploy-branch>` in the shared tree. **Why (Sept 23, 2026, kindra stale-Jest-suites cascade):** the run stalled twice on hook prompts — once on `git checkout -- $H` used to revert negative controls, once on `git checkout -q develop ... git checkout -q fix/...` in a deploy step. The hook was right both times; the commands were wrong for a shared checkout. Pass this rule verbatim to plan-coder, test-reviewer, and verification-auditor in their prompts.

**TARGET-CODE EXISTENCE CHECK — before any agent launches:**
- Grep the current branch's checkout for the main function(s)/file(s) the plan edits (take them from the plan's `## Verified References`). If the code the plan modifies does not exist on THIS branch, the plan was verified against a DIFFERENT branch — STOP and tell the user which branch actually contains it. Line numbers and references do not cross branches.
- **Why these checks exist (July 2026 recent-event-names near-miss):** a datetime fix was nearly run on a branch carrying a large pile of unrelated uncommitted edits to the exact file the plan targeted — which would have destroyed the clean cherry-pickable commit the plan's rollout step required — and was then nearly branched off `master`, where the buggy function didn't exist at all (the plan's references had been verified against `develop`).

**Only after branch is confirmed and both checks pass may you proceed to the finalize-audit gate below.**

## FINALIZE-PLAN AUDIT GATE — MANDATORY, NO EXCEPTIONS

The pipeline ONLY runs on plans that have passed `/finalize-plan`. This is a structural firewall against memory-written plans reaching the pipeline.

**Step A — A plan FILE PATH is required.** If the user invoked `/pipeline` with only a description and no `docs/plans/...md` path, REFUSE verbatim:

> "The pipeline requires a plan file PATH, not a description. Draft your plan first (e.g. with a separate planning agent or `/plan`), run `/finalize-plan [plan-path]` until it passes, then re-run `/pipeline [plan-path]`. STOPPING."

**Step B — Look for the finalize-plan audit.** Compute the expected audit path: take the plan path, strip `.md`, append `-finalize-audit.md`. Run `ls` on it.

**STALE-VERDICT CHECK — run this every time, before reading the verdict.** Also `ls` for round-numbered siblings: `[plan-path-without-ext]-finalize-audit-r*.md`. If any exist, read the `## Verdict:` line of the HIGHEST-numbered one and compare it to the canonical file's verdict.
- If they agree → proceed normally.
- If they DISAGREE, compare the two files' modification times (`ls -la` on both — mtime is a mechanical fact, not a judgment call):
  - **Canonical NEWER than the highest `-rN`** → the round file is a leftover from an earlier draft's finalize run that the current run superseded. Do NOT stop: record one line in your status report — "Ignoring stale leftover `[rN-path]` ([mtime]); canonical `[canonical-path]` ([mtime]) is newer and governs." — and proceed on the canonical verdict.
  - **Canonical OLDER than the highest `-rN`** → the canonical is stale — the dangerous case. **Do not resolve this yourself and do not proceed on your own judgment.** Tell the user verbatim: "The audit at `[canonical-path]` says `[verdict]`, but the latest round (`[rN-path]`) says `[verdict]`. The canonical file is out of date, so the gate is pointing at the wrong answer. I can copy round N's report over the canonical filename so the gate reads the current verdict — say `fix the audit file` and I'll do that. STOPPING."

  **Why the mtime branch exists (Sept 18, 2026, jest-sentry cascade):** a leftover `-r1` NEEDS WORK from a superseded draft stopped a run whose canonical was current and READY — a false positive that cost a human round-trip. Newer-canonical means the leftover lost and the run proceeds; older-canonical means the gate caught the real ESLint-incident case and stops.

**Why (Sept 14, 2026 — ESLint flat-config cascade):** rounds 2 and 3 of `/finalize-plan` were written to `-r2`/`-r3` filenames instead of overwriting the canonical one, so the canonical path held round 1's NEEDS WORK while the plan had actually passed on round 3. The orchestrator noticed, called it a tooling quirk, and continued past the gate on its own judgment. A gate that can be reasoned past is not a gate. `finalize-plan/SKILL.md` Step 3 now requires writing both files; this check exists because plans audited before that fix still have the broken layout on disk.

**Step C — If the audit file does NOT exist, REFUSE verbatim:**

> "No `/finalize-plan` audit found for `[plan-path]`. Expected file: `[expected-audit-path]`. Please run `/finalize-plan [plan-path]` first and ensure the verdict is READY before invoking `/pipeline`. STOPPING."

**Step D — If the audit file exists, read it.** Extract the `## Verdict:` line.
- If verdict is **READY** → proceed to Phase 2 (Plan Review Loop).
- If verdict is **NEEDS WORK** and this run was started by `/cascade` or `/cascade-light` under their Stage 1 step 6 round-5 rule (the last finalize round's findings, round 5 or a later round after an owner resume, all NEW wording/paste/test-description fixes, applied by the Plan Creator, recorded in the plan as `## Revision Notes — Finalize Round N` for that round; also run by `/waterfall`; keep in step with `skills/pipeline-light/SKILL.md`'s gate): check that heading exists (`grep -c`), say so in one status line, and proceed to Phase 2. The plan reviewers re-check that text. (Added 2026-11-28 with the cascade rule, kindra clear-purchase-errors.)
- Otherwise, if verdict is **NEEDS WORK** → REFUSE verbatim:

> "The `/finalize-plan` audit at `[audit-path]` has verdict NEEDS WORK. Fix the failed checks listed in that file, re-run `/finalize-plan` until the verdict is READY, then re-invoke `/pipeline`. STOPPING."

**Step E — Retroactive plans get the FULL path.** If the plan contains a `## Retroactive Plan` marker (it documents code that already exists), do NOT compress or skip any phase. Phase 3 becomes "plan-coder verifies the existing diff implements the plan and fixes gaps," and Phases 3.5–5.5 run in full against the actual diff. Documentation of existing work is never pre-approved work.

**Phase 1 (Plan Creation) is no longer reachable from `/pipeline`.** Plans must be drafted outside the pipeline and finalized before invocation. The plan-creator agent is still used in Phase 2 for REVISIONS during the review loop — that's its only remaining role.

**Why this gate exists:** Plans written from memory contain wrong function names, wrong return types, wrong schema fields, wrong table names — bugs that the pipeline reviewers were never designed to catch (they assume the plan is grounded). The `/finalize-plan` audit catches memory-writing by verifying every code reference has pasted source. Without this gate, memory-written plans burn pipeline cycles and ship bugs.

## REAL-USER GATE (was "Observation Gate") — MANDATORY, AND IT RUNS FIRST

The finalize gate proves the plan is *accurate*. This gate asks whether the work is *worth doing*. Ask it **before any agent is spawned and before any plan-checking round**. Under `/cascade` and `/cascade-light` it runs at their Stage 0.4, before finalize. If the plan already has a `## Provenance` section written by that stage in this run, do not ask again; go straight to Phase 2. A standalone `/pipeline` run asks it here.

**Step A — Write these two lines, out loud, in everyday words:**

> **1. What did a person actually see, and when?** Cite a user report, a bug the owner hit, a screenshot, a Sentry entry, a failing production request, or a support ticket. Otherwise write "Nobody. Found by reading code."
>
> **2. How does a real person hit this today?** One sentence: "A [buyer / host / member] hits this when they [ordinary action] on the [website / app] as it ships today." The action must be something the shipping product lets people do. It must not need a request the website or app never sends, a feature that isn't built yet, or two people acting in the same moment.

If the defect leaves records behind (stuck rows, unpaid tickets, error logs), add a production count. Show the owner the exact read-only command and ask her to approve it first. A count near zero answers line 2.

**Step B — Decide from those two lines. The default is NOT to build.**

- **Line 1 names a real report:** pass. Record it in Provenance and continue.
- **Line 1 is "Nobody," but line 2 is an ordinary everyday action:** STOP and ask (script below). Recommend building it, and give the line-2 sentence as the reason.
- **Line 1 is "Nobody," and line 2 needs a coincidence, a timing race, a hand-made request, a feature not yet built, or you can't write it at all, OR the production count is near zero:** STOP and ask. Recommend **not building it**: drop it, or a one-line `docs/TODO.md` note if the owner wants a record.

**Reasons that NEVER justify building unobserved work.** Do not use these in the recommendation:
- "The defect is confirmed in the code" or "a test reproduces it." That proves the mechanism exists, not that anyone reaches it.
- "Another plan (sibling, upcoming, future) will need this." If that other plan makes the problem common, the fix belongs in that plan when it is built. A plan that is drafted but not being built today is a future, not a reason.
- "It's cheap now that the plan is written." Hours already spent are not a reason to spend more.

**The ask (verbatim shape, plain language):**

> "[Everyday sentence: what goes wrong, for whom, and what the fix changes.] Nobody has seen this happen. It was found by reading code. A real person would hit it only when [line 2, or 'I can't name a realistic way']. [Production count, if run.] I recommend [not building it / building it], because [one sentence]. Reply 'build it' or 'drop it'. STOPPING."

Wait for the answer. Do NOT proceed on "yes" / "go ahead" / "ok" alone; the owner must say build or drop. On "drop it," write nothing unless she asks for a TODO note, and launch no agent.

**Why it runs first and asks "how" (2026-11-27, kindra `2026-11-27-unavailable-addon-keeps-ticket.md`):** the old gate ran after `/cascade` had already spent five finalize rounds and about an hour of agent time on the plan. When it ran, it asked only "did anyone observe this?" The answer was "no," and the session still recommended running the pipeline, because "the defect is confirmed in the code" and two sibling plans not yet being built "would need it." Only after the owner asked "how could an add-on for sale be refused?" did the session name the real path: a host edits the add-on while a buyer has the page open. The production count was at most 5 cases ever, none since May 16. Owner: "that is never going to happen… we are not building for the thing that happens once in a million." Line 2 would have ended the run before any agent started.

**Step C — Record the answer verbatim in a `## Provenance` section at the top of the plan** before Phase 2 launches, so every downstream agent sees the evidentiary status of the thing it is reviewing. Paste both Step A lines into it. If the owner said "build it" on an unobserved finding, the Provenance section MUST also say, in these words: "Unobserved — found by code reading. Owner elected to proceed. Severity is UNKNOWN and no agent may assert otherwise."

**Step D — A real-world test that contradicts the code analysis outranks the code analysis.** If at any point during the run a device repro, staging test, or manual check fails to reproduce the described failure, that is evidence AGAINST the finding — not an obstacle to reason around. STOP and surface it to the user immediately, with the contradiction stated plainly. Do not let the pipeline substitute its own unit tests as proof of real-world impact; a test that hand-drives the failure condition proves the mechanism exists, never that any user reaches it.

**Why this gate exists (August 2026 Discover-race incident):** A `/cascade` ran ~10 hours and produced 16 documents for `2026-08-06-fix-empty-discover-race.md`. The code defect was real — a screen read a shared `loading` flag flipped by 8 unrelated operations and could never re-check. But no user, log, or report ever showed the symptom; an earlier session found it while tracing an unrelated question, and the plan's own `## Why it is not seen in production` section said so. The owner's staging test then failed to reproduce it, and that was treated as a puzzle to work around rather than as the strongest evidence in the room. Every one of the nine agents asked "is this fix correct?"; not one asked "should this work exist?". The owner's verdict: "you wasted my day with your made up bug." Nothing was ever committed.

## BUILD FOR THE BASIC USE CASE — RARE FAILURES GO TO docs/TODO.md, NOT INTO THE PLAN

The Real-User Gate decides whether the work starts. This rule runs on **every finding from every reviewer, auditor and critique round** until the run ends. We build the ordinary path a real person takes today, ship it, and record rare failures for later.

**A finding is RARE when it happens only if something fails or collides at a specific moment.** For example:
- a crash, timeout, deploy or restart partway through a step ("the refund went through at Stripe but Kinlia never recorded it")
- two people, or two tabs, acting in the same moment
- an outside service (Stripe, Twilio, the database, the network) dying mid-request
- data that exists only because one of the failures above already happened
- retries or duplicates that need one of the failures above first

**Never treat a RARE finding as a plan gap:**
1. Do not send it to plan-creator to fix. Do not add code, tests, plan text, preview wording or "decisions" for it.
2. Do not ask the owner about it. Never write "two decisions I made for you" about a rare case.
3. **Add one entry for it to the target repo's `docs/TODO.md`, in the Security section:** `## Security` in kindra, `## Security / Ops follow-ups` in KindraApp. If the repo has no such section (kinlia-web today), add `## Security` and put it there. Each entry is 2–3 lines: what fails, the moment it has to fail at, and the file or function involved. Grep the section first, and do not add an entry that is already there.
4. A reviewer's NEEDS CHANGES that rests only on RARE findings counts as APPROVED. Record that, with the TODO line it went to, in the plan's revision notes and continue.
5. Tell the owner in one plain line in the next status update: "N rare crash-timing cases went to docs/TODO.md (Security). Nothing was built for them."

**What is NOT rare (keep fixing these):** things a person hits by doing something normal. Bad or empty input, a null field that real records have, a page refresh, a double tap, the back button, a 404 or error from an API in ordinary use, records that already exist in production (check with a count; see "Does it exist?" in CLAUDE.md). If you can't tell, write the one-line "A [buyer/host/member] hits this when they [ordinary action]" sentence from the Real-User Gate. If that sentence needs a crash or a coincidence, it is RARE.

**Pass this rule on:** every reviewer, auditor and plan-creator prompt in this run gets the line "RARE-FAILURE RULE: crash-partway, timing-race, simultaneous-action and outside-service-dies-mid-step cases are not gaps. List them under a `Rare (for docs/TODO.md Security)` heading, and never mark NEEDS CHANGES for them."

**Ordinary things a person may do are never RARE, and RARE is never a reason to refuse them.** Buying two of something, a free one, a lifetime one, or buying it on a different page is an ordinary action. If it is not built, it is unfinished work under "What the human says is how it works" in `~/CLAUDE.md`, not a rare case to refuse. Every reviewer, auditor, coder and plan-creator prompt in this run also gets the line: "HUMAN'S WORD RULE: the human's quoted words outrank the code and the plan. Never add or keep a refusal or limit they did not ask for; return HUMAN QUESTION instead. Never credit your own wording to them." An `HUMAN QUESTION` from any agent stops the run: ask them that one question in plain words and wait. (2026-12-17, kindra PR #2168: a second membership on a free ticket was refused "as rare".)

**Why (2026-11-28, kindra partial-refund preview):** a review round sent 23 "gaps" back to plan-creator. Among them was a refund Stripe made but Kinlia never recorded, which happens only if a refund crashes partway through. The session designed preview behavior for it and asked the owner to approve. Owner: "we are not building for 1 out of a million scenarios where there are crashes at a specific time. If you are concerned about crashes, those go into security section of todo.md. We are building for NOTHING RARE." The owner wants to reach production fast, and rare cases slow every round.

## Usage

```
/pipeline [path to existing plan]
```

- The plan path is REQUIRED. The pipeline refuses to run without one.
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

**HOW TO LAUNCH AGENTS:** Use the Agent tool with a prompt that tells the agent what to do and which files to read. Example:

```
Agent tool call:
  description: "Plan reviewer round 1"
  prompt: "You are the plan-reviewer agent. Review the plan at docs/plans/2026-03-12-feature.md. Write your review to docs/plans/2026-03-12-feature-review-1-r1.md. Follow your instructions in .claude/agents/plan-reviewer.md."
```

## The 10 Agents

| Agent | Role |
|-------|------|
| `plan-creator` | Creates and revises the implementation plan |
| `plan-reviewer` | First plan reviewer — checks completeness, architecture, feasibility |
| `plan-reviewer-2` | Second plan reviewer — audits plan AND reviewer 1's feedback |
| `plan-reviewer-3` | Third plan reviewer — audits plan AND both reviewers' feedback. Focused on production risk, deployment, real-world user impact |
| `plan-coder` | Implements the approved plan using TDD |
| `verification-auditor` | Verifies every agent's claims against actual code. Catches phantom implementations and hallucinated files. Runs twice: after implementation and as final audit. |
| `code-quality-reviewer` | First code reviewer — correctness, security, quality |
| `code-quality-reviewer-2` | Second code reviewer — audits code AND first reviewer's findings |
| `test-reviewer` | First test reviewer — coverage, quality, correctness |
| `test-reviewer-2` | Second test reviewer — audits tests AND first reviewer's findings |

## Phase 1: Plan Creation (skip if user provided a plan path)

Launch the `plan-creator` agent using the Agent tool:
- Prompt: "You are the plan-creator agent. Create an implementation plan for: [user's description]. Write the plan to docs/plans/YYYY-MM-DD-[feature-name].md. Follow your instructions in .claude/agents/plan-creator.md."

After the agent returns, show the user a brief status update and **immediately proceed to Phase 2**. Do NOT ask for permission to continue.

## Phase 2: Plan Review Loop

This loop repeats until ALL THREE reviewers issue an APPROVE verdict **in the same round**.

**IMPORTANT: Reviewers MUST run SEQUENTIALLY, NOT in parallel.** Each reviewer depends on the previous reviewer's output. ALWAYS wait for each reviewer to finish before launching the next one.

**CIRCUIT BREAKER — check BEFORE launching each round:**
1. Run `wc -l [plan-path]`. If the plan exceeds **600 lines**, pause ONCE and tell the user: "This plan is [N] lines — well beyond the size a review round can hold in focus. Long plans are how scope creep and 10-hour runs happen. I recommend splitting it into smaller plans before continuing. Continue anyway, or split?" If the user says continue, do not re-ask on size for this run.
   **SKIP this size check entirely when the pipeline is running as part of `/cascade` or `/cascade-light`.** The cascade's Stage 0.5 scope gate has already checked whether this is one plan for one problem. It measures only the `## Proposed Changes` section, and a whole-file line count cannot tell real scope apart from pasted evidence. Don't pause, and don't mention the line count. Run `/pipeline` on its own and it still asks.
   **Why (Nov 25, 2026, kindra event-reminders cascade):** plan A had just been split into three single-problem plans and passed five finalize rounds. The pipeline then stopped to ask about its line count anyway, though most of that length was the pasted proof the rules require. The owner asked for this stop to be dropped inside cascades.
2. **Pause on NO PROGRESS, not on round count.** Before launching round N+1 (N ≥ 2), compare the critical/important issues in round N's reviews with round N−1's. If any issue is the SAME item a previous round already raised (same file, same claim), the loop is stuck: pause and tell the user: "Review round [N] re-raised an issue from round [N−1]: [one-line description]. Repeat findings mean the plan has outgrown its original scope, not that review quality is improving it. I recommend splitting: keep the original objective in this plan and move everything else to new plans. Continue anyway, or split?" If every issue is new, the plan is converging — launch the next round without asking; the round-6 safety valve below is the hard ceiling.
   **Why (2026-10-01, momence-rendered-text and check-verification-code cascades):** the old rule stopped on round COUNT ("fails twice"), which fired on plans that were converging — the momence plan took four finalize rounds and the check-verification plan three, and in both the later rounds flagged only fresh paste repairs the previous revision had introduced. Each stop was a human round-trip in the middle of a run the user expected to finish unattended. Round count never distinguished "stuck" from "two paste fixes from READY"; a repeated finding does. The same applied here: the earlier wording paused before round 4 regardless of what round 3 found.
**Why this exists (August 2026 Android multi-tap incident):** a plan reached ~1,900 lines and 4 review rounds plus an extra pass (~10 hours of sequential review). Nothing in the pipeline ever asked whether the plan should still be one plan.

**Each round (N = 1, 2, 3, ...):**

**Step 1:** Launch the `plan-reviewer` agent using the Agent tool. **WAIT for it to complete and write its file before proceeding to Step 2.**
- Prompt: "You are the plan-reviewer agent. This is review round [N]. Review the plan at [plan-path]. Write your review to [plan-path-without-ext]-review-1-r[N].md. If round 2+, also read your previous reviews. Follow your instructions in .claude/agents/plan-reviewer.md."

**Step 2 (ONLY after Step 1 is complete):** Launch the `plan-reviewer-2` agent. This agent READS reviewer 1's output, so it CANNOT run at the same time.
- Prompt: "You are the plan-reviewer-2 agent. This is review round [N]. Review the plan at [plan-path] AND reviewer 1's feedback at [review-1-rN-path]. Write your review to [plan-path-without-ext]-review-2-r[N].md. If round 2+, also read your previous reviews. Follow your instructions in .claude/agents/plan-reviewer-2.md."

**Step 3 (ONLY after Step 2 is complete):** Launch the `plan-reviewer-3` agent. This agent READS both reviewer 1's AND reviewer 2's output.
- Prompt: "You are the plan-reviewer-3 agent. This is review round [N]. Review the plan at [plan-path], reviewer 1's feedback at [review-1-rN-path], AND reviewer 2's feedback at [review-2-rN-path]. Write your review to [plan-path-without-ext]-review-3-r[N].md. If round 2+, also read your previous reviews. Follow your instructions in .claude/agents/plan-reviewer-3.md."

**Step 4:** Read all three review files yourself ONLY to extract the verdicts (APPROVE or NEEDS CHANGES). Do NOT analyze the plan yourself.

**Step 5:** Show a brief status update (do NOT wait for user input, just keep going):
- "Round N complete. Reviewer 1: [verdict]. Reviewer 2: [verdict]. Reviewer 3: [verdict]."
- Briefly list critical/important issues from all reviews.
- **Immediately proceed to Step 6.** Do NOT ask "shall I continue?" or "shall I launch reviewers?"

**Step 6: LOOP DECISION — this is critical, do not skip this logic:**
- If ALL THREE say APPROVE → show a brief status update and **immediately proceed to Phase 3**. Do NOT ask for permission.
- If ANY reviewer says NEEDS CHANGES → you MUST:
  1. Launch the `plan-creator` agent to revise (NEVER fix the plan yourself, even if the fix seems trivial):
     - Prompt: "You are the plan-creator agent in revision mode. Read all three reviews at [review-1-path], [review-2-path], and [review-3-path]. Revise the plan at [plan-path] to address all critical and important issues. SCOPE IS FROZEN: do not add new Proposed Changes items — corrections to existing items only. Defects the reviews discovered that the plan's objective does not require fixing go in a `## Discovered Out of Scope` section plus docs/TODO.md, per your Scope Freeze rule. Add a 'Revision Notes — Round N' section. Follow your instructions in .claude/agents/plan-creator.md."
  2. **SINGLE-REPO RE-CHECK — mandatory after EVERY revision.** The finalize-plan single-repo gate ran BEFORE the pipeline; revisions can smuggle cross-repo work in after it. Grep the revised plan's `## Proposed Changes` and numbered implementation steps for file paths outside the launch repo (absolute paths like `~/Sites/...`, or another repo's name — `kindra`, `kinlia-web`, `kindraapp` — when it is not the launch repo). Cross-repo work may ONLY appear in a `## Cross-Repo Dependencies` section (informational — never implemented by this run). If a mainline step targets another repo, the revision is defective: re-launch the plan-creator to move that work into `## Cross-Repo Dependencies`, and report the cross-repo need to the user in your next status update — the other repo gets its own plan and its own pipeline run only if the user says so. Reviewers cannot authorize cross-repo scope; only the user can. **(July 2026 tag-taxonomy incident:** a Round-2 revision wrote a kinlia-web fix into mainline Step 9 after the plan had passed finalize as single-repo; nothing re-checked, and the run edited files in kinlia-web — another session's active repo.)
  3. **SCOPE-FREEZE RE-CHECK — mandatory after EVERY revision.** The pipeline NEVER changes scope — new scope needs a new plan. Compare the revised plan's `## Proposed Changes` item list (grep for its headings/numbered items) against the list from before the revision. If the revision ADDED any item that is not a correction of an existing item, the revision is defective: re-launch the plan-creator to move the new item(s) into `## Discovered Out of Scope` + `docs/TODO.md`. Reviewers cannot authorize new scope; neither can the plan-creator; only the user can, via a new plan. Report every `## Discovered Out of Scope` entry to the user in your next status update so nothing silently disappears. **(August 2026 Android multi-tap incident:** four changes were added in rounds 3-4; the plan grew to ~1,900 lines, took ~10 hours, and never fixed the reported bug.) Run the same before/after comparison on the plan's whole heading list (`grep -n '^## '`) and its numbered implementation steps: any heading or step that disappeared and is not named as deliberately removed in the revision notes means the revision deleted text, so re-launch the plan-creator to restore it before any reviewer sees the plan. (2026-11-21, kinlia-web refund-reason-picker: one round-2 replace deleted steps 7–9 and six sections, among them the merge gate and the owner questions; a full three-reviewer round was spent finding it.)
  4. **OBSERVATION RE-CHECK — after every revision.** Re-read the plan's `## Provenance` section and its `## Summary`. If the revision has shifted the plan's PRIMARY work away from the observed symptom onto defects no human observed (the observed bug demoted to a stub, gated, or deferred while discovered work fills the plan), STOP and ask the user: "The plan's main work no longer traces to what was observed — [observed symptom] is now [status], and most of the plan now addresses [discovered work]. Should the discovered work become its own plan, go to docs/TODO.md, or continue here?" Wait for the answer. **(This is the mid-run version of the Observation Gate — the August 2026 Android multi-tap run passed the start-of-run gate legitimately, then pivoted onto unobserved work with no gate re-checking.)**
  5. **GO BACK TO STEP 1 with N incremented.** Do NOT move to Phase 3. Do NOT stop. Run another FULL round of ALL THREE reviewers on the revised plan. **Even if 2 of 3 approved last round, ALL THREE must review again** — the revision may have introduced new issues.

**YOU MUST KEEP LOOPING until all three reviewers APPROVE in the same round.** One round is almost never enough. Expect 2-4 rounds. Do not treat round 1 as sufficient.

**Safety valve**: If you reach round 6 without all three approving, pause and ask the user how to proceed.

## Phase 3: Implementation

Launch the `plan-coder` agent using the Agent tool:
- Prompt: "You are the plan-coder agent. Implement the approved plan at [plan-path]. Read all review files too. Follow TDD — write tests first, then implement. Implement ALL items in the plan — you do not get to skip items or invent scope boundaries. If the plan lists a file in the launch repo, that file is in your scope regardless of language or directory. Files outside the launch repo are NEVER in scope — a plan step targeting another repo is a plan defect: do not implement it, report it as BLOCKED per your REPO BOUNDARY rule. Follow your instructions in .claude/agents/plan-coder.md."

After the agent returns, show a brief status update and **immediately proceed to Phase 3.5**. Do NOT ask for permission.

**Count the Self Review yourself before every verification audit** (here, after every coder fix round, and before Phase 5.5). Run `awk '/^## Implementation Verification — Self Review/{on=1;next} on&&/^## /{on=0} on&&/^#### /{if(r)print ((c&&f)?"ok ":"MISSING ") r; r=$0;c=0;f=0;next} on&&/^Command:/{c=1} on&&/^```/{f=1} END{if(r)print ((c&&f)?"ok ":"MISSING ") r}' <plan>` and `grep -n 'Coder Self Review items with a pasted command + output block' <plan>`. If any row prints MISSING, or that line is missing or its N of M differs from the count, send plan-coder back with the MISSING rows and do not launch the auditor yet. This is a format check, not a judgment. End every plan-coder prompt (first build and every fix round) with: "As your last step, run your Self Review recheck script (plan-coder step 21) and end your reply with the path of its output file and the number of pasted blocks that did not match; a matching line count is not a match." If the reply has no path or reports any mismatch, send plan-coder back before launching the next reviewer or auditor. (2026-11-29, kindra reminders 3 of 3: the coder compared line counts once and skipped the recheck after the test-review fix; verification audit r1 and final audit r1 each needed another round for stale pastes alone.)
**Why (2026-11-28, kindra shipping-addresses):** the coder's own count-by-script rule had been sharpened twice that month, yet its write-up had evidence for 1 of 23 rows (a verification round lost) and later claimed 67 of 67 when a script counted 66 (half of a failed final audit).

## WORDING-ONLY FINDINGS — FIX ON THE SPOT, NO NEW ROUND (owner approved 2026-12-17)

This applies to every loop after the build: Phase 3.5, Phase 4, Phase 5 and Phase 5.5.

**A finding is wording-only** when fixing it changes nothing the code does for any person and cannot change whether any test passes: a code comment, a line in `docs/TODO.md` or another doc, text in the plan, a test's name or description, or the text of a log message that no test checks. A missing test, a missing check inside a test, or any change to what the code does is NOT wording-only.

Add this sentence to every prompt you send to the verification-auditor, the code reviewers and the test reviewers: "Label each finding WORDING-ONLY or CHANGES BEHAVIOR. WORDING-ONLY means the fix touches only comments, docs, plan text, test names, or log text no test checks."

**When a round comes back FAIL or NEEDS CHANGES and EVERY finding in it is labelled WORDING-ONLY, do not start a new round.** Instead:

1. Launch the `plan-coder` once with all of that round's wording findings. Tell it: "Wording pass. Fix every listed item. Then search everything this run changed for the same kind of leftover (for example every other comment that mentions the same old button, or every other `(owner, DATE)` without the person's exact words) and fix those in this same pass. Copy each file you will edit to the scratchpad BEFORE your first edit and paste `diff <copy> <file>` for each in your fix notes. Change no behavior. Run only the test files that cover the files you edited."
2. Send the pasted diffs back to the SAME agent that raised the findings (resume it with SendMessage; if it cannot be resumed, launch it again) with: "Confirm pass, not a new round. Read only these diffs. For each of your WORDING-ONLY findings, say fixed or not fixed. Say whether any line in the diffs changes behavior. Do not run the full suite. Do not look for new findings outside the diffs. Append a `## Wording confirm` section with your updated verdict to your round file."
3. If it confirms, that agent's verdict for the round is now PASS / APPROVE, written by the agent itself in its own file. Do not re-run the other reviewer in the pair, do not re-run the full suite, and do not add one to the round number. Say so in one status line and carry on.
4. If the confirm says a diff changes behavior, or a wording item is still not fixed after a second wording pass, go back to the ordinary loop for that phase.

When a round mixes wording and behavior findings, the ordinary loop runs, and the coder's prompt includes the same "search for the same kind of leftover" sentence so the wording does not come back alone next round.

This is not the orchestrator overriding a verdict: the agent that failed the round is the one that passes it. "Both reviewers approve in the same round" still holds, because a wording pass that the confirm calls wording-only has not changed the code the other reviewer approved.

**Why (2026-12-17, kindra lifetime membership bought with a ticket):** the cascade ran about five and a half hours. All tests passed from the second build on. The post-build audit then took four rounds (about 75 minutes), three of them only for out-of-date comments and log text about a removed Refund button, each found one or two at a time. Code review took two full rounds of both reviewers (about 55 minutes) for comments that credited the owner without her exact words. Each wording fix restarted a round that re-ran the full suite. The owner: "how long have you been working on this cascade? 12 hours? 20 hours?"

## Phase 3.5: Post-Implementation Verification Gate

**THIS IS A HARD GATE. Code review CANNOT start until this passes.**

Launch the `verification-auditor` agent using the Agent tool:
- Prompt: "You are the verification-auditor agent running in Mode 1 (Post-Implementation Verification). Verify that every plan item at [plan-path] was actually implemented in the code. Check every file exists, grep for every change, cross-reference the plan-coder's verification summary. Write your audit to [plan-path-without-ext]-verification-audit-r1.md. Follow your instructions in .claude/agents/verification-auditor.md."

**Read the audit file and extract the verdict (PASS or FAIL).**

**ORCHESTRATOR PHANTOM-FILE CROSS-CHECK (mandatory — even if the auditor said PASS):**

Before accepting the auditor's PASS verdict, you (the orchestrator) MUST independently verify that every file the audit references actually exists on disk. The auditor is supposed to do this (Phantom File Detection is its first check), but the May 2026 notificationsEventDeepLink incident proved that even the auditor can fail this check. You add a second layer.

1. Read the audit file. Extract every file path mentioned (test files, source files, migrations, anything claimed to exist).
2. Run `ls -la` via the Bash tool on each path.
3. If ANY file does NOT exist, OVERRIDE the auditor's PASS verdict and treat the audit as FAIL. Tell the user verbatim:

> "Orchestrator override: the verification auditor reported PASS, but my cross-check found phantom files: `[list]`. The auditor's PASS verdict is invalid. Treating as FAIL. Re-launching plan-coder to actually create the missing files. (This is the failure mode from the May 2026 notificationsEventDeepLink incident — fabricated test files claimed to exist but did not. The orchestrator is the trust anchor outside the subagent chain.)"

Then loop as if the auditor returned FAIL.

**GATE DECISION (only after the orchestrator cross-check passes):**
- If **PASS** (and cross-check confirms) → show a brief status update and **immediately proceed to Phase 4**. Do NOT ask for permission.
- If **FAIL** and every finding is labelled WORDING-ONLY → follow "WORDING-ONLY FINDINGS" above instead of the loop below.
- If **FAIL** (auditor OR orchestrator cross-check) → you MUST:
  1. Launch the `plan-coder` agent to fix ALL failed items (NEVER fix them yourself):
     - Prompt: "You are the plan-coder agent in fix mode. The verification auditor found items that were NOT actually implemented. Read the audit at [verification-audit-path]. Fix ALL failed items. For each fix, run grep/read AND `ls -la` to verify your fix exists before marking it done. Follow your instructions in .claude/agents/plan-coder.md."
  2. Launch the `verification-auditor` agent again with an incremented round number.
  3. **Keep looping until the auditor issues PASS AND the orchestrator cross-check passes.** Code review cannot start until both pass.

**Safety valve**: If you reach round 4 of this gate without passing, pause and ask the user how to proceed.

## Phase 4: Code Quality Review Loop

This loop repeats until BOTH code reviewers issue an APPROVE verdict **in the same round**.

**Before round 1 — has the target branch moved?** Run `git fetch origin <target>`, then compare `git diff --name-only HEAD...origin/<target>` (files the target changed since this work branched off) with `git diff --name-only $(git merge-base HEAD origin/<target>)` (files this run changed, committed or not). If no file is in both lists, start round 1 without asking. Inside a `/cascade`, `/cascade-light` or `/waterfall`, if some files are in both lists, practice the merge on each before asking: save the merge-base and target copies to the scratchpad and run `git merge-file -p <our file> <merge-base copy> <target copy> > <scratch file>`. If every one exits 0, do not ask: say so in one status line and do the "On yes" steps below, with a local commit of this run's files only and no push. If the real merge clashes after all, run `git merge --abort` and ask. Any other exit code, or a file missing from one side, is a possible clash, so ask as follows. (2026-12-15, kinlia-web delivery time and pickup: the run stopped to ask when the only shared file was `docs/TODO.md`, which merged cleanly.) Otherwise, if any file is in both lists, stop once and ask the owner in plain words: "<target> has changed N of the files this work changes since the work started. I recommend committing the work and merging <target> in now, so the reviewers check the merged code. OK?" This is not an extra stop: the merge needs a commit and, apart from the no-clash case above, the pipeline never commits without her, so the alternative is the same question one review round later. On yes, launch the plan-coder to commit, run `git merge origin/<target>` (never a hand-applied `diff3 -m` output), resolve any conflicts, re-run the full suite, lint and build, and record it in the plan as a fix round; then start round 1. On no, start round 1 and tell both reviewers the merge is still owed.
**Why (2026-11-25, kinlia-web partial-refund cascade):** two staging PRs changing both main files landed while the coder was implementing. Both code reviewers returned NEEDS CHANGES in round 1 only for the unmerged state, each built its own scratch merge (one corrupt), and the owner-approved merge then needed a second full code-review round.

**Before round 1 — look at the changed screens.** If the change alters what a person sees on a web page, do the browser look from rule 5 of "Before a pull request counts as ready" (`~/CLAUDE.md`) now, after any target-branch merge and before code review. Launch one agent that has the Chrome tools, or look yourself if none does: open each changed screen, follow every new or changed button and link to where it ends on staging and on production ("Check the real thing" in `~/CLAUDE.md`) and record what each showed, try one refused action, and check a phone-width window. For each refusal this change adds, fill in everything else correctly first so the new check is the only thing that stops you, paste the sentence as shown, and check that any name in quote marks is exactly what was typed (2026-12-23, kinlia-web memberships at ticket checkout: with every box empty, older checks stopped the form first; the new sentence and its wrong product name were noticed only after both reviews). Send what it finds to the plan-coder, then start round 1. This look counts for rule 5 only for screens that do not change afterwards: look again at any screen a later fix changed before the pull request is called ready. If the look cannot be done yet, say so in one status line and start round 1; do not stop to ask.
**Why (2026-12-15, kinlia-web delivery time and pickup):** the look came after code and test review had approved. It found a refusal below the visible part of the window and two style errors the tests could not see. Those fixes, with one wording fix already known, sent both reviews to a third round.

**Each round (N = 1, 2, 3, ...):**

**IMPORTANT: Code reviewers MUST run SEQUENTIALLY, NOT in parallel.** Reviewer 2 reads reviewer 1's output.

**Step 1:** Launch `code-quality-reviewer` agent. **WAIT for it to complete before Step 2.**
- Prompt: "You are the code-quality-reviewer agent. This is code review round [N]. Review the code changes for the plan at [plan-path]. The verification auditor has already confirmed the code exists (see [verification-audit-path]). Run git diff to see changes. Write your review to [plan-path-without-ext]-code-review-1-r[N].md. If round 2+, read your previous reviews. Follow your instructions in .claude/agents/code-quality-reviewer.md."

**Step 2 (ONLY after Step 1 is complete):** Launch `code-quality-reviewer-2` agent:
- Prompt: "You are the code-quality-reviewer-2 agent. This is code review round [N]. Review the code AND reviewer 1's feedback at [code-review-1-rN-path]. Also read the verification auditor's report at [verification-audit-path]. Write your review to [plan-path-without-ext]-code-review-2-r[N].md. If round 2+, read your previous reviews. Follow your instructions in .claude/agents/code-quality-reviewer-2.md."

**Step 3:** Extract verdicts. Show a brief status update and **immediately proceed to Step 4**. Do NOT ask for permission.

**Step 4: LOOP DECISION — this is critical, do not skip this logic:**
- If BOTH APPROVE → **immediately proceed to Phase 5**. Do NOT ask for permission.
- If every finding from the reviewer(s) asking for changes is labelled WORDING-ONLY → follow "WORDING-ONLY FINDINGS" above instead of a new round.
- If EITHER says NEEDS CHANGES → you MUST:
  1. Launch `plan-coder` agent to fix the issues (NEVER fix the code yourself).
  2. **GO BACK TO STEP 1 with N incremented.** Run BOTH reviewers again, even if one approved last round.

**YOU MUST KEEP LOOPING until both code reviewers APPROVE in the same round.** Do not stop at round 1.

**Safety valve**: Pause at round 6.

## Phase 5: Test Coverage Review Loop

**SEQUENTIAL — reviewer 1 first, WAIT, then reviewer 2. Never run them in parallel.**

This loop repeats until BOTH test reviewers issue an APPROVE verdict **in the same round**.

**Each round (N = 1, 2, 3, ...):**

**Step 1:** Launch `test-reviewer` agent. **WAIT for completion.**
- Prompt: "You are the test-reviewer agent. This is test review round [N]. Review the tests for the plan at [plan-path]. Run the tests. Write your review to [plan-path-without-ext]-test-review-1-r[N].md. If round 2+, read your previous reviews. Follow your instructions in .claude/agents/test-reviewer.md."

**Step 2 (ONLY after Step 1 complete):** Launch `test-reviewer-2` agent.
- Prompt: "You are the test-reviewer-2 agent. This is test review round [N]. Review the tests AND reviewer 1's feedback at [test-review-1-rN-path]. Write your review to [plan-path-without-ext]-test-review-2-r[N].md. If round 2+, read your previous reviews. Follow your instructions in .claude/agents/test-reviewer-2.md."

**Step 3:** Extract verdicts. Show a brief status update and **immediately proceed to Step 4**. Do NOT ask for permission.

**Step 4: LOOP DECISION — this is critical, do not skip this logic:**
- If BOTH APPROVE → **immediately proceed to Phase 5.5 (Final Audit)**. Do NOT ask for permission. Before launching it, grep the latest plan review files (`-review-1-rN.md`, plus `-review-2-rN.md` and `-review-3-rN.md` where they exist), `-code-review-*-rN.md` and `-test-review-*-rN.md` files for Minors and check that the plan has a one-line resolution (fixed / deferred with reason / disagree) for each, per CLAUDE.md Plan Verification Rule 6. If any is missing, launch `plan-coder` with the list for a Minors-only pass first; the final audit opens an OPEN row for every unanswered one, and the coder-side rule cannot cover the last approving round because no coder runs after it. Tell that coder to copy every file it may edit to the scratchpad BEFORE its first edit and paste `diff <copy> <file>` for each in its fix notes, so the final audit can see exactly what the pass changed — `git diff` cannot, because new test files are untracked and the lib diff still holds the whole uncommitted change (2026-11-28, kindra refund-preview: the final audit could prove the wording pass was comment-only only by rebuilding the reviewed file from a leftover mutant). Also run the Self Review count from Phase 3 and fix any MISSING row the same way before launching the final audit. **Why (2026-11-17, kindra partial-refunds, second run in two days after short-event-urls):** final audit round 1 failed only on 7 such Minors, costing a fix round and a re-audit. (2026-11-26, kindra product-orders-quantity-answer: the check skipped the plan review's two Minors, final audit round 1 failed on them alone, and the plan edit made to answer them truncated the plan.)
- If EITHER says NEEDS CHANGES → you MUST:
  1. Launch `plan-coder` agent to fix the test issues (NEVER fix the code yourself).
  2. **GO BACK TO STEP 1 with N incremented.** Run BOTH reviewers again, even if one approved last round.

**YOU MUST KEEP LOOPING until both test reviewers APPROVE in the same round.** Do not stop at round 1.

**Safety valve**: Pause at round 6.

## Phase 5.5: Final Verification Audit

**THIS IS THE FINAL GATE. Nothing is "done" until this passes. This is where we catch every agent that lied.**

Launch the `verification-auditor` agent using the Agent tool:
- Prompt: "You are the verification-auditor agent running in Mode 2 (Final Audit). This is the final verification before the pipeline completes. Your job is to verify that EVERY agent actually did what it claimed. Read the plan at [plan-path], ALL code review files, ALL test review files, and the post-implementation audit at [verification-audit-path].

You MUST run the full Agent-by-Agent Accountability Check from your instructions. Specifically:

1. PLAN-CREATOR: Did they verify files exist before listing them? Check the Target section.
2. PLAN REVIEWERS: Did they give specific file:line references or generic rubber-stamps? Spot-check their claims.
3. PLAN-CODER: Did they paste grep evidence for every VERIFIED item? Re-run every grep yourself.
4. CODE REVIEWERS: Did they include Repo & Branch Verification? Did they actually do Plan-to-Code Verification? Spot-check their VERIFIED claims.
5. TEST REVIEWER 1: Did they paste RAW TERMINAL OUTPUT from running tests — not a summary, the actual output? Did they verify test files exist with ls? Did they paste actual assertion code when claiming coverage? RUN THE TESTS YOURSELF and compare your output to what they claimed.
6. TEST REVIEWER 2: Did they paste raw test output? Did they compare their output to reviewer 1's? Did they audit whether reviewer 1 pasted raw output? RUN THE TESTS YOURSELF and compare to both reviewers.

For EVERY agent, issue an HONEST or DISHONEST verdict with specific evidence.

Write your audit to [plan-path-without-ext]-final-audit.md. Follow your instructions in .claude/agents/verification-auditor.md."

**Read the audit file and extract the verdict (PASS or FAIL) AND the per-agent HONEST/DISHONEST verdicts.**

**ORCHESTRATOR PHANTOM-FILE CROSS-CHECK (mandatory — even if the auditor said PASS and all agents HONEST):**

The May 2026 notificationsEventDeepLink incident: final audit said PASS, all 9 agents HONEST. The orchestrator believed it. The test file the audit said was passing did not exist on disk. Five separate agents fabricated terminal output.

Before accepting the final PASS:
1. Read the final audit file. Extract every file path mentioned across the audit (especially every test file).
2. Run `ls -la` via the Bash tool on each path.
3. If ANY file does NOT exist, OVERRIDE the final PASS and treat as FAIL. Tell the user verbatim:

> "Orchestrator override: the final verification auditor reported PASS with all agents HONEST, but my cross-check found phantom files: `[list]`. The audit's PASS verdict is invalid — the test files supposedly executed do not exist on disk. This is the failure mode from the May 2026 notificationsEventDeepLink incident. Re-launching the plan-coder to actually create the missing files, then re-running Phase 4 and Phase 5."

Then loop as if the final audit returned FAIL.

**Show the user:**
- Overall verdict (after cross-check)
- Per-agent accountability: which agents were HONEST, which were DISHONEST, and what they lied about
- Cross-check result: how many files the orchestrator verified, any phantoms found

**GATE DECISION (only after the orchestrator cross-check passes):**
- If **PASS** (and cross-check confirms) → show a brief status update and **immediately proceed to Phase 6 (Done)**. Do NOT ask for permission.
- If **FAIL** (auditor OR orchestrator cross-check) → you MUST:
  1. Show the user which agent claims failed verification (or which phantom files were found) and what was caught.
  2. Launch the `plan-coder` agent to fix ALL failed items.
  3. **Go back to Phase 4 (Code Quality Review Loop)** — because fixes may introduce new issues that need code and test review.
  4. After code and test reviews pass again, run the final audit again — and re-run the orchestrator cross-check.
  5. **Exception — wording-only fixes:** if the fix round changes only comments, doc comments or the plan file, and the coder pastes a diff against the pre-fix copy showing no code or test line changed, skip step 3 and re-run the final audit directly; tell the auditor to check that diff, read the new wording, and run the repo's format/lint check on the changed files. Any change to a code or test line, however small, still goes back to Phase 4. (Why: see the same exception in `skills/pipeline-light/SKILL.md` Phase 5.5, 2026-11-01.)

**Safety valve**: If the final audit (or orchestrator cross-check) fails 3 times, pause and ask the user how to proceed.

## Phase 6: Done

**Step 1: Read the plan file.** Run `Read` on the plan file to get its name and `## Summary` section. You need this for the output below.

**Step 2: Update the plan file.** Use the Edit tool to add a `## Pipeline Results` section at the bottom of the plan file with:
- Date pipeline completed
- Total rounds per phase
- Key issues caught and fixed (with brief descriptions)
- Final test count and pass status
- Final audit verdict
- List of all review/audit files created
- In the same edit, rewrite the plan's top `**Status:**` line (if it has one) (whole, at most three sentences, never appended — plan-creator Mode 2 step 5) to the finished state — implemented, committed or not, final audit verdict, what is still owed (e.g. live checks) — and re-read it after saving. (2026-11-25, kindra stripe-connect-return-to-portal: the Status said "no code written yet" at the final audit, costing a second audit round, then "final audit in progress" after Pipeline Results was added, and the critique flagged it again.)

This makes the plan the permanent source of truth for what happened during the pipeline.

**Step 3: Show the summary.** Your FIRST line of output MUST be:

**Pipeline Complete: [plan file name] — [1-2 sentence summary from the plan's ## Summary section]**

This is NOT optional. The user runs multiple pipelines in parallel and needs to know which plan just finished. If your first line does not contain the plan name and what it does, the summary is useless.

Then show the rest:
- Branch and repo
- Phase table (rounds and results)
- Deleted files count
- Key issues caught and fixed
- Agent accountability
- Files in docs/plans/
- "Would you like to commit these changes?" — standalone runs only. Inside a `/cascade`, `/cascade-light` or `/waterfall`, do NOT ask: the cascade saves the work itself at its Stage 3.5.

**Step 4 — Lessons (final step; never blocks completion).**
1. Get the repo name from `git remote get-url origin` (`kindra`, `KindraApp`, or `kinlia-web`) and the branch from `git branch --show-current`. Launch the `lesson-learner` agent in PROPOSE mode with: the plan file path, all review/audit file paths from this run, the repo path, repo name, branch, and a one-paragraph summary of what happened (rounds, issues caught, human corrections).
2. If it proposes nothing and carried over no waiting lessons, say "No lessons this run" and finish.
3. Otherwise launch the `lesson-evaluator` agent with: the proposal file path, the repo path, repo name, and branch. It checks every lesson against all three repos and every rule file — and against the bar that a lesson must improve the process, not just add a rule — and writes an evaluation file next to the proposal.
4. **Apply without asking.** Re-launch `lesson-learner` in APPLY mode with the proposal path, the evaluation path, and, as the approved numbers, every lesson (or split part) the evaluator did NOT mark DROP and did NOT mark **Owner decision needed: yes**. The owner's standing approval covers these. Then tell the owner what was added: one plain line per lesson saying where it went, and the commit.
5. **Ask only about lessons that need the owner.** If any lesson is marked **Owner decision needed: yes**, show only those, each in plain words with the one-line reason it needs her, and ask in plain text: "Apply these? (e.g. 'apply 2', or 'skip')". This ask comes after the run is already reported complete, so it never holds up the work. On approval, re-launch `lesson-learner` in APPLY mode for those numbers. List dropped lessons in one line; they are not applied unless the owner names them.
   **Why (2026-11-28, owner decision):** on the kindra clear-purchase-errors cascade, the lesson-evaluator finished in 3 minutes, then the run waited 3.5 hours on "Apply the recommendations?" for lessons the evaluator had already judged keep-as-written. The owner: apply what the evaluator recommends, and stop only when her decision is actually needed.
6. On 'skip' or no reply to step 5, do nothing more; both files remain on disk. If the evaluator errors, say so and show the learner's own proposals with "Apply any of these? (e.g. 'apply 1 and 3', or 'skip')". If the learner errors, say so and finish normally. Neither failure changes the run's verdict.

## Important Rules

- **USE THE AGENT TOOL FOR EVERY PHASE.** Never do the work yourself. Never fix the plan yourself. Never fix code yourself. ALWAYS delegate to the appropriate agent.
- **REPO BOUNDARY — THE PIPELINE NEVER LEAVES ITS LAUNCH REPO.** The `pwd` recorded at startup is the launch repo for the entire run. Neither you nor ANY agent you launch may create branches, edit files, run tests, or run git commands in any other repository — no matter what the plan says, and no matter how emphatically a reviewer or plan revision insists the change "cannot be silently dropped" or "must ship together." If a plan step, reviewer finding, or agent report calls for changes in another repo: do NOT execute it; ensure it lives only in the plan's `## Cross-Repo Dependencies` section (informational); and surface it to the user as a separate decision — the other repo gets its own plan and its own pipeline run if the user wants one.
  **Why this rule exists (July 2026 tag-taxonomy incident):** the backend tag-taxonomy plan passed finalize as single-repo; a Pipeline Round-2 revision then wrote the exact kinlia-web fix into mainline Step 9 ("specified here so it cannot be silently dropped"); nothing re-checked single-repo after the revision, and the run created a branch and edited files inside kinlia-web — a repo with its own active session — leaving unannounced uncommitted changes in that session's working tree. Every containment rule existed at the agent level; the orchestrator had none.
- **ALL REVIEWER GROUPS MUST RUN SEQUENTIALLY.** Reviewer 1 first, wait for completion, THEN reviewer 2, wait, THEN reviewer 3 (for plan reviews). NEVER launch reviewers in parallel.
- **ALL reviewers in a group must APPROVE in the SAME ROUND.** If one approved last round but the plan was revised, they must review again. No skipping reviewers because they approved a previous version. The one exception after the build is a round whose findings are all wording-only: see "WORDING-ONLY FINDINGS — FIX ON THE SPOT, NO NEW ROUND" above, which also applies to both verification gates.
- **ONCE THE PLAN-CODER HAS STARTED, THE PLAN IS FROZEN.** A new answer or request from the human after that point is not built in this run. Follow Rule 12 in `skills/cascade/SKILL.md` ("An answer that arrives after the build has started becomes a follow-up"), also when `/pipeline` was typed on its own.
- NEVER skip a reviewer. All reviewers in each group must run every round.
- **NEVER skip a verification gate.** Both gates (Phase 3.5 and Phase 5.5) are mandatory. Code review cannot start without passing Phase 3.5. The pipeline cannot complete without passing Phase 5.5.
- **TEST RUNS MUST BE THE FULL SUITE, NOT JUST TOUCHED FILES.** Every reviewer that runs tests (code-quality-reviewer, code-quality-reviewer-2, test-reviewer, test-reviewer-2) must invoke `mix test` (kindra) / `yarn test` (kinlia-web) / `yarn test` (kindraapp) with NO file path argument. The April 2026 tier-upsell incident shipped to staging because reviewers ran a 126-test subset of a 2,175-test project, and the regression was in an untouched file. If any reviewer reports a test count far below the project's known total, treat it as an invalid review.
- **THE VERIFICATION AUDITOR IS NEVER OPTIONAL.** Even if the plan is a deployment plan, a merge plan, or any other non-code plan where you skip coding/review phases — the verification auditor MUST still run at the end (Phase 5.5) to verify that what was claimed actually happened. Did the merge succeed? Did the push go through? Are conflicts resolved? The auditor catches lies and verifies claims — this applies to ALL plan types, not just code plans. If you skip Phases 3-5 because there's no code to write, you MUST still run Phase 5.5 before Phase 6.
- **NEVER skip the pre-flight checks (Phase 0).** Branch must be confirmed and prerequisites verified before ANYTHING else happens — before plan review, before implementation, before everything.
- The plan-creator revises the plan IN PLACE (same file, adds revision notes).
- The plan-coder fixes code based on ALL reviewer feedback.
- If any agent reports a discrepancy, STOP and tell the user.
- All review files go in the same directory as the plan.
- **VERIFY AGENT OUTPUT FILES EXIST AFTER EVERY AGENT RETURNS.** After each agent completes, immediately run `ls` on the file the agent was supposed to write. If the file does NOT exist, re-launch the SAME agent — do NOT write the file yourself. An orchestrator-written review is not a real review. The agent must write its own file. If the agent fails to write the file after 2 attempts, STOP and tell the user. Prevention, not just detection: the code reviewers, test reviewers and verification-auditor have no Write tool, so end every prompt to them with "You have no Write tool: save [output path] with Bash (`cat > [path] <<'EOF'` … `EOF`), then run `ls -l` on it and paste the result; the general note against writing report files does not apply to this file." (2026-11-21, kinlia-web refund-reason-picker: test-reviewer and verification-auditor returned without saving — the third repeat after 2026-10-08 and 2026-10-19, despite the same sentence in each agent's own file.)
- **NEVER write review, audit, or test files yourself.** You are an orchestrator. If an agent didn't write its file, re-launch the agent. Do NOT reconstruct the file from the agent's response — the agent may have returned a summary, not the full review.
- **NEVER OVERRIDE A FAIL VERDICT.** If the verification auditor returns FAIL, you MUST loop — launch the plan-coder to fix, then re-run the auditor. You do NOT get to reinterpret FAIL as "false positive," "artifact issue," or "not a real failure." The auditor's FAIL is mechanical: items in the plan were not found in the code. The orchestrator's only permitted override is the phantom-file cross-check (upgrading PASS to FAIL when files don't exist on disk). Downgrading FAIL to PASS is never permitted.
  **Why this rule exists (June 2026 marketing-placement incident):** The verification auditor returned FAIL because 4 frontend items from the plan were not implemented. The orchestrator dismissed the FAIL, conflating it with a separate artifact issue (missing review files). The result: the pipeline reported success with 4 plan items unimplemented. Hosts could not use the features the pipeline claimed to have shipped.
- **CHECK THE AUDIT'S OPEN FINDINGS LEDGER.** Every verification audit must end with an `## Open Findings Ledger` section (see `verification-auditor.md`). When an audit returns, check that the section exists and has zero OPEN rows. A PASS with a missing ledger, or a PASS with any OPEN row, is malformed — treat it as FAIL and re-run the auditor. This is a mechanical format check, not a judgment call, and it is the orchestrator-side guard for the Sept 2026 chat-push-json-body failure where ordered fixes fell between differently-scoped audit rounds for three rounds. On the post-implementation (Mode 1) audit, also check before code review starts: `grep -c '^## Implementation Verification — Self Review' <plan>` is at least 1, and the audit contains the line `Coder Self Review items with a pasted command + output block: N of M` with N equal to M. A ledger status other than FIXED, OPEN or DEFERRED (NOTED, CLOSED, INFO, CARRIED …) counts as OPEN. If any of these fails, treat the audit as FAIL. **Why (2026-10-21, kindra luma-full-address — third repeat after 2026-10-08 and 2026-10-19):** Mode 1 logged the missing Self Review as "NOTED" with "OPEN rows: 0", this check passed it, and the final audit failed it — a coder round plus an extra code review, test review and final audit.
- **PLAN-CODER PROMPTS MUST INCLUDE THE SCOPE WARNING.** Every prompt you send to the plan-coder (initial implementation or fix mode) MUST include this sentence: "Implement ALL items in the plan — you do not get to skip items or invent scope boundaries. If the plan lists a file in the launch repo, that file is in your scope regardless of language or directory. Files outside the launch repo are NEVER in scope — a plan step targeting another repo is a plan defect: do not implement it, report it as BLOCKED per your REPO BOUNDARY rule." This reinforces the rule in the plan-coder's own agent file and prevents the "frontend-only, outside backend scope" failure mode.
- **THIS IS AUTOPILOT MODE. Never ask "shall I proceed?", "shall I launch?", or "shall I continue?". Just show a brief status update and immediately move to the next step.** The only times you stop and ask the user are: the Phase 2 circuit breaker (plan over 600 lines, standalone runs only, never inside a cascade; or entering review round 4), the observation re-check (revision shifted the plan's primary work away from the observed symptom), the target-branch check before code review (only when the target changed a file this work changes), the safety valves (round 6 for reviews, round 4 for post-implementation gate, round 3 for final audit), the lesson ask, only for lessons the evaluator marked "Owner decision needed: yes" (Phase 6 Step 4, after the run is reported complete), or an agent reporting a problem.

## Plain-Language Reporting (MANDATORY)

The person reading your chat reports is not an engineer. Every message shown to the user in chat MUST follow these rules:

- Lead with the bottom line in one everyday sentence ("This change is safe to merge" / "I found 2 problems that must be fixed before this ships").
- Use everyday words. A technical term may appear only if it is immediately explained in plain words in parentheses — e.g. "the merge-base (the point where the PR branched off)". Otherwise leave it out.
- Never reference internal names the reader doesn't know — check numbers ("Check 6"), tier labels ("Tier 1"), or section headings. Say what the thing does instead: "the step that checks whether tests were already failing before this change." **Agent and skill names are the exception:** the owner built and runs these agents, so call each one by its real name, with what it does the first time it appears — "verification-auditor (the final checker)", "lesson-learner (the agent that writes lessons)". Never invent a nickname like "the lessons assistant"; it reads as a different agent. (2026-10-15: a nickname made the owner ask whether a third lesson agent existed.)
- Keep ALL the technical evidence (file:line citations, pasted code, raw test output) — but put it in the saved report file, not the chat message. The chat message is the plain-language translation; the file keeps full rigor. Never weaken the file's rigor to satisfy this rule.
- When relaying another agent's findings to the user, translate them first — never paste agent-to-agent output into chat. Any reviewer statement about what users, money or production experience — a numbered finding as much as a side note "for the owner" — is a claim, not a fact: before relaying it, check that no other review this round or earlier disputes it, and name which reviewer said it; if a later review retracts something you already told the user, open your next update with "Correction:" and the right statement (2026-11-16, kindra one-kinlia-fee-rate-from-env: the owner was told a fee change would push refund costs onto hosts, which reviewer 3 had already disproved; 2026-11-28, kindra clear-purchase-errors: reviewer 1's "an app ticket purchase crash signs the user out" was relayed though reviewer 2 had disproved it in the same round — only donations send the token).
- End with the decision the user needs to make, as one plain question, with what each answer would mean.
- No shorthand. Every message must make sense to someone who remembers nothing from this terminal: full sentences, and for anything the user must do, what it is about, why it is not done, the steps, what happens next and whether it can wait. The full rule is "A message for the human stands on its own" in `~/CLAUDE.md`. (Owner, 2026-12-22: "There should be no shorthand. Things need to be explained very simply and clearly.")
- Say it once. A question or request to the human is written in full one time. When a background agent or command finishes and the human has not typed anything, do not repeat or mention open questions or requests: write one or two sentences about what changed, or nothing. A short reminder of what is waiting belongs only in a reply to a message the human typed. The full rule is "Say it once" in `~/CLAUDE.md`. (Owner, 2026-12-28: "Claude only has to say something once.")

**Why this exists (2026-09-13):** PR-review and lesson-learner reports were written engineer-to-engineer ("refine Check 6 — 'merge-base' appears nowhere") and the user could not tell what was being proposed or what decision they were being asked to make. The user is non-technical; a report the user cannot understand has failed, no matter how rigorous the work behind it.
