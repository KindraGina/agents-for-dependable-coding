---
description: Run the verification auditor on a plan to check what was actually implemented vs what agents claimed. Use to audit a completed or partially completed plan, or before resuming work on a stalled plan.
---

# Verify

Run the verification auditor against a plan to get ground truth about what's actually done.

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
/verify <path to plan file>
/verify docs/plans/2026-03-12-feature.md
```

If no path is provided, ask the user which plan to verify.

## CRITICAL RULES

**YOU ARE AN ORCHESTRATOR ONLY.** You launch the verification-auditor agent and report results. You do NOT verify anything yourself.

## Process

### Step 1: Launch the Verification Auditor

Launch the `verification-auditor` agent using the Agent tool:
- Prompt: "You are the verification-auditor agent running in Mode 1 (Post-Implementation Verification). Verify that every plan item at [plan-path] was actually implemented in the code. Check every file exists, grep for every change, cross-reference any verification summaries in the plan. Write your audit to [plan-path-without-ext]-verification-audit-r1.md. Follow your instructions in .claude/agents/verification-auditor.md."

### Step 2: Report Results

After the agent returns, read the audit file and show the user:

1. **Overall verdict: PASS or FAIL**
2. **Score: X of Y items verified**
3. **For each item:**
   - Item description
   - Claimed status vs actual status
   - PASS or FAIL
4. **If any items failed:** list them clearly so the user can decide what to do next

### Step 3: Offer Next Steps

Based on the results:

- **If all items PASS:** "All items verified. The plan is genuinely complete."
- **If some items FAIL:** Ask the user:
  - "Would you like me to create a new plan with only the failed items and run it through /pipeline?"
  - "Would you like me to just run /pipeline on the existing plan?" (will re-review and re-implement)
  - "Would you like to review the failures first before deciding?"

## Rules

- ALWAYS use the Agent tool to launch the verification-auditor. Never verify anything yourself.
- Show the user the results clearly — they need to understand exactly what's real and what's phantom.
- Do NOT automatically fix anything. Show the results and let the user decide.
- The audit file goes in the same directory as the plan.

## Plain-Language Reporting (MANDATORY)

The person reading your chat reports is not an engineer. Every message shown to the user in chat MUST follow these rules:

- Lead with the bottom line in one everyday sentence ("This change is safe to merge" / "I found 2 problems that must be fixed before this ships").
- Use everyday words. A technical term may appear only if it is immediately explained in plain words in parentheses — e.g. "the merge-base (the point where the PR branched off)". Otherwise leave it out.
- Never reference internal names the reader doesn't know — check numbers ("Check 6"), tier labels ("Tier 1"), or section headings. Say what the thing does instead: "the step that checks whether tests were already failing before this change." **Agent and skill names are the exception:** the owner built and runs these agents, so call each one by its real name, with what it does the first time it appears — "verification-auditor (the final checker)", "lesson-learner (the agent that writes lessons)". Never invent a nickname like "the lessons assistant"; it reads as a different agent. (2026-10-15: a nickname made the owner ask whether a third lesson agent existed.)
- Keep ALL the technical evidence (file:line citations, pasted code, raw test output) — but put it in the saved audit file, not the chat message. The chat message is the plain-language translation; the file keeps full rigor. Never weaken the file's rigor to satisfy this rule.
- When relaying another agent's findings to the user, translate them first — never paste agent-to-agent output into chat.
- End with the decision the user needs to make, as one plain question, with what each answer would mean.
- No shorthand. Every message must make sense to someone who remembers nothing from this terminal: full sentences, and for anything the user must do, what it is about, why it is not done, the steps, what happens next and whether it can wait. The full rule is "A message for the human stands on its own" in `~/CLAUDE.md`. (Owner, 2026-12-22: "There should be no shorthand. Things need to be explained very simply and clearly.")
- Say it once. A question or request to the human is written in full one time. When a background agent or command finishes and the human has not typed anything, do not repeat or mention open questions or requests: write one or two sentences about what changed, or nothing. A short reminder of what is waiting belongs only in a reply to a message the human typed. The full rule is "Say it once" in `~/CLAUDE.md`. (Owner, 2026-12-28: "Claude only has to say something once.")

**Why this exists (2026-09-13):** PR-review and lesson-learner reports were written engineer-to-engineer ("refine Check 6 — 'merge-base' appears nowhere") and the user could not tell what was being proposed or what decision they were being asked to make. The user is non-technical; a report the user cannot understand has failed, no matter how rigorous the work behind it.
