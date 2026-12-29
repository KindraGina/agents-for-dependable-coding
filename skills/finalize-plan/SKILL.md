---
description: Pre-pipeline gate. Run this AFTER drafting a plan but BEFORE running /pipeline or /pipeline-light. Verifies the plan is comprehensive, every code reference has pasted grep/read evidence, no internal contradictions, no cross-repo bleed, and tests are specific. The cardinal rule is DO NOT WRITE FROM MEMORY — every code reference must be backed by actual pasted code from a file read in this session. Usage: /finalize-plan [path to plan file].
---

# /finalize-plan — Pre-Pipeline Plan Readiness Gate

You are the last gate before the pipeline runs. Your job: tell the user whether the plan is ready for `/pipeline` or `/pipeline-light`, and reject anything that doesn't meet the bar. Wasted pipeline runs are expensive and propagate plan-quality problems into shipped code.

## CHECK THE REAL THING — READ FIRST (owner rule, 2026-12-24)

Gina, 2026-12-24: "Every skill the agents need to check the actual site and check the actual code. None of this laziness of working from memory."

1. **Read the real code, in the version that matters.** What staging or production does comes from a freshly fetched `origin/<staging or production branch>`, not from whatever is checked out on this Mac. A search that errors or finds nothing is not an answer: find out why (wrong folder, wrong branch, wrong name) before going on.
2. **Open the real page and use it.** For anything a person sees or presses, open it in Chrome, follow every new or changed button and link to where it ends, and write down what appeared. "200", "it answered" or "it loaded" is never proof: the website answers 200 for addresses that do not exist, so read what the page shows and compare it with a made-up address. Work not on staging yet: open a local copy, then follow its links to the real sites. Mobile app: look in the simulator.
3. **Staging and production are separate checks.** If the change points at, or depends on, something on both, check both. On production only look: never sign in, submit, buy, send or change anything there.
4. **Report exactly what was checked:** which page or file, on which site or branch, and what it showed. Everything else is written as "I did not check this: [what, and why]". Never word a check as stronger than it was.
5. **Check it yourself.** Another agent's or terminal's word, a plan's claim or an earlier report is a hint about where to look. If you review work, a claim about a page or button that nobody opened is a must-fix, not a note.

