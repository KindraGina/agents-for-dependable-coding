---
description: Create an implementation plan using the plan-creator agent with strict verified references. Use when you want a formal plan that will go through the pipeline.
---

# Create Plan

Launch the plan-creator agent to write a formal implementation plan with verified references.

## Usage

```
/plan [description of what to build or fix]
```

## What This Does

Launches the `plan-creator` agent as a subprocess with its full ruleset:
- Reads the actual codebase before writing any code snippets
- Verifies every function signature, return type, field name, and association
- Produces a `## Verified References` section with file:line evidence
- Single-repo only — flags cross-repo dependencies separately
- Writes to `docs/plans/YYYY-MM-DD-[feature-name].md`

## Your First Action

**Run `pwd` and `git branch --show-current`.** Show the user:
- "Working directory: [pwd output]"
- "Branch: [branch-name]"

Then launch the agent.

## Launch the Agent

Use the Agent tool to launch the `plan-creator` agent:
- Prompt: "You are the plan-creator agent. Create an implementation plan for: [user's description]. Write the plan to docs/plans/YYYY-MM-DD-[feature-name].md. Follow your instructions in .claude/agents/plan-creator.md."

## After the Agent Returns

1. Read the plan file the agent created.
2. **Run one finalize check before calling the plan ready.** Launch one fresh agent to run `/finalize-plan [plan path]`. This is the rule "A plan is checked before it is handed over" in `~/CLAUDE.md` (owner approved 2026-12-23), and asking for the plan is the permission for this one check.
   - **NEEDS WORK:** tell the user in plain words what the check found, launch the `plan-creator` again with the findings, and check again. Ask the user about any finding that needs their decision now, while they are here. Every message until the verdict is READY starts "The plan is not ready yet:" and says what is still missing.
   - **READY:** go on to step 3.
   - If the user later changes or adds a decision that changes what gets built, the `plan-creator` revises the plan and this check runs again before you hand anything over.
3. Show the user:
   - Plan file path
   - The `## Summary` section
   - The `## Verified References` section (so the user can see what was verified)
   - Number of files to change
   - Whether tests are included
   - That one finalize check passed, and in which round
4. Say what you recommend next, in one sentence, and give the one line to paste into a fresh terminal (`/cascade <absolute plan path>`, `/cascade-light <absolute plan path>`, or `/quick ...` for a small change that moves no money). Do not start that run from this terminal.

**Why (2026-12-22, kindra membership-one-subscription):** a planning terminal wrote a plan itself after seven minutes of reading and called it ready. The cascade's first finalize check found 11 mistakes that changed what would be built, and the run spent five and a half hours on the plan before any code was written.

## Plain-Language Reporting (MANDATORY)

The person reading your chat reports is not an engineer. Every message shown to the user in chat MUST follow these rules:

- Lead with the bottom line in one everyday sentence ("This change is safe to merge" / "I found 2 problems that must be fixed before this ships").
- Use everyday words. A technical term may appear only if it is immediately explained in plain words in parentheses — e.g. "the merge-base (the point where the PR branched off)". Otherwise leave it out.
- Never reference internal names the reader doesn't know — check numbers ("Check 6"), tier labels ("Tier 1"), or section headings. Say what the thing does instead: "the step that checks whether tests were already failing before this change." **Agent and skill names are the exception:** the owner built and runs these agents, so call each one by its real name, with what it does the first time it appears — "verification-auditor (the final checker)", "lesson-learner (the agent that writes lessons)". Never invent a nickname like "the lessons assistant"; it reads as a different agent. (2026-10-15: a nickname made the owner ask whether a third lesson agent existed.)
- Keep ALL the technical evidence (file:line citations, pasted code, raw test output) — but put it in the saved plan file, not the chat message. The chat message is the plain-language translation; the file keeps full rigor. Never weaken the file's rigor to satisfy this rule.
- When relaying another agent's findings to the user, translate them first — never paste agent-to-agent output into chat.
- End with the decision the user needs to make, as one plain question, with what each answer would mean.
- No shorthand. Every message must make sense to someone who remembers nothing from this terminal: full sentences, and for anything the user must do, what it is about, why it is not done, the steps, what happens next and whether it can wait. The full rule is "A message for the human stands on its own" in `~/CLAUDE.md`. (Owner, 2026-12-22: "There should be no shorthand. Things need to be explained very simply and clearly.")

**Why this exists (2026-09-13):** PR-review and lesson-learner reports were written engineer-to-engineer ("refine Check 6 — 'merge-base' appears nowhere") and the user could not tell what was being proposed or what decision they were being asked to make. The user is non-technical; a report the user cannot understand has failed, no matter how rigorous the work behind it.
