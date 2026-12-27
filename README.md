# Agents for Dependable Coding

A team of AI agents and orchestration skills for Claude Code that automate code planning, review, testing, and verification — with layered auditing to catch both incorrect code and dishonest agent claims.

## What This Is

This is a set of markdown-based agent prompts and skill playbooks that turn Claude Code into a multi-agent development pipeline. Each agent has a specific role and runs autonomously as a subprocess with its own tools.

## Which process to use

| The work | Run | What happens |
|----------|-----|--------------|
| A small fix or small feature (under roughly 300 lines of app code, no money involved) | `/quick` | Builds a one-page plan from the planning terminal: code with tests, one review, one full test run, then a pull request into staging. |
| Anything bigger, with a plan already drafted | `/cascade` | Checks the plan, builds it, reviews it, then critiques the result. Uses the light pipeline unless the plan moves money or restructures stored data; then it uses the full pipeline with every reviewer. |
| A plan that turns out to be several separate problems | `/waterfall` | Runs each part as its own cascade, one after another, in one terminal, with one pull request at the end. |

Every one of these ends the same way: the run commits its own work, pushes the feature branch and opens a pull request into the staging branch. It then sends its report to the terminal that wrote the plan, which runs `/intent-check`; the builder shows that report and answers it. It never merges; merging is the owner's decision.

## Architecture

```
/pipeline (skill = orchestrator instructions)
  └── Claude Code (follows the skill, acts as orchestrator)
        ├── Agent: plan-creator
        ├── Agent: plan-reviewer (×3 reviewers)
        ├── Agent: plan-coder
        ├── Agent: verification-auditor
        ├── Agent: code-quality-reviewer (×2 reviewers)
        └── Agent: test-reviewer (×2 reviewers)
```

## How It Works

### Before the pipeline even starts

**`/finalize-plan`** — 13-check gate that proves the plan was written from reading actual code, not from memory. Catches wrong field names, wrong return types, contradictions, missing test plans. Nothing enters the pipeline without passing this.

### The full `/pipeline` flow (10 agents, sequential)

1. **Pre-flight** — refuses protected branches, checks for uncommitted entanglements, confirms the code the plan targets actually exists on this branch.
2. **Plan review loop** — 3 reviewers, each with a different lens (completeness/architecture, cross-project/data-model, production-risk/deployment). They partition the Verified References so every code claim is checked. Loops with plan-creator revisions until all 3 approve.
3. **Implementation** — plan-coder implements using strict TDD (tests first, then code, then lint, then smoke test with real data, then self-verification with pasted grep evidence).
4. **Post-implementation verification** — the "lie detector" auditor confirms everything the coder claimed actually exists in the code. Phantom file detection runs first and is terminating.
5. **Code review loop** — 2 reviewers, one auditing the other. They run the full test suite themselves, run lint themselves, and do plan-to-code verification.
6. **Test review loop** — 2 reviewers asking "could this test pass with broken code?" They independently `ls -la` every test file and paste raw terminal output.
7. **Final audit** — the verification auditor re-runs, this time checking all 9 agents' claims. Marks each HONEST or DISHONEST.

### `/pipeline-light` (the default)

Same gates and auditor as `/pipeline`, but one reviewer per stage instead of two or three. `/cascade` uses it for every plan that does not move money and does not restructure stored data.

### `/cascade`

Chains finalize → pipeline → critique in one command, then saves the work as a pull request into staging. It picks the pipeline itself from a written two-question rule: does the plan move money, and does it restructure stored data? Yes to either runs the full `/pipeline`; otherwise `/pipeline-light`.

### `/quick`

The lane for small changes. No finalize rounds, no reviewer chain, no critique: the planning terminal writes a one-page plan, and a fresh terminal builds it with tests, gets one review, runs the full test suite once and opens the pull request. It stops and recommends `/cascade` if the change moves money, rewrites stored data, or is bigger than about 300 lines of app code.

### `/waterfall`

