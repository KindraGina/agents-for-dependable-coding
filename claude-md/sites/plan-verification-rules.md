# Plan Verification rules: full text

Moved here word for word from `~/Sites/CLAUDE.md` on 2026-12-25 so that file stays under the size limit. The main file keeps a one-line version of each rule. Edit the full rules here.

## Plan Verification — Hard Rules

**Exception — `/quick` plans (added 2026-11-29).** A plan written by `/quick` is one page, has no `## Verified References` section, and pastes no command output. The principle still holds: read the real code before writing the plan. The pasting rules below do not apply to it, and neither does step 4 of "NEVER WRITE PLAN CODE FROM MEMORY" above. **Why:** the pasting rules protect a hand-off from a plan writer to a separate coder. In `/quick` the same session reads the code, writes the plan and writes the code minutes later, so there is no hand-off. The 2026-11-29 process review found pasted evidence was the main reason plans reached 1,300 to 6,000 lines for changes of 20 to 700 lines of app code. Plans headed for `/cascade`, `/cascade-light` or `/pipeline` still follow every rule below.

The "NEVER WRITE PLAN CODE FROM MEMORY" rule above is the principle. The nine rules below are how to enforce it. Each is reviewer-checkable: another agent or human can verify compliance without trusting prose.

Added after April 2026 rollback-plan errors where plans were rejected for: paraphrased references never actually verified, cross-branch line numbers, global `replace_all` on SHAs corrupting unrelated references, subagent prose treated as truth, and wrong function-boundary claims.

### Rule 1 — Every code reference must paste RAW tool output, not a paraphrase

A `## Verified References` section is incomplete unless every factual claim is backed by a fenced code block containing the literal output of the verification command. REQUIRED format for each entry:

    ### <claim being verified>
    Command: `<exact command run>`
    Raw output:
    ```<lang>
    <pasted unchanged from tool result>
    ```

A bullet that says "verified that the production block has env vars" without the raw output is NOT verified. If raw output is not pasted, the claim remains unverified and the plan reviewer should reject it. In agent shells `grep` is a shell function running multithreaded ugrep, which can list files in a different order on each run: end any `Command:` that searches more than one file with `| sort` (or use `command grep`), and when re-checking an unsorted multi-file grep, compare the set of lines, not their order (2026-11-21, kindra refund-line-data: a finalize round failed two correct pastes as "reordered"). Output that depends on a moving branch drifts the same way: a `Command:` that reads `origin/<branch>`, `git branch -r --contains`, or `git log -N <branch>` changes whenever anyone pushes or merges, so resolve the ref to a SHA when you first write the plan, run the command against that SHA, and name the SHA on the Command line; for "is X on staging/production", use `git merge-base --is-ancestor <sha> origin/<branch>; echo $?`, whose answer does not shift when unrelated commits land. (2026-11-25, kindra stripe-connect-return-to-portal: finalize rounds 3 and 4 each failed only on a kinlia-web paste that drifted after another PR was pushed or merged; round 5 passed once every command was pinned.)

### Rule 2 — Line numbers do not cross branches