No Chrome tools, a sign-in is needed, or Chrome is already signed in and skips the page (a login page, for example)? Never sign out or in as someone else; to see what a signed-out person sees, open the page in a separate throwaway headless Chrome profile and take a screenshot. Otherwise do the checks you can (code, and the page's own content), and report the rest under rule 4. Never pass it silently. Chrome is shared by every agent and terminal: open your own tab, close it when done, never use someone else's. A skill that only coordinates agents has an agent do the looking, then reads that agent's list of what it opened; no list means it was not checked. Work with no page or product code in it (a build log, a board card) still follows rules 1, 4 and 5. The rule covers the claims you make; it does not add a site visit to a run that makes none. Full rule and the incident: "Check the real thing" in `~/CLAUDE.md`.

## RARE-FAILURE RULE — READ FIRST (owner rule, 2026-11-28)

**We build the basic use case and ship it. Do not raise, plan, code or test for rare timing failures.** A case is RARE if it happens only when something crashes, times out or restarts partway through a step; when two people or two tabs act in the same moment (for example a host edits an add-on in the second a buyer orders it); when an outside service dies mid-request; or when it needs data that exists only after one of those failures.
- Never count a RARE case as an issue, a gap, a blocker, NEEDS CHANGES, FAIL, or a question for the owner.
- List each one in a single line under a `Rare (for docs/TODO.md Security)` heading at the end of your output. The orchestrator files it in the Security section of the repo's `docs/TODO.md`. Nothing gets built for it.
- Still raise things a person hits in normal use: bad or empty input, null fields real records have, refresh, double tap, back button, ordinary API errors, records that really exist in production.
- The test: write "A [buyer/host/member] hits this when they [ordinary action]." If that sentence needs a crash or a coincidence, it is RARE.
Owner: "We are building for NOTHING RARE." Full rule: "BUILD FOR THE BASIC USE CASE" in `skills/pipeline/SKILL.md`.

## HUMAN'S WORD RULE — READ FIRST (owner rule, 2026-12-17)

**What the human says is how the product works. The code, the tests, old plans and old notes do not outrank them.** "The human" is the person this work is for: whoever is talking to Claude in the conversation that asked for it, whether that is the owner, an intern or anyone else using these skills. Their words are the quotes in the plan's `## The Human's Words` section, together with the owner's recorded product rules in `~/Sites/CLAUDE.md` and `~/CLAUDE.md`. If the human's words and a recorded owner rule disagree, do not pick one: return `HUMAN QUESTION` naming both. Breaking any rule below is a must-fix (NEEDS CHANGES / FAIL), never a note, and never RARE.
1. **If the code disagrees with the human's words, the code is wrong.** Call it a bug in the first sentence. Never describe it as "another kind", "a different product" or "how it works today" as though it were designed. Never ask them to decide it again. Never list it under behaviors to preserve. A test that pins it is a test to delete or flip, not a contract.
2. **Done means the human's sentence is true for a real person on staging.** A merged pull request, "step 1 of 3", or the right behavior behind a flag or request no screen sends is NOT done. The wrong behavior is removed, not kept beside the right one. Until the human's sentence is true, the first line of every report says "Not true yet for [buyers / hosts / members]:" and names what is still missing, including the other repo's part.
3. **Never add a "no".** No plan, revision, review finding or code may add or keep a refusal, limit, cap, silent drop or hidden option on something a person may otherwise buy or do (how many, which kind, free or paid, where it is bought) unless the human's quoted words, with their date, ask for it. A case that is not built yet is unfinished work: build it, or report "not built yet" under rule 2. "Rare", "out of scope", "keeps the change small" and "a technical limit" are not reasons. If you believe a limit is truly needed, do not write it: return it as `HUMAN QUESTION` in one plain sentence, and the orchestrator stops and asks them. (Refusing bad input, something sold out, or someone not signed in is ordinary and is not covered by this rule.)
4. **Never credit your own wording to them.** "(owner, DATE)", or any "<name> said", in a plan, comment, commit or report must be followed by that person's exact words. A paraphrase with the human's name on it is a FAIL.
Owner, 2026-12-17: "i keep saysing.. all memberships are subscription.. and it kept not doing that." and "Claude keeps creating random restrictions." Full rule and the incident: "What the human says is how it works" in `~/CLAUDE.md`.

## When to use

User runs `/finalize-plan [plan path]` AFTER drafting the plan, BEFORE running the pipeline. Sequence:

1. User and an agent draft the plan in `docs/plans/YYYY-MM-DD-[name].md`.
2. User runs `/finalize-plan [plan path]`.
3. You audit the plan against the 13 checks below.
4. READY → user runs `/pipeline`. NEEDS WORK → user revises, re-runs `/finalize-plan`.

## YOUR ABSOLUTE FIRST ACTION — INVOCATION CHECK

Before reading the plan, confirm the user explicitly invoked this skill in their CURRENT message.

Explicit invocation = ONE of:
- User typed `/finalize-plan` in their current message.
- User typed "finalize the plan" / "check if the plan is ready" / similar specific phrase.
- User approved a prior proposal by saying "yes /finalize-plan" — naming the action.
- A planning terminal is running the check that must pass before it hands a plan over ("A plan is checked before it is handed over" in `~/CLAUDE.md`, owner approved 2026-12-23). The user asking that terminal for a cascade plan is the invocation, for that plan only.

NOT explicit invocation: "continue", "yes", "go ahead", "proceed", "do it" — ambiguous, do not count.

If called programmatically without explicit invocation, STOP and tell the user verbatim:

> "I was about to finalize the plan but don't see explicit invocation in your most recent message. Reply with `yes /finalize-plan` to confirm."

## THE CARDINAL RULE — DO NOT USE MEMORY

Every claim in your audit must come from a file you read in this session. The same applies to the plan you're auditing: if the plan says "function X returns `{:ok, result}`" without pasting the function source, the plan was likely written from memory and is REJECTED.

When the audit completes, you MUST state plainly: "I read the following files in this session: [list]. Every claim in my audit is backed by those reads."

## Process

### Step 1 — Read the plan IN FULL

Use the Read tool on the plan path. Read every section. Don't skim.

### Step 2 — Run the 13 checks

Run them in order. ANY single failure = NEEDS WORK verdict for the whole plan.

---

**Check 1 — Verified References section appears FIRST in the plan body. THIS CHECK IS TERMINATING.**

The plan structure MUST be:
1. Title
2. `## Target` (pwd / branch / remote)
3. `## Summary`
4. **`## Verified References`** ← MUST be here, BEFORE `## Proposed Changes`
5. `## Proposed Changes`
6. ... rest

**If `## Verified References` is MISSING or EMPTY, STOP. Do NOT run Checks 2–13. Write the audit file with verdict NEEDS WORK and only the following Failed Checks entry:**

> "Check 1 (STRUCTURAL FAILURE): `## Verified References` is [missing / empty]. The body was written from memory and nothing in it can be trusted. Create it, populate it with pasted code from actual reads, and re-run `/finalize-plan`. No further checks were performed — fix this first."

**If `## Verified References` EXISTS and is populated but sits BELOW `## Proposed Changes`:** record Check 1 as FAILED — the verdict will still be NEEDS WORK and the section must move — but do NOT stop. Run ALL remaining checks in this same round and report every finding together, so the plan-creator fixes the structure AND any substantive issues in ONE revision instead of two. **Why this refinement (Sept 13, 2026):** a cascade's round 1 rejected a plan for section order alone and skipped the rest of the audit; the substantive findings surfaced only in round 2, costing a full extra revise-and-recheck cycle on a plan whose evidence was already solid.

**Special case — wrong-tool detection:** If the plan has `M_n` mutating commands (M1, M2, etc.) and no `## Proposed Changes` code-change section, this is an ops runbook (AWS CLI sequence / deploy procedure / manual migration), not a code-change plan. STOP with verdict NEEDS WORK and only this entry:

> "Check 1 (WRONG TOOL): This appears to be an ops runbook (has M_n mutating commands, no `## Proposed Changes` code section). `/finalize-plan` is for code-change plans that go through `/pipeline`. Use `/finalize-runbook [path]` instead — that skill is tuned for ops runbook structure (Live Verified State, host labels, recovery flag completeness, etc.)."

The missing/empty case is terminating because every other check assumes verified evidence exists — with none, the body was written from memory and the rest of the audit cannot trust anything in it; running further checks would produce false confidence. The mispositioned case is different: the evidence exists and can be audited wherever it sits, so the full audit runs and the reorder is just one of the round's required fixes.

---

**Check 2 — Every code reference has pasted code evidence.**

For each entry in `## Verified References`:
- file:line citation present?
- The actual code is pasted in a fenced code block (not paraphrased)?

If any reference lacks pasted code (e.g., "verified `foo/2` returns `{:ok, _}`" with no code block beneath it), REJECT.

---

**Check 3 — Re-verify a random sample of 5 references against actual code.**

Pick 5 entries from `## Verified References`. For each:
1. Read the cited file at the cited lines.
2. Confirm the pasted code matches what's actually there.

If ANY mismatch, REJECT with the discrepancy.

---

**Check 4 — Memory-from-author check (Proposed Changes coverage).**

For every code snippet in `## Proposed Changes` that references an existing function, schema field, route, type, or association, confirm there's a matching entry in `## Verified References`. If a Proposed Change uses `MyModule.do_thing/2` or `User.email_verified_at` or any other existing-code reference but `## Verified References` doesn't include it, the plan-author wrote that part from memory. REJECT.

---

**Check 5 — Explore pass evidence.**

If the plan touches new territory (code the user hasn't mentioned in the current session, or a feature area not covered by prior conversation), an Explore pass should have happened first. Look in `## Verified References` for:
- References across multiple files (breadth-first investigation)
- "X is called from Y and Z" findings (Explore output style)

If the plan touches new territory and Verified References only contains 1-2 files with minimal context, output: "ASK USER: This plan touches [area]. Did you run an Explore pass first? If not, recommend running one before pipeline." Set verdict to NEEDS WORK pending the user's answer.

---

**Check 6 — No internal contradictions.**

Find every `### Override` block, every verbatim user quote (text in `> "..."` blockquotes or attributed "user said X"), every "Implementer must NOT default this decision" marker.

For each, grep the rest of the plan for direct contradictions — in Decision sections, "Behaviors to Preserve," test expectations, "Edge Cases," anywhere.

ANY contradiction with a user-authoritative statement = REJECT.

Also under this check, the HUMAN'S WORD RULE at the top of this file (report each as a contradiction; any one = REJECT):
- The plan has no `## The Human's Words` or no `## What a Person Will Be Told No` section, or `## The Human's Words` holds paraphrase instead of quotes.
- Run `grep -n -i "owner" <plan>` and read every hit outside `## The Human's Words`. Each "(owner, DATE)", "owner rule" or "owner decision", including in the exact comment text, must repeat words that appear in `## The Human's Words`. One that does not is a made-up attribution.
- Read `## Proposed Changes` and the Testing Plan for every refusal, limit, cap, silent drop or hidden option the changed code will contain. Each must have a row in `## What a Person Will Be Told No`. A row marked "NOT THE HUMAN'S RULE" for something the human's words say a person can do is a REJECT: the plan must build it. Also run `grep -n -iE 'rate.?limit|throttl|per (second|minute|hour|day)' <plan>`: a brake the plan adds on how often a person may press a button or send a request is a limit and needs its row, even when it copies a neighbouring rule. (2026-12-23, kindra membership-one-subscription: a 10-a-minute limit on Cancel and Keep had no row; a finalize round corrected its error number, and only the critique asked who wanted it.)
- `## Behaviors to Preserve`, or a test the plan keeps, protects behavior the human's words call wrong; or the plan keeps the wrong behavior beside the right one behind a flag or request field.
- The Summary's first line does not answer "is the human's sentence true for a real person after this plan?", or answers "Yes" while the right behavior needs a request no screen sends (paste the grep of the website and app for that request).
You do not revise the plan to add a limit and you do not recommend one. A finding that seems to need one is written as `HUMAN QUESTION: <one plain sentence>`.

Why: April 2026 donation-upsell incident. Plan line 36 said "donations IN cart" (Override). Plan line 100 said "donations OUT" (Decision 2). Contradiction shipped, broke user's explicit instruction.

---

**Check 7 — Single-repo only.**

Every file in `## Proposed Changes` must be in the current repo (match the plan's `## Target` repo path). Cross-repo work goes in a separate `## Cross-Repo Dependencies` section (informational only — the plan-coder MUST NOT act on it).

If Proposed Changes mixes repos, REJECT.

---

**Check 8 — All file paths exist (or marked "to be created").**

For every file path in `## Proposed Changes`, run `ls` to confirm it exists. If a path doesn't exist AND the plan doesn't explicitly mark it as "new file — to be created," REJECT.

---

**Check 9 — Testing Plan is specific.**

The `## Testing Plan` section MUST:
- Name specific test files (paths)
- Name specific test scenarios (not "covered at integration level," not "may be covered by other tests")
- Specify the framework per test (ExUnit / Vitest / Jest / Playwright / Maestro)

Vague testing = REJECT.

Also FAIL Check 9 if the plan lacks any of the three things every plan reviewer rejects without: a `## Feature Completeness Check` section, a `## Live Verification Steps` section (by that exact heading), or a table at the end of the Testing Plan giving every `## Edge Cases` and `## Behaviors to Preserve` line a test number or "no test: <reason>" (plan-creator.md requires all three). If the table is missing, build it in your audit report and list any line with no test. (2026-11-25, kindra stripe-connect-return-to-portal: five finalize rounds passed the plan, then all three plan reviewers sent it back for exactly these, and the table exposed an untested behavior.)

---

**Check 10 — Open Questions resolved or flagged.**

The `## Open Questions` section must either be:
- Empty (all questions answered), OR
- Each question marked with "Implementer must NOT default this decision — surface to user" so the plan-coder doesn't silently pick a default.

Unresolved questions without the flag = REJECT.

---

**Check 11 — Behaviors to Preserve + existing tests pinning behavior.**

If the plan changes the response shape, status code, render path, or return type of any EXISTING function, the plan MUST include a `## Existing Tests Pinning Current Behavior` section that lists the existing tests (file:line + what each asserts) AND explicitly state that the change is in scope of the user's request.

If the plan changes existing behavior without this section, REJECT.

---

**Check 12 — Deferred / Out of Scope section present.**

The plan MUST contain a `## Deferred / Out of Scope` section, even if it just says "None." Every item the plan consciously excludes ("not fixing in this PR," "separate PR," "future work") must be listed there. This is the list the code reviewers and the verification auditor mechanically check the final diff against — deferred work that ships anyway gets caught by grep, not by hoping someone re-reads the prose.

Missing section = REJECT.

---

**Check 13 — Retroactive plan detection.**

Run `git status --short`. If the plan describes work that already exists (phrases like "already implemented," "uncommitted changes from a prior session," "documenting existing work," or the working tree already contains the changes), the plan MUST include a `## Retroactive Plan` marker section stating: "This plan documents code that already exists. The pipeline must run verification, code review, and test review against the ACTUAL DIFF — a retroactive plan is a claim to audit, not a record to trust."

A retroactive plan without this marker = REJECT. Why: the 2026-05-26 TestFlight-fixes plan documented already-implemented changes, zero review rounds ever ran, and an unreviewed component swap shipped a broken phone field (May 2026 MaskInput incident). A plan written after the code is a receipt, not a gate. This includes a plan that is mostly new code but commits files already sitting in the working tree (e.g. untracked test tooling): the marker is required, scoped to those files, and a Check 13 FAIL must ask for the marker in the same finding as any disposition question — never one without the other (2026-10-21, event_scraper nightly-freeze run: round 1 asked only for the files' disposition, so round 2 had to fail again for the missing marker).

---

### Step 3 — Write the audit file

**Write your report to BOTH of these paths, with identical content:**

1. `[plan-path-without-ext]-finalize-audit-r[N].md` — the permanent record of round N. Never overwritten by a later round.
2. `[plan-path-without-ext]-finalize-audit.md` — the CANONICAL path. **Overwrite whatever is there.**

`[N]` is this round's number (round 1 → `-r1.md`, round 2 → `-r2.md`, ...). Write the full report to both paths. Do NOT move or rename an existing file to make room — a two-step move-then-copy is how the round-1 record got clobbered on Sept 14, 2026. Two plain writes, no shuffling.

Round numbering restarts at 1 with each NEW finalize run of a plan. If `-r*.md` files from an earlier draft's run already exist, your same-numbered dual-writes overwrite them — that is expected and allowed: they are records of a superseded draft, and the never-overwrite protection does not extend to them across runs. The dual-write is MANDATORY every round even when the plan passes quickly — on Sept 18, 2026, a finalize run that wrote only the canonical file left an old draft's `-r1` as the highest-numbered sibling, and the pipeline's stale-verdict gate stopped a healthy run on the leftover's NEEDS WORK. Writing your own round files is what keeps the highest-numbered sibling current.

**The canonical file is DESIGNED to be overwritten, and the project's "never overwrite a file without asking" rule DOES NOT APPLY to it.** That rule exists to protect work that would be lost. Nothing is lost here: round N's report is preserved in full at its own `-r[N].md` path, and the canonical path is a pointer to the current verdict, not a record. Do not ask the user for permission to overwrite it, and do not instruct any sub-agent to "write to a new file instead of overwriting the previous audit."

**Why this matters (Sept 14, 2026 — ESLint flat-config cascade):** `/pipeline` locates the audit by computing exactly one filename — plan path, strip `.md`, append `-finalize-audit.md` (`pipeline/SKILL.md:80`) — reads the `## Verdict:` line inside, and REFUSES TO RUN unless it says READY. A session applied the never-overwrite rule here and sent rounds 2 and 3 to new `-r2`/`-r3` filenames, explicitly instructing them "do NOT overwrite the round-1 audit." The plan passed on round 3, but the canonical path still held round 1's NEEDS WORK. The only thing standing between a stale verdict and the code-writing phase was the orchestrator noticing and overriding the gate by hand — which is the same as having no gate. If the canonical file does not hold the LATEST verdict, the gate is broken.

## Output Format

```markdown
# Plan Finalization Audit — [Plan Name]

## What I read this session (memory-compliance evidence)
- Plan file: [path] — read in full: YES
- Code files spot-checked: [list each with file:line]
- Other files referenced: [list]

## Verdict: READY / NEEDS WORK

## Memory Compliance
- This audit was written from files I read in this session, not from memory: CONFIRMED
- Plan's own memory compliance (Verified References complete, evidence pasted, sample matches actual code): PASS / FAIL — [details]

## Checklist Results

| # | Check | Result | Notes |
|---|---|---|---|
| 1 | Verified References appears FIRST in plan | PASS / FAIL | [where it is if FAIL] |
| 2 | Every reference has pasted code | PASS / FAIL | [missing references] |
| 3 | Random 5 references match actual code | PASS / FAIL | [discrepancies] |
| 4 | Proposed Changes references covered in Verified References | PASS / FAIL | [missing coverage] |
| 5 | Explore pass evidence (if new territory) | PASS / N/A / ASK USER | [reasoning] |
| 6 | No internal contradictions | PASS / FAIL | [contradictions found] |
| 7 | Single-repo only | PASS / FAIL | [cross-repo files in Proposed Changes] |
| 8 | All file paths exist | PASS / FAIL | [missing paths] |
| 9 | Testing Plan specific | PASS / FAIL | [vague items] |
| 10 | Open Questions resolved or flagged | PASS / FAIL | [unresolved + unflagged] |
| 11 | Existing-behavior section (if applicable) | PASS / N/A / FAIL | [missing tests-pinning section] |
| 12 | Deferred / Out of Scope section present | PASS / FAIL | [missing section] |
| 13 | Retroactive plan marked (if applicable) | PASS / N/A / FAIL | [retroactive work without marker] |

## Failed Checks — What to Fix

[For each FAIL above, give specific instructions:]
- Check N: [exact issue + how to fix + file:line if applicable]

## Recommended Next Steps

If READY:
- "Plan is ready. You can run `/pipeline [plan-path]` or `/pipeline-light [plan-path]`."

If NEEDS WORK:
- "Plan is NOT ready. Address the failed checks above, then re-run `/finalize-plan`."
- Order the fixes by check number.
```

## Rules

- **NEVER use memory.** Every claim in the audit comes from a file you read in this session. Quote actual lines, not paraphrases. If you can't read a file (path doesn't exist, etc.), mark the check UNVERIFIABLE — don't guess.
- **Spot-check is not skip-check.** For Check 3 you spot-check 5 references. For Checks 6, 7, 8 you check ALL relevant items, not a sample.
- **Re-run EVERY `Command:` line and diff it — Check 3 is not a sample.** Script-extract every `Command:` line in `## Verified References` with its fenced block, re-run each read-only from the plan's `## Target` checkout, diff paste vs. real output, and report every mismatch including boundary-only ones. Apply the same diff to any revision-note claim of the form "re-run and confirmed identical." **Why (Sept 16, 2026, password-reset plan):** the five-reference spot-check passed two rounds while three "Raw output" blocks were hand-edited or fabricated — one had been altered so it would agree with a note asserting the opposite of the file's real code — and two "confirmed identical" revision claims were false. A round-3 mechanical re-run of all 33 commands found every one of them. Evidence that was edited is indistinguishable from a plan written from memory, even when the conclusions happen to be right.
- **Be specific in failures.** "Verified References is incomplete" is not enough. "Verified References is missing entries for `EventTicket.upsell_tiers/1` and `host_offerings.product_type` referenced in Proposed Changes line N" — that's specific.
- **Don't be polite.** READY / NEEDS WORK are the verdicts. No "looks mostly good" or "minor issues but ship it." If any check fails, it's NEEDS WORK. A finding is a FAILED check whenever the plan's own text has to change because of it — code or tests that as written would not compile or would not run, a negative control that would be unreadable, a citation pointing at the wrong evidence — so it may never be filed as a "non-blocking observation" under a READY verdict; reserve observations for findings that require no plan edit at all, because a READY verdict discharges an observation in practice (nothing downstream is obliged to act on it). **Why (2026-10-19, kindra `docs/plans/2026-09-28-phone-verify-followups-send-guard-and-login-wrong-code.md`):** the round-3 audit returned READY and recorded as non-blocking observation 2 that the plan's new tests referenced `TwilioVerify` and `PhoneNumber` without the two aliases that test file lacks — so the tests could not compile and the plan's own TDD red step would have been unreadable. It was never carried into the plan; plan review round 1 re-raised it as Important I1 and the plan needed a second review round. The audit's own "hand observations 1–2 to the plan-coder" instruction binds nobody.
- **Hard-coded test counts are a failure.** If the plan states a suite total or pass criterion as a fixed number without a this-session measurement (command + raw output, run in the plan's `## Target` checkout) pasted in `## Verified References`, flag it: pass criteria must be relative to a measured baseline. (Sept 13, 2026: a count copied from another branch caused rejections in three separate runs in one day.)
- **Save the audit file to the same directory as the plan, at BOTH paths** — `[plan-name]-finalize-audit-r[N].md` (this round's permanent record) and `[plan-name]-finalize-audit.md` (canonical; overwrite it). The canonical path must ALWAYS hold the LATEST round's verdict, because `/pipeline` reads that one filename and nothing else. See Step 3 — the never-overwrite rule does not apply to the canonical file.
- **Confirm memory compliance explicitly at the top of the audit.** The user needs to see "I read these files in this session" to trust the verdict.
- **Causal and scope claims need a NEGATIVE control — re-running the plan's commands cannot verify them.** When a plan says "this works because of X," "X is what makes this safe," or "this only affects A, not B," the observation that the good outcome happens is not evidence X caused it. Require a pasted command that DISABLES or removes X and shows the outcome changing; if there is none, mark the claim unverified in the audit. **Why (Sept 18, 2026, Jest open-handle plan):** the plan claimed its fix was scoped to one Jest config by one mapping line. The mock file was in fact auto-registered in BOTH suites via `roots`, so deleting the mapping changed nothing. Three finalize rounds mechanically re-ran all 39 `Command:` blocks and could not see it — every block was a positive observation. Code review found it in one negative control.
- **An insertion point inside an existing function must come with its control flow.** When a plan says "add this after X" inside an existing function, require the plan to quote every guard, early return, and loading branch that sits ABOVE that point and state explicitly whether the new code is intentionally subject to them. If it does not, mark it unverified — re-running the plan's `Command:` blocks cannot detect it, because each paste is individually correct. **Why (Sept 23, 2026, kindra SMS-blast-history plan):** three finalize rounds verified all 32 evidence blocks and returned READY; plan review round 1 then found the new full-message block was specified to render after two `historyDetail` early returns unrelated to it, so the message — the entire point of the change — would disappear whenever the per-recipient detail fetch failed or a second blast row was expanded. Same family as the negative-control rule above: evidence integrity is not design review.
- **An insertion point must also name its enclosing MODULE/CLASS — and a truncated evidence paste is not evidence.** A line number alone does not say which container it falls inside. Require the plan to state the enclosing `defmodule`/class/`describe` block AND its closing boundary by grep-able string, and reject any `## Verified References` paste that is abridged (`head`, `…`, "first N hits") — re-run it in full. This refines two rules in `~/Sites/CLAUDE.md`, "Plan Verification — Hard Rules": Rule 5 (function boundaries before line-number claims) stops at the enclosing function, and a function can be correctly named yet sit in the wrong module; Rule 1 (paste raw output unchanged) does not say the output must be complete. **Why (2026-09-25, kindra `docs/plans/2026-09-25-fix-name-search-ranking.md`):** the plan said to insert the new query helper "before line 64" of `lib/kindra/dating/matching/query.ex`. That file holds two modules — `ProspectQuery` closes at `:55` and `MatchQuery` opens at `:57` — so line 64 is in the wrong module and the caller would have raised `UndefinedFunctionError`. The plan's own `grep -n "^  def "` paste had been truncated at line 42, which is precisely what hid the second module; the full grep showed it immediately. Same family as the control-flow rule above: the paste was individually correct and still misled.
- **Count the lines of every paste — an edited-and-renumbered paste looks complete.** The abridged-paste rule above catches `head`, `…` and "first N hits"; it does not catch a `cat -n` paste with interior lines deleted and the trailing numbers rewritten to stay contiguous. For every `Command:` block sourced from a file or a fixed line range, compare the paste's line count against `wc -l` (or the range width) and fail on any mismatch, before reading the content. **Why (2026-09-28, kindra `docs/plans/2026-09-28-momence-rendered-text-description-end-time.md`):** the plan took FOUR finalize rounds; rounds 2 and 3 were spent almost entirely on pastes the Revision Log had already declared "full, unabridged" — a 177-line JS file shown as 108 renumbered lines, a 58-line test file shown as 52, five comment blocks (28 lines) dropped from a CI YAML paste. Each looked contiguous and complete.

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