For a plan that is really several separate problems. Runs each one through the cascade stages in turn, on one branch, with a commit after each and one pull request at the end.

### `/intent-check`

Runs in the terminal where the plan was discussed. The build run starts it by itself when it finishes, shows the result and answers it (`skills/intent-check/check-back.md`). It checks the finished work against everything said in that planning conversation, which the cascade's own agents never see.

### `/critique` — Adversarial post-pipeline audit

Runs after the pipeline finishes and acts as an independent outsider who owes the pipeline nothing. Its loyalty is to the user's intent.

The key distinction: the verification-auditor (inside the pipeline) catches **lies** — agents claiming work they didn't do. `/critique` catches **bad judgment** — agents who did what they claimed, but the result is still wrong.

What it actually does, step by step:

1. **Reads the entire plan fresh** — including every override, user quote, and "must not default" marker. It's building a checklist of "what did the user actually ask for?"
2. **Reads every review and audit file** the pipeline produced — noting what issues were raised, what escalated, and what got dismissed.
3. **Phantom file check** — independently runs `ls -la` on every file the pipeline claimed to create or test. If any don't exist, automatic REJECT.
4. **Live feature verification** — if the plan has Live Verification Steps, the critique agent executes them against real data itself. If any fail, automatic REJECT ("the pipeline passed all checks but the feature doesn't actually work").
5. **Interaction-change verification gate** — if the diff touches anything a user types into or taps, and nobody actually tested it on a device/simulator, the verdict is capped at CONCERNS (cannot approve). It writes a manual test script for you instead.
6. **Plan-vs-code fidelity** — for every user override and every plan item, finds the corresponding code and verdicts it: HONORED / VIOLATED / NOT IMPLEMENTED.
7. **Process critique** — checks for dismissed escalations still open, contradictions that shipped, scope creep (files changed that weren't in the plan), decisions the coder was told to ask about but defaulted on instead, and hand-waved resolutions without evidence.

Three possible verdicts:

- **APPROVE** — plan honored, no scope creep, no contradictions, code matches plan, all interactions verified.
- **CONCERNS** — minor issues, recommend cleanup but shippable.
- **REJECT** — user intent violated, contradiction shipped, phantom files, or significant scope creep.

The critique is what makes `/cascade` a full loop: finalize (is the plan grounded?) → pipeline (build and review it) → critique (did the pipeline actually deliver what you asked for?).

### Every rule traces back to a real incident

The rules in this system weren't designed theoretically — each one exists because something went wrong without it. Phantom file detection exists because 5 agents fabricated test output for a file that never existed. The scope freeze exists because a plan grew to 1,900 lines over 10 hours and the reported bug was never fixed. The "severity is not yours to assign" rule exists because reviewers invented "release-gating" severity for an unobserved finding.

---

## Agents (`agents/`)

<!-- BEGIN GENERATED agents -->
19 agents. This list is built from the agent files on every commit; do not edit it by hand.

### Plan

| Agent | Role |
|-------|------|
| [`plan-creator`](agents/plan-creator.md) | Collaborates with the user to create and iteratively revise implementation plans based on reviewer feedback. Use when starting a new feature, bug fix, or refactor. |
| [`plan-reviewer`](agents/plan-reviewer.md) | First plan reviewer. Reviews implementation plans for completeness, architecture, and feasibility. Runs iteratively until plan is approved. Use after plan-creator has written or revised a plan. |
| [`plan-reviewer-2`](agents/plan-reviewer-2.md) | Second plan reviewer. Audits both the plan AND the first reviewer's feedback. Catches anything missed. Runs iteratively until plan is approved. Use after plan-reviewer has completed its review. |
| [`plan-reviewer-3`](agents/plan-reviewer-3.md) | Third plan reviewer. Final safety net — audits the plan, reviewer 1's feedback, AND reviewer 2's feedback. Focused on real-world user impact, deployment risk, and things that look correct on paper but break in production. Runs iteratively until plan is approved. |

### Build and check

| Agent | Role |
|-------|------|
| [`plan-coder`](agents/plan-coder.md) | Implements an approved plan using TDD. Also fixes code based on code-quality and test reviewer feedback in iterative rounds. Use after both plan reviewers have approved. |
| [`verification-auditor`](agents/verification-auditor.md) | Verification auditor that checks every agent's claims against the actual codebase. Runs twice — once after implementation (gate before code review) and once as final audit (gate before done). Catches phantom implementations, hallucinated files, and unverified DONE claims. |
| [`code-quality-reviewer`](agents/code-quality-reviewer.md) | First code quality reviewer. Reviews implemented code for quality, security, and correctness. Runs iteratively until code is approved. Use after plan-coder has finished implementation or fixes. |
| [`code-quality-reviewer-2`](agents/code-quality-reviewer-2.md) | Second code quality reviewer. Audits code AND the first code reviewer's feedback. Catches what was missed. Runs iteratively until code is approved. Use after code-quality-reviewer. |
| [`test-reviewer`](agents/test-reviewer.md) | First test coverage reviewer. Reviews test quality and coverage. Runs iteratively until tests are approved. Use after plan-coder has finished implementation or fixes. |
| [`test-reviewer-2`](agents/test-reviewer-2.md) | Second test coverage reviewer. Audits tests AND the first test reviewer's feedback. Catches missed coverage gaps. Runs iteratively until approved. Use after test-reviewer. |

### Lessons

| Agent | Role |
|-------|------|
| [`lesson-learner`](agents/lesson-learner.md) | Post-run learner that extracts lessons from completed pipeline, critique, and PR-review runs. Proposes 0–3 lessons with pasted dedup evidence; writes NOTHING until the user approves. |
| [`lesson-evaluator`](agents/lesson-evaluator.md) | Cross-repo reviewer for proposed lessons. Runs right after lesson-learner's PROPOSE mode. |

### Runbooks

| Agent | Role |
|-------|------|
| [`runbook-reviewer`](agents/runbook-reviewer.md) | Substantive reviewer for ops runbooks (AWS CLI sequences, deployment procedures, manual migrations). Catches command-correctness, bundled-mutations, missing flags, fragile rollbacks, data-dependent verification, host-label drift, and memory-writing in operator-executed plans. |

### Mobile app builds

| Agent | Role |
|-------|------|
| [`build-prereq-auditor`](agents/build-prereq-auditor.md) | First pre-flight auditor for EAS builds. Runs every check the EAS build server will run, locally, before a build credit is spent. |
| [`commit-state-auditor`](agents/commit-state-auditor.md) | Pre-flight auditor for EAS builds. Confirms the local git state is safe to build — right branch, no uncommitted changes that should have been included in the build, no recently-committed-but-unintended changes. Shows the user the exact commit SHA that will ship. |
| [`env-var-auditor`](agents/env-var-auditor.md) | Pre-flight auditor for EAS builds. |
| [`sentry-config-auditor`](agents/sentry-config-auditor.md) | Pre-flight auditor for EAS builds. Verifies Sentry configuration is consistent across all the places that need to agree — sentry.properties, app.config.ts plugin block, the DSN constant in App.tsx, the EAS environment SENTRY_AUTH_TOKEN, and .env.sentry-build-plugin. |
| [`build-log-analyzer`](agents/build-log-analyzer.md) | Post-failure auditor for EAS builds. |
| [`build-postmortem-updater`](agents/build-postmortem-updater.md) | Post-build agent that records what was learned. Runs after every build (success or failure). |
<!-- END GENERATED agents -->

## Skills (`skills/`)

<!-- BEGIN GENERATED skills -->
29 skills. This list is built from the skill files on every commit; do not edit it by hand.

### Build a change, start to finish

| Skill | How to run it | What it does |
|-------|---------------|--------------|
| [`/quick`](skills/quick/SKILL.md) | `/quick [path to the short plan]` | The default way to build a small change. Run in a fresh terminal on a one-page plan the planning terminal wrote. Code with tests, one review, one full test run, a pull request to staging, then the planning terminal checks the work and the builder answers. |
| [`/cascade`](skills/cascade/SKILL.md) | `/cascade [path to plan file]` | End-to-end plan-to-critique cascade. Run this AFTER you and the Plan Creator have finished drafting the plan together. Chains finalize-plan → pipeline (or pipeline-light) → critique in sequence, with automatic revision loops where needed. |
| [`/cascade-light`](skills/cascade-light/SKILL.md) | `/cascade-light [path to plan file]` | Lightweight plan-to-critique cascade. Run this AFTER you and the Plan Creator have finished drafting the plan together. Chains finalize-plan → pipeline-light → critique in sequence, with automatic revision loops where needed. |
| [`/waterfall`](skills/waterfall/SKILL.md) | `/waterfall plan-a.md plan-b.md ... \| /waterfall big-plan.md \| /waterfall <waterfall status file> (to resume)` | Run several plans one after another in ONE terminal, each as a full cascade (finalize → pipeline → critique), on one branch, with one PR at the end. |
| [`/pipeline`](skills/pipeline/SKILL.md) | `/pipeline` | Run the full plan → review → code → verify → review → verify pipeline with iterative loops. Agents review each other's work in rounds until all approve. Includes verification auditor gates to catch phantom implementations. |
| [`/pipeline-light`](skills/pipeline-light/SKILL.md) | `/pipeline-light` | The default pipeline. Same plan-creator and same verification-auditor safety gates as /pipeline, but only ONE reviewer per stage (instead of 2 or 3). Use for every plan that does not move money and does not restructure stored data. |
| [`/pipeline-audit`](skills/pipeline-audit/SKILL.md) | `/pipeline-audit` | Resume a stalled or partially completed plan. Runs a verification audit first to get ground truth, creates a new scoped plan from only the failures, then runs a clean pipeline on it. |

### Plans

| Skill | How to run it | What it does |
|-------|---------------|--------------|
| [`/plan`](skills/plan/SKILL.md) | `/plan` | Create an implementation plan using the plan-creator agent with strict verified references. Use when you want a formal plan that will go through the pipeline. |
| [`/finalize-plan`](skills/finalize-plan/SKILL.md) | `/finalize-plan [path to plan file]` | Pre-pipeline gate. Run this AFTER drafting a plan but BEFORE running /pipeline or /pipeline-light. Verifies the plan is comprehensive, every code reference has pasted grep/read evidence, no internal contradictions, no cross-repo bleed, and tests are specific. |
| [`/review-plan`](skills/review-plan/SKILL.md) | `/review-plan` | Run iterative review loops on an existing plan with the human in the loop. Reviews the plan, shows you the feedback, and you decide what to change before each next round. |
| [`/intent-check`](skills/intent-check/SKILL.md) | `/intent-check [path to plan file]` | Run in the terminal that WROTE the plan, after /cascade, /cascade-light, /waterfall or /quick has built it in another terminal. The builder starts it by itself by sending this terminal a message when it finishes; the user can also type it. |

### Code review and checking

| Skill | How to run it | What it does |
|-------|---------------|--------------|
| [`/review-code`](skills/review-code/SKILL.md) | `/review-code` | Run code quality reviewers (2) and test reviewers (2) on already-implemented code, with verification auditor gates. Use after coding a phase to get iterative reviews without re-running plan review. |
| [`/verify`](skills/verify/SKILL.md) | `/verify` | Run the verification auditor on a plan to check what was actually implemented vs what agents claimed. Use to audit a completed or partially completed plan, or before resuming work on a stalled plan. |
| [`/critique`](skills/critique/SKILL.md) | `/critique [path to plan file or branch name]` | Adversarial post-pipeline audit. Run this AFTER /pipeline (or /pipeline-light) has completed. The agent reviewing the pipeline output critiques the plan, the code, and the pipeline process itself with fresh eyes. |
| [`/pr-review`](skills/pr-review/SKILL.md) | `/pr-review [PR URL or PR number]` | Review a GitHub pull request against the current codebase. |
| [`/review`](skills/review/SKILL.md) | `/review` | Review code for issues, improvements, and best practices. |
| [`/evidence`](skills/evidence/SKILL.md) | `/evidence` | Audit the most recent cause claim in this conversation. Every "the reason is / because / it happened when" sentence must be backed by checkable evidence or rewritten as a hypothesis or "I don't know yet". |

### Runbooks

| Skill | How to run it | What it does |
|-------|---------------|--------------|
| [`/finalize-runbook`](skills/finalize-runbook/SKILL.md) | `/finalize-runbook [path to runbook file]` | Pre-execution gate for ops runbooks (AWS CLI sequences, deployment procedures, manual migrations — anything you the operator will execute manually, one command at a time, with per-command approval). |
| [`/review-runbook`](skills/review-runbook/SKILL.md) | `/review-runbook [path to runbook file]` | Substantive review of an ops runbook by the runbook-reviewer agent. Human-in-the-loop — runs ONE reviewer per round, shows you the findings, you decide what to fix before the next round. |

### Mobile app builds

| Skill | How to run it | What it does |
|-------|---------------|--------------|
| [`/build-app`](skills/build-app/SKILL.md) | `/build-app` | Build the Kindra mobile app for iOS or Android via EAS, with sequential pre-flight auditors that catch every class of failure before a build credit is spent. |

### Keeping track of work

| Skill | How to run it | What it does |
|-------|---------------|--------------|
| [`/next`](skills/next/SKILL.md) | `/next` | What should I work on now? Reads the Kinlia Work Board and names the top three things to do, in plain English, from any terminal in any repo. |
| [`/wrap`](skills/wrap/SKILL.md) | `/wrap` | Check if anything is outstanding in this terminal before closing it. |
| [`/board-sync`](skills/board-sync/SKILL.md) | `/board-sync` | Sweep every Kinlia repo and note file for unfinished work and bring the Kinlia Work Board up to date. Shows the proposed card changes and waits for a yes before writing anything. |
| [`/tldr`](skills/tldr/SKILL.md) | `/tldr` | One-sentence, plain-English summary of where things stand right now. Run /tldr whenever the conversation has become too long or technical to follow. No jargon, no code, no lists — just the situation in one sentence. |

### Other skills

| Skill | How to run it | What it does |
|-------|---------------|--------------|
| [`/explain`](skills/explain/SKILL.md) | `/explain` | Explain what code does line by line so you can understand and learn from it. |
| [`/my-dna`](skills/my-dna/SKILL.md) | `/my-dna` | Set up your personal DNA - how you like to work and communicate with Claude. |
| [`/overview`](skills/overview/SKILL.md) | `/overview` | An overview of the work done in this terminal, in plain words - what was asked for, what was done, where each piece stands now, and what is still open. Read-only; changes nothing. |
| [`/styleguide`](skills/styleguide/SKILL.md) | `/styleguide` | Generate a complete HTML/React styleguide page for your project based on your design preferences. |
| [`/terminal-color`](skills/terminal-color/SKILL.md) | `/terminal-color <color>` | Change the current macOS Terminal.app window's background color so you can visually distinguish terminals working on different repos / branches / topics. |
<!-- END GENERATED skills -->

## Installation

### Setting up on your own Mac (teammates and interns)

This repo is the **one official copy** of these tools. Never copy `skills/`, `agents/` or Claude settings into a project repo (KindraApp, kindra, kinlia-web or any other): a copy stops getting updates, and Claude can follow the old project copy instead of the current one without saying so. In November 2026 a copy was committed into KindraApp; three weeks later 27 of its 43 files were out of date.

**You need:** `git`, `jq`, `python3`, and the GitHub CLI (`brew install jq gh`, then `gh auth login`). Keep the repos you work on under `~/Sites/` (for example `~/Sites/KindraApp`); the shared coding rules are installed at `~/Sites/CLAUDE.md` and only apply to repos inside that folder.

**One-time setup**

1. On GitHub, open https://github.com/KindraGina/agents-for-dependable-coding and click **Fork**.
2. Clone your fork to exactly this folder (the tools look for it by name) and add this repo as `upstream`:
   ```bash
   git clone https://github.com/<your-username>/agents-for-dependable-coding.git ~/claude-pipeline-agents
   cd ~/claude-pipeline-agents
   git remote add upstream https://github.com/KindraGina/agents-for-dependable-coding.git
   ```
3. Run the setup script:
   ```bash
   bash ~/claude-pipeline-agents/scripts/setup.sh
   ```
   It links each skill and agent into `~/.claude/`, links the shared rules to `~/Sites/CLAUDE.md`, and takes the retired bug-question hooks out of `~/.claude/settings.json` if an earlier setup added them. Anything already in the way is moved to `~/.claude/setup-backup-<time>/`, never deleted. It is safe to run again.
4. Open a new Claude Code session and type `/` — you should see `/quick`, `/cascade`, `/wrap` and the rest.

**Getting the latest changes** — every few days, and before starting new work:
```bash
cd ~/claude-pipeline-agents
git checkout main
git pull --rebase upstream main
bash scripts/setup.sh        # picks up any skill or agent added since last time
```
Then open a new Claude Code session. (`--rebase` keeps any lessons you have not sent yet on top of the latest version.)

**Sending lessons back.** When a skill proposes a lesson and you approve it, the lesson step commits it in `~/claude-pipeline-agents` and, on a fork, pushes it to a branch named `lesson/...` on your fork. Open a pull request from that branch to `KindraGina/agents-for-dependable-coding`. The owner reviews and merges it, and everyone gets it with their next update. Tool changes never go into an app pull request.

**What setup does not cover:** `/build-app` and the build auditors expect the owner's build folders (`~/Sites/KindraApp`, `~/Sites/kindraapp-tf-build`) and EAS access, so builds stay with the owner. `/wrap`, `/next` and `/board-sync` need access to the Kinlia Work Board (GitHub project #3 in KindraConnect).

### On the owner's Mac

This repo lives at `~/claude-pipeline-agents/`, and every entry under `~/.claude/agents/` and `~/.claude/skills/` is a symlink into it, so editing a skill is editing this repo. To add a new skill:

```bash
mkdir -p ~/claude-pipeline-agents/skills/<name>      # write SKILL.md in here
ln -s ~/claude-pipeline-agents/skills/<name> ~/.claude/skills/<name>
cd ~/claude-pipeline-agents && git add skills/<name> && git commit && git push
```

(`scripts/setup.sh` does the same linking for every skill at once.)

**After cloning, turn on the commit hook once:** `git config core.hooksPath .githooks` (the setup script does this too). It rebuilds the agent and skill tables above on every commit (`scripts/build-readme.py`), so a new skill appears in this README without anyone remembering to add it.

## Key Design Decisions

- **Reviewers run sequentially, not in parallel.** Reviewer 2 reads reviewer 1's output — this catches more issues.
- **Verification auditor runs twice** — post-implementation gate and final audit. Agents can't claim "done" without proof.
- **Single-repo plans only.** Cross-repo dependencies are listed as informational, never acted on.
- **Browser testing required.** Web changes need Playwright. Mobile changes need Maestro. No "verified" claims without runtime evidence.
- **Agents must show evidence.** Test reviewers paste raw terminal output. Code reviewers run actual builds. No summaries accepted as proof.
- **Edit over Write for existing files.** The plan-coder must use the Edit tool (targeted replacement) instead of Write (full overwrite) when modifying existing files. Write destroys git's diff context, making PRs show entire files as deleted+added even when most content is unchanged.
- **The agent and skill tables in this README are generated, not typed.** They are rebuilt from the files on every commit. The hand-typed list went three months without an update and was missing 13 skills.