When a plan describes editing a file at branch/commit X (the implementer's target) using values cited from branch Y (a reference branch), line numbers from Y are NOT valid edit instructions. The same code lives at different line numbers on different branches.

You must do ONE of:
- Re-find the line at X using `git show X:path | grep -n <unique-token>` and cite X's line number.
- OR use a unique grep-able string instead of a line number ("the line containing `merchantIdentifier`").

A plan that says "L117 of HEAD has the right value, copy to the rollback" is broken. Reject.

### Rule 3 — No global text replaces on identifier-like strings in plans

When updating a plan, do NOT use `replace_all: true` on commit SHAs, branch names, file paths, or function names. The same string can appear in legitimate but semantically distinct contexts (e.g., "fork from commit X" and "branch Y's current tip is X"). Global replace destroys the distinction and silently corrupts other claims.

Each instance must be edited individually after verifying its semantic role.

### Rule 4 — Subagent output is hypothesis, not truth

Any factual claim sourced from an Explore, Plan, or other subagent must be RE-VERIFIED by the main agent before being written into the plan. The re-verification command's output must appear in the plan (per Rule 1), not the subagent's prose summary.

The subagent's report is a hint about where to look. It is not evidence.

### Rule 5 — Function boundaries before line-number claims

Before writing "line N is in function F" (or "line N is the X flow") in any plan, read 30 lines of context around line N and verify the nearest enclosing `function`/`const F = `/`override fun F` declaration. Paste both the line and the enclosing-function header in the plan as evidence.

Single-line citations without surrounding-function context are NOT enough — the surrounding declaration is what makes "line N is in function F" true or false.

### Rule 6 — Reviewer findings get per-issue resolution

When a pipeline reviewer reports N issues, the plan's revision section must list EACH ISSUE INDIVIDUALLY:
- ✅ Fixed at <file:line> (with verification per Rule 1)
- ⏸ Deferred, rationale: <why>
- ❌ Disagree, rationale: <why>

A summary like "all critical issues addressed" is not acceptable. It prevents the next reviewer from auditing the fixes and lets misdiagnosed fixes hide as "✅".

### Rule 7 — Code claims in chat need pasted evidence too

When you state a function exists, returns X, takes args Y, or that a schema has field Z — pair the claim with file:line + the actual pasted code line. If you can't paste it, don't state it. This applies in chat and quick answers, not just plan files. "I recall" / "I think" / "I believe" about a code reference is forbidden — re-read instead. A claim about where an error or log line ends up — caught, logged, swallowed, contained, captured — needs the place it finally lands, not the first handler you find: trace every enclosing `try`/`except`/`rescue`/`catch` up the call chain and into the library's own source until something actually writes, counts or re-raises it, and paste that code or a pasted run of a small probe (2026-10-22, event_scraper nightly-freeze run: "caplog captures INFO", "a dead browser logs as failed" and "a Playwright handler error is contained" were all wrong, each cost a review round). A claim about what shape a library value has (a string, a tuple, which keys) needs the library line that BUILDS the value, not its typespec, docstring or type file, which Elixir and JS never enforce at runtime (2026-11-28, kindra clear-purchase-errors: `Stripe.Error.request_id` is typed `String.t()` but built by `List.keyfind("Request-Id", 0)` as a tuple; new log lines would have crashed in production, and it passed five finalize rounds and two plan-review rounds because everyone read the typespec).

### Rule 8 — "We already do this elsewhere" must be verified as reachable in production

When a plan, comment, or chat answer uses existing code as precedent for a decision ("this already logs the full number", "we already skip the lock here"), the precedent is only an argument if that code actually runs for real users. Read the cited code's enclosing guards — env checks (`E2E_TEST_MODE`, `Mix.env()`, `process.env.NODE_ENV`, `__DEV__`, an `eas.json` profile), feature flags, test-only branches, dead routes, a legacy screen tree the shipping app never reaches — and paste them alongside the citation (Rule 1). If the precedent is gated, say so and state what is genuinely new about the change.

Why (2026-10-19, kindra `docs/plans/2026-09-28-phone-verify-followups-send-guard-and-login-wrong-code.md`): the plan defended a new `Logger.info` that interpolates a full phone number by citing `phone_auth.ex:29` as logging a full number "unconditionally (not gated to E2E/staging)". `:29` is reachable only when `E2E_TEST_MODE == "true"` and the number begins `+1555`, so it never fires in production, and the `IO.inspect` the new line replaced logged only Twilio's error string. The change was therefore the first production log of full phone numbers on that path, and the owner approved "keep" on the opposite understanding. Code review caught it at the last reading gate; three earlier gates had re-run every evidence block and could not, because the paste itself was correct. The same trap in the mobile app has its own entry — see `KindraApp/CLAUDE.md`, "Legacy registrations are NOT reachable in the shipping app."

### Rule 9 — An outside service the plan relies on must answer one real call before the plan is ready

When a plan's result depends on an outside service (a Google, OpenCage, Stripe, Twilio or similar API), make ONE real, read-only call to it, with the key and from the environment that will run it (staging or production box, or the same key), and paste the answer. Mocked tests prove the logic, never that the service answers. Existing code calling a service is not proof either: it may have been failing silently for months. If a real call is not possible during planning, say so in the plan as "NOT verified live" and make it the first implementation step.

Why (2026-11-28, kindra `docs/plans/2026-11-25-event-timezone-from-location.md`): the whole plan rested on `GoogleMaps.timezone/1`. Address lookups had moved to OpenCage in April and Google's billing was off, so Google answered every call `REQUEST_DENIED`, and the old code silently used Los Angeles. Five finalize rounds, every reviewer and 4,089 green tests (all mocking Google) missed it. The first real call, on staging after merge, failed. One call during planning would have found it.
