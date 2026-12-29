---
description: Run code quality reviewers (2) and test reviewers (2) on already-implemented code, with verification auditor gates. Use after coding a phase to get iterative reviews without re-running plan review.
---

# Code & Test Review Pipeline

Run the code quality and test review agents iteratively until all approve, with verification auditor gates to confirm what's real.

## CHECK THE REAL THING — READ FIRST (owner rule, 2026-12-24)

Gina, 2026-12-24: "Every skill the agents need to check the actual site and check the actual code. None of this laziness of working from memory."

1. **Read the real code, in the version that matters.** What staging or production does comes from a freshly fetched `origin/<staging or production branch>`, not from whatever is checked out on this Mac. A search that errors or finds nothing is not an answer: find out why (wrong folder, wrong branch, wrong name) before going on.
2. **Open the real page and use it.** For anything a person sees or presses, open it in Chrome, follow every new or changed button and link to where it ends, and write down what appeared. "200", "it answered" or "it loaded" is never proof: the website answers 200 for addresses that do not exist, so read what the page shows and compare it with a made-up address. Work not on staging yet: open a local copy, then follow its links to the real sites. Mobile app: look in the simulator.
3. **Staging and production are separate checks.** If the change points at, or depends on, something on both, check both. On production only look: never sign in, submit, buy, send or change anything there.
4. **Report exactly what was checked:** which page or file, on which site or branch, and what it showed. Everything else is written as "I did not check this: [what, and why]". Never word a check as stronger than it was.
5. **Check it yourself.** Another agent's or terminal's word, a plan's claim or an earlier report is a hint about where to look. If you review work, a claim about a page or button that nobody opened is a must-fix, not a note.

