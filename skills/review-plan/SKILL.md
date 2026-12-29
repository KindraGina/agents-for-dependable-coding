---
description: Run iterative review loops on an existing plan with the human in the loop. Reviews the plan, shows you the feedback, and you decide what to change before each next round.
---

# Review Existing Plan (Human in the Loop)

Run iterative agent reviews on a plan you've already written. You stay in control — you see every round of feedback and decide what to do with it.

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
/review-plan [path to plan file]
```

If no path is provided, list the files in `docs/plans/` and ask the user which plan to review.

## CRITICAL RULES — READ BEFORE DOING ANYTHING

**YOU ARE AN ORCHESTRATOR ONLY.** You MUST delegate ALL review work to agents using the Agent tool. You NEVER:
- Read the plan yourself and give your own review
- Analyze the plan or code yourself
- Fix the plan or code yourself — ALWAYS delegate to plan-creator or plan-coder agent
- Skip the review agents
- Proceed without the user's explicit input

**EVERY review MUST use the Agent tool.** If you catch yourself reviewing instead of launching an agent, STOP and launch the agent instead.

**HOW TO LAUNCH AGENTS:** Use the Agent tool with a prompt that tells the agent what to do and which files to read. Example:

```
Agent tool call:
  description: "Plan reviewer round 1"
  prompt: "You are the plan-reviewer agent. Review the plan at [path]. Write your review to [path]-review-1-r1.md."
```

## Step 1: Confirm the Plan

Launch a quick Agent to read and summarize the plan (3-5 bullet points) so the user can confirm it's the right file. Use the Agent tool:
- Prompt: "Read the plan at [path] and provide a 3-5 bullet point summary of what it covers. Do not review it, just summarize."

Show the summary to the user and ask: "Is this the right plan? Ready to start reviews?"

## Step 2: Plan Review Loop

**IMPORTANT: All 3 reviewers MUST run SEQUENTIALLY, NEVER in parallel.** Each reviewer depends on the previous reviewers' output.

**Each round (N = 1, 2, 3, ...):**

**Step A:** Launch `plan-reviewer` agent. **WAIT for it to fully complete before Step B.**
- Prompt: "You are the plan-reviewer agent. This is review round [N]. Review the plan at [plan-path]. Write your review to [plan-path-without-ext]-review-1-r[N].md. If round 2+, also read your previous reviews and check if prior issues were addressed. Follow your instructions in .claude/agents/plan-reviewer.md."

**Step B (ONLY after Step A complete):** Launch `plan-reviewer-2` agent. **WAIT for it to fully complete before Step C.**
- Prompt: "You are the plan-reviewer-2 agent. This is review round [N]. Review the plan at [plan-path] AND reviewer 1's feedback at [review-1-rN-path]. Write your review to [plan-path-without-ext]-review-2-r[N].md. If round 2+, also read your previous reviews. Follow your instructions in .claude/agents/plan-reviewer-2.md."

**Step C (ONLY after Step B complete):** Launch `plan-reviewer-3` agent.
- Prompt: "You are the plan-reviewer-3 agent. This is review round [N]. Review the plan at [plan-path], reviewer 1's feedback at [review-1-rN-path], AND reviewer 2's feedback at [review-2-rN-path]. Write your review to [plan-path-without-ext]-review-3-r[N].md. If round 2+, also read your previous reviews. Follow your instructions in .claude/agents/plan-reviewer-3.md."

**Step D:** Read ONLY the verdicts and issue lists from all three review files. Show the user a clear summary:
- Reviewer 1 verdict: APPROVE or NEEDS CHANGES
- Reviewer 2 verdict: APPROVE or NEEDS CHANGES
- Reviewer 3 verdict: APPROVE or NEEDS CHANGES
- All critical issues (numbered)
- All important issues (numbered)
- Any disagreements between reviewers
- Minor issues (briefly)

**Step E:** Ask the user what to do:
> "Which issues do you want to address? You can:
> a) Update the plan yourself and tell me when to run the next review round
> b) Tell me which issues to address and I'll use the plan-creator agent to revise
> c) Dismiss specific issues (tell me which numbers and why)
> d) Approve the plan as-is and move to implementation
> e) Stop here"

**Step F:** WAIT for the user's response. Do NOT proceed without their input.

**Step G:**
- If **(a)**: Wait for user to say they're done, then start next round with ALL THREE reviewers again.
- If **(b)**: Launch `plan-creator` agent to revise (NEVER fix the plan yourself). Show what changed. Start next round with ALL THREE reviewers.
- If **(c)**: Note dismissals. Start next round with ALL THREE reviewers.
- If **(d)**: Move to Step 3.
- If **(e)**: Stop. List all review files created.

**After any revision, ALL THREE reviewers must run again in the next round, even if some approved in the previous round.** The revision may have introduced new issues.

**Repeat until user says to stop or move forward.**

## Step 3: Implementation (only if user requests it)

Ask the user: "Do you want to proceed to implementation?"

If yes, launch the `plan-coder` agent using the Agent tool:
- Prompt: "You are the plan-coder agent. Implement the approved plan at [plan-path]. Read all review files. Follow TDD. Follow your instructions in .claude/agents/plan-coder.md."

Show summary of what was built. Ask if they want to proceed to code reviews.

## Step 4: Code Quality Review Loop (human in the loop)

**This loop repeats until BOTH code reviewers APPROVE in the same round, or user chooses to stop/approve manually.**

**Each round (N = 1, 2, 3, ...) — SEQUENTIAL, reviewer 1 first, wait, then reviewer 2:**
1. Launch `code-quality-reviewer` agent → writes `-code-review-1-r[N].md`. **WAIT for completion.**
2. THEN launch `code-quality-reviewer-2` agent → writes `-code-review-2-r[N].md`
3. Show user numbered issues and verdicts.
4. Ask: (a) fix yourself / (b) agent fixes / (c) dismiss / (d) approve / (e) stop
5. WAIT for user input.
6. If user chose (a) or (b) or (c): after fixes are made, **GO BACK TO step 1 with N incremented. Run BOTH reviewers again, even if one approved last round.** Do NOT move to Step 5 until both reviewers APPROVE in the same round or user explicitly approves/stops.

## Step 5: Test Coverage Review Loop (human in the loop)

**YOU MUST RUN THIS PHASE.** Do not skip test reviews. **This loop repeats until BOTH test reviewers APPROVE in the same round, or user chooses to stop/approve manually.**

**Each round (N = 1, 2, 3, ...) — SEQUENTIAL, reviewer 1 first, wait, then reviewer 2:**
1. Launch `test-reviewer` agent → writes `-test-review-1-r[N].md`. **WAIT for completion.**
2. THEN launch `test-reviewer-2` agent → writes `-test-review-2-r[N].md`
3. Show user numbered issues and verdicts.
4. Ask: (a) fix yourself / (b) agent fixes / (c) dismiss / (d) approve / (e) stop
5. WAIT for user input.
6. If user chose (a) or (b) or (c): after fixes are made, **GO BACK TO step 1 with N incremented. Run BOTH reviewers again, even if one approved last round.** Do NOT move to Step 6 until both reviewers APPROVE in the same round or user explicitly approves/stops.

## Step 6: Done

Show final summary:
- Total rounds per phase
- Key issues caught and resolved
- All review files created
- Ask if user wants to commit

## Important Rules

- **USE THE AGENT TOOL FOR EVERY REVIEW.** Never review the plan or code yourself. Never fix anything yourself — delegate to plan-creator or plan-coder.
- **ALL REVIEWERS MUST RUN SEQUENTIALLY.** Reviewer 1 → wait → Reviewer 2 → wait → Reviewer 3. NEVER in parallel.
- **ALL reviewers must APPROVE in the SAME ROUND.** If one approved last round but the plan was revised, they must review again. No skipping reviewers because they approved a previous version.
- **ALWAYS WAIT for user input between rounds.** This is human-in-the-loop.
- **NEVER SKIP THE TEST REVIEW PHASE.** All steps must run.
- Show issues clearly — numbered, with severity — so the user can reference them by number.
- Highlight disagreements between reviewers so the user can weigh in.
- The user can dismiss reviewer feedback — they know their codebase best.
- Never proceed to implementation without explicit user approval.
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