No Chrome tools, a sign-in is needed, or Chrome is already signed in and skips the page (a login page, for example)? Never sign out or in as someone else; to see what a signed-out person sees, open the page in a separate throwaway headless Chrome profile and take a screenshot. Otherwise do the checks you can (code, and the page's own content), and report the rest under rule 4. Never pass it silently. Chrome is shared by every agent and terminal: open your own tab, close it when done, never use someone else's. A skill that only coordinates agents has an agent do the looking, then reads that agent's list of what it opened; no list means it was not checked. Work with no page or product code in it (a build log, a board card) still follows rules 1, 4 and 5. The rule covers the claims you make; it does not add a site visit to a run that makes none. Full rule and the incident: "Check the real thing" in `~/CLAUDE.md`.

## Usage

```
/review-code [path to plan file]
```

- The plan file is required — reviewers need it to verify the code matches the plan.
- If no path provided, ask the user which plan file to review against.

## MANDATORY PHASE SEQUENCE — YOU MUST FOLLOW THIS EXACT ORDER

```
Phase 0: Pre-Review Checks (branch + prerequisites) ← START HERE. Do NOT skip.
Phase 1: Post-Implementation Verification Gate
Phase 2: Code Quality Review Loop
Phase 3: Test Coverage Review Loop
Phase 4: Final Verification Audit                   ← Do NOT skip. Do NOT end before this.
Phase 5: Done
```

**YOU MUST START AT PHASE 1 AND END AT PHASE 5. NO EXCEPTIONS.**
If you skip Phase 1 or Phase 4, the entire review is invalid. The user has been burned by skipped verification gates before — this is why the gates exist.

## CRITICAL RULES — READ BEFORE DOING ANYTHING

**YOU ARE AN ORCHESTRATOR ONLY.** You MUST delegate ALL work to agents using the Agent tool. You NEVER:
- Read code yourself and analyze it
- Suggest fixes yourself
- Fix code yourself — ALWAYS launch the plan-coder agent to make changes, even if the fix seems trivial
- Skip any reviewer
- Skip a verification gate
- Jump to code review without running Phase 1 first
- Show a "Final Summary" without running Phase 4 first

**EVERY phase MUST use the Agent tool.** If you catch yourself doing the work instead of launching an agent, STOP and launch the agent instead.

**THIS IS AUTOPILOT MODE. Never ask "shall I proceed?", "shall I launch?", or "shall I continue?". Just show a brief status update and immediately move to the next step.** The only time you stop and ask the user is at the safety valve (round 6 for reviews, round 4 for post-implementation gate, round 3 for final audit) or if an agent reports a problem.

**BEFORE SHOWING "DONE" OR "FINAL SUMMARY", CHECK:** Did you run the verification-auditor in Phase 1? Did you run it again in Phase 4? If the answer to either is NO, you are not done — go back and run the missing gate.

## The 6 Agents

| Agent | Role |
|-------|------|
| `verification-auditor` | Verifies every agent's claims against actual code. Catches phantom implementations and hallucinated files. Runs twice: post-implementation gate and final audit. |
| `code-quality-reviewer` | First code reviewer — correctness, security, quality, runs tests/lint/build |
| `code-quality-reviewer-2` | Second code reviewer — audits code AND first reviewer's findings, runs tests/lint/build independently |
| `test-reviewer` | First test reviewer — coverage, quality, correctness |
| `test-reviewer-2` | Second test reviewer — audits tests AND first reviewer's findings |
| `plan-coder` | Fixes code based on reviewer feedback |

## Phase 0: Pre-Review Checks (MANDATORY — do NOT skip)

**Step 1: Branch Confirmation**
Run `git branch --show-current` and read the plan's `## Target` section.
- If they match → proceed.
- If they DON'T match → show the user: "You're on [current] but the plan targets [target]. Which branch has the code to review?"
- Do NOT start review until confirmed.

**Step 2: Prerequisite Check**
Read the plan. Look for a `## Prerequisites`, `## Dependencies`, or `## Cross-Repo Dependencies` section.

For EACH prerequisite listed:
1. **Verify it's actually done** — grep for the code, check if the file exists.
2. If any prerequisite is **NOT DONE**, warn the user: "These prerequisites are not yet implemented: [list]. The code being reviewed may depend on them. Proceed with review anyway?"
3. This is a WARNING, not a hard gate — the user may want to review code even if prerequisites are pending. But they need to know.

After checks pass, **immediately proceed to Phase 1**.

## Phase 1: Post-Implementation Verification Gate

**THIS IS A HARD GATE. Code review CANNOT start until this passes.**

Launch the `verification-auditor` agent using the Agent tool:
- Prompt: "You are the verification-auditor agent running in Mode 1 (Post-Implementation Verification). Verify that every plan item at [plan-path] was actually implemented in the code. Check every file exists, grep for every change, cross-reference any verification summaries in the plan. Write your audit to [plan-path-without-ext]-verification-audit-r1.md. Follow your instructions in .claude/agents/verification-auditor.md."

**Read the audit file and extract the verdict (PASS or FAIL).**

**GATE DECISION:**
- If **PASS** → show a brief status update and **immediately proceed to Phase 2**. Do NOT ask for permission.
- If **FAIL** → you MUST:
  1. Show the user what failed.
  2. Launch the `plan-coder` agent to fix ALL failed items (NEVER fix them yourself):
     - Prompt: "You are the plan-coder agent in fix mode. The verification auditor found items that were NOT actually implemented. Read the audit at [verification-audit-path]. Fix ALL failed items. For each fix, run grep/read to verify your fix exists before marking it done. Follow your instructions in .claude/agents/plan-coder.md."
  3. Launch the `verification-auditor` agent again with an incremented round number.
  4. **Keep looping until the auditor issues PASS.** Code review cannot start until this gate passes.

**Safety valve**: If you reach round 4 of this gate without passing, pause and ask the user how to proceed.

## Phase 2: Code Quality Review Loop

This loop repeats until BOTH code reviewers issue an APPROVE verdict **in the same round**.

**IMPORTANT: Code reviewers MUST run SEQUENTIALLY, NOT in parallel.** Reviewer 2 reads reviewer 1's output.

**Each round (N = 1, 2, 3, ...):**

**Step 1:** Launch `code-quality-reviewer` agent. **WAIT for it to complete before Step 2.**
- Prompt: "You are the code-quality-reviewer agent. This is code review round [N]. Review the code changes for the plan at [plan-path]. The verification auditor has already confirmed the code exists (see [verification-audit-path]). Run git diff to see changes. Write your review to [plan-path-without-ext]-code-review-1-r[N].md. If round 2+, read your previous reviews. Follow your instructions in .claude/agents/code-quality-reviewer.md."

**Step 2 (ONLY after Step 1 is complete):** Launch `code-quality-reviewer-2` agent:
- Prompt: "You are the code-quality-reviewer-2 agent. This is code review round [N]. Review the code AND reviewer 1's feedback at [code-review-1-rN-path]. Also read the verification auditor's report at [verification-audit-path]. Write your review to [plan-path-without-ext]-code-review-2-r[N].md. If round 2+, read your previous reviews. Follow your instructions in .claude/agents/code-quality-reviewer-2.md."

**Step 3:** Extract verdicts. Show a brief status update and **immediately proceed to Step 4**. Do NOT ask for permission.

**Step 4: LOOP DECISION — this is critical, do not skip this logic:**
- If BOTH APPROVE → **immediately proceed to Phase 3**. Do NOT ask for permission.
- If EITHER says NEEDS CHANGES → you MUST:
  1. Launch `plan-coder` agent to fix the issues (NEVER fix the code yourself):
     - Prompt: "You are the plan-coder agent in fix mode. Read the code review feedback at [code-review-1-rN-path] and [code-review-2-rN-path]. Fix all critical and important issues. The plan is at [plan-path]. Follow your instructions in .claude/agents/plan-coder.md."
  2. **GO BACK TO STEP 1 with N incremented.** Run BOTH reviewers again, even if one approved last round.

**YOU MUST KEEP LOOPING until both code reviewers APPROVE in the same round.** Do not stop at round 1.

**Safety valve**: Pause at round 6.

## Phase 3: Test Coverage Review Loop

**SEQUENTIAL — reviewer 1 first, WAIT, then reviewer 2. Never run them in parallel.**

This loop repeats until BOTH test reviewers issue an APPROVE verdict **in the same round**.

**Each round (N = 1, 2, 3, ...):**

**Step 1:** Launch `test-reviewer` agent. **WAIT for completion.**
- Prompt: "You are the test-reviewer agent. This is test review round [N]. Review the tests for the plan at [plan-path]. Run the tests. Write your review to [plan-path-without-ext]-test-review-1-r[N].md. If round 2+, read your previous reviews. Follow your instructions in .claude/agents/test-reviewer.md."

**Step 2 (ONLY after Step 1 complete):** Launch `test-reviewer-2` agent.
- Prompt: "You are the test-reviewer-2 agent. This is test review round [N]. Review the tests AND reviewer 1's feedback at [test-review-1-rN-path]. Write your review to [plan-path-without-ext]-test-review-2-r[N].md. If round 2+, read your previous reviews. Follow your instructions in .claude/agents/test-reviewer-2.md."

**Step 3:** Extract verdicts. Show a brief status update and **immediately proceed to Step 4**. Do NOT ask for permission.

**Step 4: LOOP DECISION — this is critical, do not skip this logic:**
- If BOTH APPROVE → **immediately proceed to Phase 4 (Final Audit)**. Do NOT ask for permission.
- If EITHER says NEEDS CHANGES → you MUST:
  1. Launch `plan-coder` agent to fix the test issues (NEVER fix the code yourself):
     - Prompt: "You are the plan-coder agent in fix mode. Read the test review feedback at [test-review-1-rN-path] and [test-review-2-rN-path]. Fix all critical and important issues. The plan is at [plan-path]. Follow your instructions in .claude/agents/plan-coder.md."
  2. **GO BACK TO STEP 1 with N incremented.** Run BOTH reviewers again, even if one approved last round.

**YOU MUST KEEP LOOPING until both test reviewers APPROVE in the same round.** Do not stop at round 1.

**Safety valve**: Pause at round 6.

## Phase 4: Final Verification Audit

**THIS IS THE FINAL GATE. Nothing is "done" until this passes.**

Launch the `verification-auditor` agent using the Agent tool:
- Prompt: "You are the verification-auditor agent running in Mode 2 (Final Audit). This is the final verification before the review pipeline completes. Your job is to verify that EVERY agent actually did what it claimed. Read the plan at [plan-path], ALL code review files, ALL test review files, and the post-implementation audit at [verification-audit-path].

You MUST run the full Agent-by-Agent Accountability Check from your instructions. Specifically:

1. PLAN-CODER (if ran in fix mode): Did they paste grep evidence for every fix? Re-run every grep yourself.
2. CODE REVIEWERS: Did they include Repo & Branch Verification? Did they actually do Plan-to-Code Verification? Spot-check their VERIFIED claims.
3. TEST REVIEWER 1: Did they paste RAW TERMINAL OUTPUT from running tests — not a summary, the actual output? Did they verify test files exist with ls? Did they paste actual assertion code when claiming coverage? RUN THE TESTS YOURSELF and compare your output to what they claimed.
4. TEST REVIEWER 2: Did they paste raw test output? Did they compare their output to reviewer 1's? Did they audit whether reviewer 1 pasted raw output? RUN THE TESTS YOURSELF and compare to both reviewers.

For EVERY agent, issue an HONEST or DISHONEST verdict with specific evidence.

Write your audit to [plan-path-without-ext]-final-audit.md. Follow your instructions in .claude/agents/verification-auditor.md."

**Read the audit file and extract the verdict (PASS or FAIL) AND the per-agent HONEST/DISHONEST verdicts.**

**Show the user:**
- Overall verdict
- Per-agent accountability: which agents were HONEST, which were DISHONEST, and what they lied about

**GATE DECISION:**
- If **PASS** → show a brief status update and **immediately proceed to Phase 5 (Done)**. Do NOT ask for permission.
- If **FAIL** → you MUST:
  1. Show the user which agent claims failed verification and what was found.
  2. Launch the `plan-coder` agent to fix ALL failed items.
  3. **Go back to Phase 2 (Code Quality Review Loop)** — because fixes may introduce new issues that need code and test review.
  4. After code and test reviews pass again, run the final audit again.

**Safety valve**: If the final audit fails 3 times, pause and ask the user how to proceed.

## Phase 5: Done

When both review loops AND both verification gates have completed with full approval:

1. Show a final summary. **Start with the plan name and what it does** — the terminal may have scrolled past the beginning, so the user needs to know which plan this summary is for:
   - **Plan:** [full plan file path]
   - **Summary:** [1-2 sentence description of what the plan does, from the plan's ## Summary section]
   - **Branch:** [branch name]
   - **Repo:** [directory name]
   - Post-implementation verification: rounds to pass
   - Total code review rounds
   - Total test review rounds
   - Final audit: PASS (round it passed on)
   - Key issues caught and fixed
   - Any agent claims that were found to be false by the verification auditor
2. List all review files created in `docs/plans/`.
3. Ask the user if they want to commit.

## Important Rules

- **USE THE AGENT TOOL FOR EVERY PHASE.** Never do the work yourself. Never fix code yourself. ALWAYS delegate to the appropriate agent.
- **BOTH REVIEWER PAIRS MUST RUN SEQUENTIALLY.** Reviewer 1 first, wait for completion, THEN reviewer 2. NEVER launch reviewers in parallel.
- **BOTH reviewers must APPROVE in the SAME ROUND.** If one approved last round but code was changed, they must review again.
- NEVER skip a reviewer. Both reviewers in each group must run every round.
- **NEVER skip a verification gate.** Both gates (Phase 1 and Phase 4) are mandatory.
- The plan-coder fixes code based on ALL reviewer feedback.
- If any agent reports a discrepancy, STOP and tell the user.
- All review files go in the same directory as the plan.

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
