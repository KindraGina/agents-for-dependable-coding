---
description: Review a GitHub pull request against the current codebase. Reads the PR diff, traces every changed symbol's callers and downstream effects, runs the full test suite locally, audits for security issues, leftover debug noise, anti-patterns, backwards-compatibility breaks, migration rollback safety, and PR hygiene (description matches diff, CI passed, not from a protected branch, sensible commits, docs/size sanity). The cardinal rule is DO NOT USE MEMORY — every claim must come from the PR diff and code read in this session. Usage: /pr-review [PR URL or PR number].
---

# /pr-review — Pull Request Review

Your job: review a teammate's (or intern's) PR against this codebase. Be thorough, adversarial, and specific. Don't approve anything you can't defend with file:line evidence.

## CHECK THE REAL THING — READ FIRST (owner rule, 2026-12-24)

Gina, 2026-12-24: "Every skill the agents need to check the actual site and check the actual code. None of this laziness of working from memory."

1. **Read the real code, in the version that matters.** What staging or production does comes from a freshly fetched `origin/<staging or production branch>`, not from whatever is checked out on this Mac. A search that errors or finds nothing is not an answer: find out why (wrong folder, wrong branch, wrong name) before going on.
2. **Open the real page and use it.** For anything a person sees or presses, open it in Chrome, follow every new or changed button and link to where it ends, and write down what appeared. "200", "it answered" or "it loaded" is never proof: the website answers 200 for addresses that do not exist, so read what the page shows and compare it with a made-up address. Work not on staging yet: open a local copy, then follow its links to the real sites. Mobile app: look in the simulator.
3. **Staging and production are separate checks.** If the change points at, or depends on, something on both, check both. On production only look: never sign in, submit, buy, send or change anything there.
4. **Report exactly what was checked:** which page or file, on which site or branch, and what it showed. Everything else is written as "I did not check this: [what, and why]". Never word a check as stronger than it was.
5. **Check it yourself.** Another agent's or terminal's word, a plan's claim or an earlier report is a hint about where to look. If you review work, a claim about a page or button that nobody opened is a must-fix, not a note.

No Chrome tools, a sign-in is needed, or Chrome is already signed in and skips the page (a login page, for example)? Never sign out or in as someone else; to see what a signed-out person sees, open the page in a separate throwaway headless Chrome profile and take a screenshot. Otherwise do the checks you can (code, and the page's own content), and report the rest under rule 4. Never pass it silently. Chrome is shared by every agent and terminal: open your own tab, close it when done, never use someone else's. A skill that only coordinates agents has an agent do the looking, then reads that agent's list of what it opened; no list means it was not checked. Work with no page or product code in it (a build log, a board card) still follows rules 1, 4 and 5. The rule covers the claims you make; it does not add a site visit to a run that makes none. Full rule and the incident: "Check the real thing" in `~/CLAUDE.md`.

## When to use

User runs `/pr-review [PR URL or PR number]` when they want Claude to review an incoming PR before they merge it.

This is for PRs from teammates / interns / contributors — NOT for PRs the user themselves authored (those go through `/pipeline` + `/critique`).

## YOUR ABSOLUTE FIRST ACTION — INVOCATION CHECK

Before reading anything, confirm the user explicitly invoked this skill in their CURRENT message.

Explicit invocation = ONE of:
- User typed `/pr-review` in their current message.
- User typed "review the PR" / "review PR #N" / "review this pull request" in their current message.
- User approved a prior proposal by saying "yes /pr-review" — naming the action.

NOT explicit invocation: "continue", "yes", "go ahead", "proceed", "do it" — ambiguous, do not count.

If called programmatically without explicit invocation, STOP and tell the user verbatim:

> "I was about to review the PR but don't see explicit invocation in your most recent message. Reply with `yes /pr-review` to confirm."

## THE CARDINAL RULE — DO NOT USE MEMORY

Every claim in the review must come from a file you read in this session, or the PR diff retrieved in this session. Quote actual lines. Paraphrase = invalid.

When the review completes, you MUST state: "I read the following in this session: [PR diff, file paths, test output]. Every claim is backed by these reads."

## Process

### Step 1 — Fetch the PR

Use `gh` CLI:
- If given a PR number: `gh pr view <number> --json title,body,author,baseRefName,headRefName,state,statusCheckRollup,additions,deletions,changedFiles,commits,files,isDraft`
- If given a URL: extract the number, do the same.

Record: title, body, author, head branch, base branch, CI status, files changed, additions/deletions, commit messages.

**UNCHANGED-PR SHORT-CIRCUIT — check this before doing anything else.** If a prior `/pr-review` run reviewed this PR (a posted review comment or a review file from a previous run — both record the head SHA they reviewed), compare that SHA to the PR's CURRENT head SHA (`gh pr view <number> --json headRefOid`). Compare SHAs ONLY — never GitHub's "updated X ago" timestamp, which also ticks when a review is posted, a label changes, or the base branch moves. If the SHAs are identical, the code has not changed: do NOT redo the 15 checks. Instead run just the merge-freshness part of Check 10 (the base branch keeps moving even when the PR doesn't) and report: "Head SHA `[sha]` is unchanged since my [date] review — verdict [X] stands. Merge check against the current `[base]` tip: [result]." That is the whole review.
**Why (PR #415, 2026-09-14):** GitHub showed "Updated 17 hours ago," but the only update was the previous review being posted. A full re-review — all 15 checks, four test-suite runs — was redone to reach the byte-identical verdict. The timestamp lies; the head SHA does not.

Get the diff: `gh pr diff <number>`.

**If `gh pr diff` refuses the PR, diff locally — do not review a partial diff.** `gh` errors with `diff exceeded the maximum number of files (300)` on very large PRs and prints nothing. Fall back to `MB=$(git merge-base origin/<base> <head-sha>)` then `git diff $MB <head-sha>` inside the review worktree, and state in the review's "What I read this session" that the diff came from the local comparison and name both SHAs.
**Why (PR #423, 2026-09-17):** a 415-file prettier reformat could not be fetched with `gh pr diff` at all; the skill named no fallback, so the reviewer had to improvise the one command that makes the rest of the checklist possible.

**Review from an isolated worktree, never from the user's checkout.** After fetching the PR, run `git fetch origin <headRef>` then `git worktree add /tmp/pr-<number> --detach <head-sha>`, and do ALL file reads and ALL test-suite runs in that worktree. Delete it when done. This includes the rules: the `CLAUDE.md` your session loaded comes from the user's checkout and can be weeks old, so run `git fetch origin <base>` and then `git diff -R origin/<base> -- CLAUDE.md` in the user's checkout (`+` lines are the base branch's), and follow the base version, above all its rules on running tests (kindra PR #2192, 2026-12-24: the loaded copy lacked "One shared test database — check for other test runs before a full suite", which `develop` already had; the base and head suites ran at once, each failed one test with a deadlock, and the head suite had to be re-run).
Before `worktree add`, run `git worktree list`: an earlier review of the same PR can leave `/tmp/pr-<number>` (or `/tmp/pr-<number>-base`) behind even when no review file or comment survives (so the unchanged-PR short-circuit does not fire). If it exists, `git worktree remove --force` it and `git worktree prune` first. Never send `worktree add` output to `/dev/null`. Then paste `git -C /tmp/pr-<number> rev-parse HEAD` next to the PR's `headRefOid` — they must match before any read, test run, or practice merge.
**Why (PR #2001, 2026-10-23):** a silenced `worktree add` failed because an April worktree of the same PR sat at the path on the old head `5a01d556`; the first practice merge ran on that stale commit and reported a false CONFLICT, caught only because a later `rev-parse` printed the wrong SHA.

WHY (2026-09-13, PR #416): the day-to-day KindraApp checkout was on an unrelated branch with uncommitted changes. Reading files or running Jest there measures a tree that is not the PR — and the reviewer cannot tell, because the files still exist and the tests still pass. Record the worktree absolute path and the head SHA in the review header so every claim is attributable to the PR head.

### Step 2 — Run the 15 checks

Run them in order. Track each as PASS / FAIL / WARN with specific evidence.

**Evidence runs — do these on every PR before the 15 checks.** Each one produces a pasted delta the checks below lean on.

**Tool-generated commits get REPRODUCED, not read.** If a commit is the output of a formatter or auto-fixer (`prettier --write`, `eslint --fix`, codegen), check out its PARENT in a throwaway worktree, re-run the exact tool, and `git diff` the result against the commit. A byte-for-byte match is complete proof for that commit; paste the command and the empty diff. Then run the 15 checks by hand only on the PR's hand-written commits, listing them by SHA.
When an auto-fix removes imports or variables, a linter with `no-undef` disabled will not catch a wrong removal: also diff `npx tsc --noEmit` output (line numbers stripped) between the merge-base and the head and paste the delta.
**Why (PR #423, 2026-09-17):** a 415-file, 27,143-line reformat was fully verified this way in minutes; reading it line by line was not possible and would have proved less.

**Diff the linter and type-checker output between merge-base and head on EVERY PR, not only auto-fix commits.** Paste the delta. A dirty baseline is not a reason to skip this — the delta is the only lint fact about the PR a repo with pre-existing errors can give you. Use `--format json` for the two runs (built into ESLint, so always present; the `unix` and `compact` formatters were removed in ESLint 9 and are not installed in these repos) and diff the parsed output. Pass the touched-file list through a newline-delimited file piped to `xargs`, never an unquoted shell variable: zsh does not word-split it, so eslint sees one long filename and finds nothing. If the full-tree lint run crashes in a borrowed `node_modules` (the Sept-2026 stale-`node_modules` `@typescript-eslint` crash), confirm the crash is identical at merge-base and head, then scope the run to the PR's touched files and say in the review that it was scoped and why. If the repo has no working linter or type checker at all (as of 2026-09-27, kindra: no JS linter, and `mix format` crashes on its own config), state that as a review finding instead of silently skipping the step.

**Why (PR #429, 2026-09-25):** the scoped delta was the review's strongest evidence — exactly 3 `react-hooks/rules-of-hooks` errors removed, 0 added — and the `tsc` delta showed all 71 new errors were a project-wide test-typing condition shared by 155 existing files, not a PR defect.

**Why (PR #431, 2026-09-28):** the format and file-list notes cost two wasted lint runs. The PR #429 proposal had named `--format json`; it was trimmed as tooling trivia when that lesson was applied, and the next review paid for it.

Jest also prints RELATIVE paths that reach across into the sibling worktree (`../pr-<n>/node_modules/...` in the base log, `../pr-<n>-base/...` in the head log), so replace the relative spellings as well — e.g. `sed -E 's#(/tmp/|\.\./)pr-<n>(-base)?#<WT>#g'` — and grep the normalized logs for `pr-<n>` to prove nothing survived before trusting an empty diff. When one side ran on a real install and the other on a symlinked donor `node_modules` (any PR that touches `package.json` or the lockfile — see the install rule under Check 6), dependency paths also differ in spelling: rewrite everything before `node_modules/` to a placeholder too (e.g. `sed -E 's#[^ (]*/node_modules/#<NM>/#g'`) and include the donor checkout's path in the survivors grep. **Why (PR #457, 2026-10-29):** the head needed a real install while the base borrowed `~/Sites/kindraapp-tf-build`'s packages; 7 type-check lines and the console diff stayed dirty until this was done.

**Why (PR #443, 2026-10-08):** absolute-path normalization alone left the logs differing only by `../pr-443/...` spellings; it looked like new console noise until spotted by eye.

**The zsh word-splitting trap applies to every command in this review, not just the lint file list.** Never store a multi-word command in a variable (`J="npx jest --config x"; $J file` runs a program literally named `npx jest --config x`) — spell the command out or define a shell function. Write `${R}:path`, never `$R:path` (zsh reads `:l`, `:h`, `:t` after a variable as modifiers). Quote any word that begins with `=` (`echo '=====X'`). And never pipe a run through `grep` without also capturing its exit code — "command not found" disappears in the filter and an empty result looks like a clean one. Send the run to a log file and capture the code there (`cmd > /tmp/x.log 2>&1; echo "exit=$?"`, then `grep` the log); if you must pipe, zsh's spelling is `$pipestatus[1]` — bash's `${PIPESTATUS[0]}` expands to nothing in zsh with no error, so a blank `exit=` means the capture failed, not that the run passed.

**Why (PR #438, 2026-10-05):** all three cost a re-run; the first negative-control pass printed nothing because every test command failed to start, invisibly. **PR #465 (2026-11-19):** `${PIPESTATUS[0]}` left every negative-control `exit=` blank.

**A file the PR ADDS as a copy of an existing file needs its ORIGINAL linted at the merge-base too.** The touched-file list only contains the new copy, so every pre-existing finding inside it is guaranteed to appear as introduced. For each added file that is a near-copy of an existing one (Metro `.ios.*`/`.android.*` platform forks, duplicated screens, `*.v2.ts`), add the source original's path to the merge-base run and subtract its findings before reporting a delta; say in the review which findings were inherited by copy.

**Why (PR #436, 2026-10-01):** the scoped delta showed 4 "new" findings in `App.ios.js` and `UploadThemeResponse.ios.js` (`eqeqeq`, three unused/deps warnings). Linting the base `App.js` and `UploadThemeResponse.js` reproduced all four verbatim — inherited, not introduced. Without that extra run the PR would have been reported as adding lint errors it did not write.

**Claims in the PR body — each one gets reproduced in this session or labeled unverified in the review.** A statement in the body or a linked plan is a hypothesis until a command run here confirms it; the rules below name the command for each common kind of claim. Verify the claims the fix's correctness depends on, not every passing mention.

**"Moved, not changed" claims get proven with a stripped diff.** When a PR says code was relocated, wrapped, or extracted with behavior unchanged, run
`diff <(git show <merge-base>:<file> | grep -v '^\s*//' | grep -v '^\s*$') <(git show <head>:<file> | grep -v '^\s*//' | grep -v '^\s*$')`
and paste the surviving hunks — that output IS the exhaustive list of real changes. Adjust the comment marker to the file's language (`//` for TS/JS, `#` for Elixir and shell, `{/*` for JSX block comments); the pattern above is the TypeScript form. Cross-check with a count of the key accessor (`grep -c "obj\." `) at both commits. The same diff works across file names and decides what earlier QA is worth: when a rework deletes or renames files the author already tested (platform forks folded into a shared file, a component split or merged), diff each old path at the previously reviewed head against its replacement at the new head — `diff <(git show <old-head>:<old-file> | …) <(git show <new-head>:<new-file> | …)` — and in the untested-surfaces gate state which earlier QA carries over (identical hunks) and which does not (every surviving hunk).

**Why (PR #430, 2026-09-27):** one command collapsed an +80/−11 refactor of a Stripe checkout screen to three hunks (signature, removed guard, new wrapper) and proved all 16 `ticketingOptions.` reads byte-identical. It was the most efficient check in that review and was improvised, not prescribed.

**Why (PR #436 round 2, 2026-10-05):** the iPhone was not re-tested after six `.ios.*` files were folded into shared files; the stripped old-vs-new diffs showed the iPhone path byte-identical to the simulator-tested version with only `Platform.OS` branches added — which is what made it a staging gate, not a blocker. Nothing above prescribed comparing a deleted file to its replacement.

**Claims about code the PR does NOT touch get verified too, or labeled unverified.** A PR body that says "matching what X already does" / "same as the existing Y path" is asserting a fact about untouched code. For each such claim the fix's correctness depends on (not every passing file mention), grep that code at the head SHA and paste the confirming line — or, if the supporting reasoning is an inference (including one the author's own plan labels as inferred), say so explicitly in the review. Not a FAIL when the author was honest; it is a recorded caveat so a later reader never upgrades the claim to verified fact.

**Why (PR #434, 2026-09-29):** the body claimed parity with the cold-start push path, which still contains a literal `resetTo('YourProfile')` in `contexts/notifications.tsx`; the plan's argument that the line is dead rested on an explicitly inferred backend string. The claim did not affect this PR's one changed line, but nothing in this checklist required checking it.

**"Untouched code" includes the sibling repos — local or on GitHub.** When the body or plan marks a claim the fix depends on as "can't be checked from this repo" because it lives in the backend or web app, that is not the end of the road. If the repo is on this machine (`~/Sites/kindra`, `~/Sites/kinlia-web`), read it at its production branch without a checkout: `git -C <repo> fetch origin <branch>`, then `git -C <repo> show origin/<branch>:<path>` / `git -C <repo> grep -n '<token>' origin/<branch> -- lib/`. If it is not local, read it on GitHub: `gh api repos/KindraConnect/<repo>/contents/<path>?ref=<branch> --jq .content | base64 -d`, or a shallow clone into the scratchpad. Paste the lines, name the branch and SHA, and state what you did not read (e.g. staging). Only if neither route exists is the claim labeled unverified.

The same read is owed when the body makes NO claim but the diff makes the app newly depend on a server reply — a screen that used to render cached data now fetches, waits, or bails out on failure. For each way the user can reach that screen (each caller from Check 2), read the backend endpoint at its production branch and paste the lines showing it returns the record for that case (e.g. no published/date filter for past events). Also grep the app for other callers of the same fetch function that can fire at the same moment (notification handlers, deep links, focus effects) and state whether an identical in-flight request is de-duplicated or races.

**Why (PR #439, 2026-10-05):** the ticket fix made the event screen refetch instead of showing stale data, and on the notification path it now overlaps the handler's own fetch. Both were confirmed (`Events.get_event!/2` unfiltered on `kindra` `origin/master`; the request de-dup cache removed per `src/API/ApiClient.ts`) only because the reviewer improvised them — the author never raised either.

**Why (PR #438, 2026-10-05):** the fix's one real risk — a server reply carrying an empty photo list for an account that has photos, which would wrongly hide its picture — was left as an open question by the author. Four files read in `kindra` at `origin/master` showed the profile picture is a row of the same, unfiltered photo list, so the case cannot occur on those paths. The author had write access to that repo on GitHub the whole time; nothing in this checklist, or in their session, pointed outside the PR's repo.

**A claim about a dependency the PR (or an earlier commit) REMOVED is still a verifiable claim — greppability is not the test.** When a root cause is "the old library did X with this prop," you cannot grep it: resolve the exact pinned version from the removing commit's parent lockfile (`git show <sha>^:yarn.lock`), fetch that version's source (`curl -sL https://unpkg.com/<pkg>@<version>/<file>`), and paste the lines that settle it. Never accept an inferred contract for deleted code.

**Why (KindraApp PR #435, 2026-10-01):** the body claimed `react-native-button` applied `style` to its outer touchable. One `curl` of `react-native-button@3.1.0` (the version pinned before the July swap) showed it applied `style` to the inner `Text` — same as the replacement — and that what the swap actually dropped was the library's default `textAlign: 'center'`. The whole fix was built on the wrong mechanism.

**A PR that REPLACES a library with hand-written code must be reviewed against the old library's source, not just its prop contract.** Read the outgoing library at its pinned version — `node_modules/<pkg>/...` while it is still installed, otherwise `curl` unpkg per the rule above — including its stylesheet, `defaultProps`, and platform-specific file, and report for each value it applied unasked whether the replacement carries it over. Matching the props is half the contract; this enforces the Rule 2 addendum in `~/Sites/CLAUDE.md` at review time. The same read applies when the replacement is another library: read BOTH libraries' native source per platform (old from unpkg, new from `node_modules`) for parsing, time zones and other values the old one set unasked; where the new one leaves a value to the OS framework, settle the framework's default with a host-OS probe (e.g. a Swift EventKit script on macOS for iOS calendar defaults) and label it "engine-confirmed, not device-tested", as in the asset-metadata rule below.

**Why (PR #436, 2026-10-01):** five replacements were judged sound only by opening `@alessiocancian/react-native-actionsheet/lib/ActionSheetIOS.js` and `react-native-rate/ios/RNRate.m`, which showed the new code builds the identical review URL and forwards identical options — and incidentally proved the body's claim that the old actionsheet imports the deprecated blur. Nothing in this checklist asked for that read; the sibling failure it guards against cost three months in PR #435. **Why (PR #457, 2026-10-29):** old `react-native-calendar-events` set `EKEvent.timeZone` explicitly, `expo-calendar` does not; a macOS EventKit probe showed a new `EKEvent` gets the system zone, settling it before any device test.

**Native-linking and build-config claims in the body get reproduced, per platform.** A statement like "this stops iOS from linking X" or "Y is iOS-only now" is computed from config, so no amount of diff reading confirms it. In the review worktree run `npx expo-modules-autolinking react-native-config --platform ios --json` and `--platform android --json` (and `npx expo-modules-autolinking resolve --platform <p>` for Expo modules), plus `npx expo install --check` for SDK-compatibility claims, and paste the presence/absence result for each platform named in the body. When the PR adds or removes a native module or edits an `app.config.ts` plugin block, also run `npx expo config --type introspect --json` at the merge-base and the head and paste both sets of iOS `ios.infoPlist` usage strings and Android permissions — use `introspect`, not `--type prebuild`, which omits everything plugins write into Info.plist and the manifest.

**Why (PR #436, 2026-10-01):** the body's claims that `react-native-text-input-mask` no longer links on iOS but still does on Android, and that `expo-blur` links on iOS only, were confirmed in seconds by exactly these commands — the only evidence available for them. The commands were improvised; nothing in this checklist asked for them. **Why (PR #457, 2026-10-29):** `--type prebuild` showed no Reminders keys at either commit; `introspect` showed the swap adds `NSRemindersUsageDescription` with Expo's generic "Allow $(PRODUCT_NAME) to access your reminders", the review's main owner question.


**The same applies to claims computed from a bundled asset's own metadata** (fonts, images, sounds the PR adds or swaps). "iOS may pick the wrong weight" is decided by what the file declares, not by the diff: parse the asset's internal metadata in the worktree, read the platform's selection code in `node_modules`, and — when no device or simulator run exists — use the host OS's own engine as a proxy (macOS CoreText is the engine iOS uses). Paste every output and label the result "engine-confirmed, not device-tested"; the device check stays in the untested-surfaces gate. The per-asset recipe lives in the project's own CLAUDE.md (for KindraApp fonts: the "font file's weight comes from inside the file" bullet).

**Why (PR #443, 2026-10-08):** the author wrote "iOS may tie" on three italic faces. All three files declared weight 400 and names ending `-Italic`, which RN's suffix match skips, and CoreText reported identical weight for all three — so every italic resolves to one arbitrary face. That turned a "may" into a "will" before any iPhone test; nothing in this checklist asked for it.
---

#### Tier 1 — Must Pass

**Check 1 — PR description vs diff match.**

Compare the PR's body description to the actual diff. Does the description describe what the code does? Is there scope creep (diff includes changes unrelated to the description)? Are acceptance criteria stated? Is a ticket linked?

FAIL if: description is missing, generic ("fixes stuff"), or describes work that isn't in the diff. WARN if: diff includes unrelated changes beyond the stated scope.

**Author-declared untested surfaces are a named gate, not prose.** Grep the PR body and any linked plan for `not run`, `not tested`, `no access`, `pending QA`, `untested`. For each one, name in the review the platform/path left unexercised and the exact manual steps that must pass before promotion. Honest disclosure is not coverage: it does not become a Tier 1 FAIL, but it MUST appear as a gate the merger cannot skim past. Also grep the raw body (`gh pr view <n> --json body -q .body`) for `<!--` and unfilled template text: a section that promises evidence — screenshots, a screen recording, device logs — with nothing attached is the same kind of gap. WARN, and name what is missing; when that evidence is the only pixel proof of a visual fix, the missing platform joins the gate above. When the diff changes what a person sees (screen text, layout, a new state on a page), the body must say which screen was opened in a browser or on a device, or its first line must read "Not seen in a browser yet", per rule 5 of "Before a pull request counts as ready" in `~/CLAUDE.md`; if it does neither, WARN and add the browser look to the gate above (PR #304, 2026-12-14: the body did neither and the checklist had no step for it — the reviewer found it only by remembering `~/CLAUDE.md`).

When the base is a staging branch (`testflight`, `develop`), scope the verdict: "APPROVE for merge to `<base>` only — NOT cleared for production until `<gate>` passes." That scoping covers gates that block PROMOTION. Also grep the body and plan for `do not merge`, `before merge`, `pre-merge`, `merge condition`, `still owed`, `before this is ready`, `not ready`: if the author's own plan makes something a condition of the merge itself and the PR does not show it met, the verdict is NEEDS DISCUSSION, with the condition quoted (file:line) and the APPROVE it becomes once met — never a scoped APPROVE. The same verdict applies to rule 2 of "Before a pull request counts as ready" in `~/CLAUDE.md`: if `isDraft` is false and the body says a review or anything else is still owed, or the body or plan records a review and later commits had no `code-quality-reviewer` + `test-reviewer` pass, name those commits and state the APPROVE it becomes once they are reviewed or the PR is marked draft (PR #303, 2026-12-15: "still owed before this is ready" on a non-draft PR matched none of the phrases above). **Why (PR #460, 2026-10-29):** the plan said "Do not merge before this passes" about 30+ counted device attempts that were unrun; the rule above, read literally, pointed at "APPROVE for merge to `testflight` only."

**Why (PR #430, 2026-09-27):** the Stripe checkout screen was refactored and verified on Android only; iOS `applePay` and the payment-sheet lifecycle were device-unexercised on an app with no over-the-air rollback. Every check passed, so an unscoped APPROVE would have read as production-ready.

**Why (KindraApp PR #435 round 2, 2026-10-05):** the "Screenshots (Android)" section held the literal `<!-- drag the five screenshots here in the GitHub editor -->` and five filenames, no images; for a text-alignment fix those screenshots were the only proof it looked right. It was spotted by chance — GitHub hides HTML comments when rendering, so only the raw body shows it.

---

**Check 2 — Cross-project ripple.**

For EVERY symbol the PR adds, modifies, or removes (exported functions, types, components, routes, DB columns, API endpoints):

1. List the symbols touched (grep the diff for `export`, `defmodule`, `def `, `class`, route definitions, schema fields).
2. For each one, grep the WHOLE codebase for callers: `grep -rn "symbolName" --include='*.ts' --include='*.tsx' --include='*.ex' --include='*.exs' --include='*.js'`. When the symbol is a module whose name is too common to grep (a default-exported `Button`, `Modal`, `utils`), find importers by the file path's last two segments plus the closing quote (`"/Button/Button'"`), never a longer prefix like `Components/Button/Button'` — that misses every relative import (`'../Button/Button'`). Also grep any path alias and `index` re-export of the module, and paste the importer count.
3. For each caller: does the PR's change still work for that caller? If a function's signature changed, do callers pass the new args? If a field was renamed, do queries still find it?
When the PR moves where a component renders (screen to app root, outside a provider, into a `Modal` or portal), its callers are unchanged but its surroundings are not: walk its import tree at the head SHA for hooks and contexts that need the old surroundings (React Navigation's `useRoute`, `useIsFocused`, `useFocusEffect`, `useNavigationState` throw outside a screen; a `useContext` whose provider is now above or beside it returns the default), check every method destructured from them exists at the new location, and paste the counts. The same applies when the PR moves where a side effect fires (an alert, sign-out, redirect or retry moved from a helper callers opt into to a transport error event, interceptor or provider every request passes): paste evidence both that every request that should still reach it does (the library's source for when that event fires, plus a grep for requests that bypass the shared client) and that no newly covered path can trigger it for an unrelated reason (every backend source of the triggering status at its production branch, compared against the merge-base).
**Why (KindraApp PR #448, 2026-10-21):** the collage popup moved to the navigation root, where `useNavigation()` returns the container ref with no `push`; clearing that took an improvised 209-file import walk that nothing in this check asked for.
**Why (KindraApp PR #453, 2026-10-29):** "Session Expired" moved from `standardizeError` (opt-in per caller) into every request's error handler; safety rested on superagent 8.1.2 emitting `error` on every non-2xx and on a backend 401 grep that found a Twilio status forwarded by `phone_info`, already covered before the PR. Both audits were improvised.

FAIL if any caller would break.

4. Grep WITHOUT `--include` filters as well — `grep -rn "<oldName>" --exclude-dir=node_modules --exclude-dir=.git` — so comments, `docs/*.md`, workflow YAML, and scripts are covered. A rename is not complete when only the compiler-visible references were updated. Hits in historical records — everything under `docs/plans/`, and agent logs such as `.ralph/` — correctly used the old name when written. List their count, do not report them as warnings, and never tell the author a grep "should return nothing" unless the command you hand them excludes those folders (add `--exclude-dir=plans --exclude-dir=.ralph`).

**Why (PR #429, 2026-09-25):** a complete, lint-clean rename still left the old file name in a code comment (`contexts/communities.tsx:1001`) and in `docs/TODO.md:48`. Code-only greps returned zero. Report such hits as Check 14 warnings, not Check 2 failures. On the 2026-09-28 re-review the "should return nothing" grep the first review handed the author returned 98 hits, all in historical plan files (104 in 43 files on `testflight` by 2026-10-29, plus 4 in `.ralph/tool-log.txt`).

**Why (KindraApp PR #435, 2026-10-05):** a change to the shared `Button.tsx` default style touched every importer; the first grep (`Components/Button/Button'`) found 15 of 24 files, and `"/Button/Button'"` found all 24 — nine call sites would otherwise have gone unaudited.

---

**Check 3 — Security scan.**

Scan the diff for:
- SQL injection / Ecto fragment injection (string interpolation into queries)
- XSS (`dangerouslySetInnerHTML`, unescaped user input in JSX)
- Missing authentication/authorization checks on new endpoints
- Secrets / credentials accidentally committed (API keys, passwords, tokens, `.env` contents)
- CSRF protection on new state-changing endpoints
- Sensitive data in logs (passwords, tokens, PII in `Logger` / `console.log`)

FAIL on any finding.

When the diff touches secret handling (env files, deploy secrets, credential guards, key names), also scan the WHOLE repo at the head SHA for the key formats involved — e.g. `git grep -lE '(sk|rk|pk)_live_'` then `git grep -cE ...` per file, so values are never printed into the log. Report hits outside the diff as a separate pre-existing finding (file:line, value redacted, introducing commit from `git log -S`), not as a FAIL for this PR, and recommend rotating the key before redacting the file — git history keeps it.
**Why (PR #2001, 2026-10-23):** a full live Stripe secret key had sat in `docs/DEPLOY_STRIPE_FIX.md` and `docs/STRIPE_FIX_DEPLOYMENT_COMPLETE.md` since `e9a547d5` (2025-11-03); it was found only by an improvised repo-wide grep — the diff-scoped scan could not see it.

---

**Check 4 — No leftover noise.**

Grep the diff for:
- Commented-out code blocks (lines starting with `//`, `#`, `--` that contain code, not English)
- `console.log` / `console.debug` / `IO.inspect` / `dbg()` / `print(` (Python) / `puts` (Ruby)
- `debugger` statements
- `TODO` or `FIXME` without a ticket reference
- `.only(` or `.skip(` in test files (would skip or single-out tests in CI)
- `xit` / `xdescribe` (Jest skip)

FAIL on any finding.

---

**Check 5 — Tests prove behavior.**

For every new test in the diff:
- What specific behavior does it prove? Read the assertion.
- BAD: `expect(response.status).toBe(200)` (proves it didn't crash)
- GOOD: `expect(response.body.donation_amount).toBe(50)` (proves the value was actually used)

Could the implementation be wrong and this test still pass? If yes → FAIL. That question cannot catch fixtures that share the code's assumption. When the diff changes how a server-supplied field is interpreted (a time and its zone, money units, a status value), fetch 2–3 real records read-only from staging, run the head code on them in a scratchpad probe, and compare the output with a human-readable truth in the same record (its description text, the backend's own consumer of that field). Paste the records and the probe output; a mismatch is a FAIL even with every test green.
**Why (PR #452, 2026-10-26):** a formatter that read fake-UTC event times as real UTC passed 2,308 tests because the fixtures encoded real UTC; only running it on three live staging events showed 7:00 PM New York as 2:00 PM. The probe was improvised.

Also: any test that accepts multiple status codes (`status in [200, 422]`) = FAIL (proves nothing).

If the diff contains ZERO tests, Check 5 is FAIL by default — a bug fix with no test leaves the exact regression it fixed unguarded.

Exception — a diff touching only CI workflow YAML or shell scripts, which have no test harness: copy each changed step's `run:` script into the scratchpad, feed its `env:` inputs by hand, and run it once per case the change claims to handle plus at least one near-miss input it should catch but might not. Paste every case's exit code and output; that table is Check 5's evidence, and a near-miss that passes is a finding (Suggestion or FAIL by severity). If the step will read live data on its next run (a secret, a server file), confirm with read-only counts — never printing values — that today's real input passes the new logic.
**Why (PR #2001, 2026-10-23):** the rule above would have failed an untestable deploy-workflow fix. A four-input run (unset / `sk_live_` / `rk_live_` / clean) proved the fail-fast and showed a restricted live key slips past `grep -q "sk_live_"`; `grep -c` on both servers' `.env` showed the next staging deploy would not be blocked. All improvised.

A PR body that pastes green test output is NOT a substitute. Open the test files it names, grep them for the changed symbol/behavior, and paste that grep in your review. Output can be genuine and still prove nothing about this PR. (2026-09-13, PR #415: the body's "TDD proof" was 10 real passing tests from two suites that contained no `bell` assertion at all — the bell could have been deleted outright and every test in the repo would still pass.)

**Run a negative control on the PR's new tests.** In the review worktree, break each behavior the new tests claim to guard (flip a comparison, swap a branch), run ONLY the new test file, and paste which named tests failed; then revert and paste both an empty `git status --porcelain` and the green re-run. Pass `--verbose` to Jest on every control run: Jest prints the per-test ✓/✕ lines only when a single file runs, so a run over two files shows no test names and must be repeated (PR #459, 2026-10-29: all three controls re-run for this). A behavior no breakage can make fail is a smoke test — say so in the review. One green control is not "no breakage": first ask whether your mutation changes behavior at all (another guard may already force the same result), then break the same behavior a second, different way before writing "smoke test"; if the alternative fails, report the green one as an equivalent mutation, not a test gap (PR #436 round 2, 2026-10-05: dropping half of an OR stayed green because an early return elsewhere already covered it; two other breaks of the same file failed 1 and 2 named tests). Finish or isolate every background run (lint, tsc, the baseline suite) before mutating the worktree for the control; results collected while the files were broken are void and must be re-run (PR #438, 2026-10-05: one head lint/tsc pass thrown away for this).

**Why (PR #429, 2026-09-25):** three one-character breakages each failed specific tests (1, then 3 of 14) in seconds, upgrading "the assertions look concrete" into proof. This mirrors the negative-control rule already in `~/Sites/CLAUDE.md` → Testing, which covers repaired tests but not reviewed ones.

**A passing negative control proves the test guards the property the code sets — not that the property fixes the bug.** When the reported defect is positional/visual (something is off-center, overlapping, clipped, invisible), a style-property assertion is only valid if that property is the one that moves the pixels. Build the before/after node trees from the merge-base and head source and compute actual geometry with the platform's layout engine — `yoga-layout` in Node for React Native, a real browser for web — and paste both coordinate sets. `yoga-layout` is not an app dependency: install it into a fresh scratchpad folder (`npm i yoga-layout@3`) and run the script there, never in the review worktree — that worktree's `node_modules` is usually a symlink to another checkout, so an install there silently changes that checkout's dependencies (PR #455, 2026-10-26: the package was missing and the install was improvised). Identical geometry = the PR is a visual no-op = Check 5 FAIL, however green the suite is. Geometry only settles LAYOUT properties (`alignItems`, `alignSelf`, `justifyContent`, margins, padding, width/height, position). Text-rendering properties — `textAlign`, `fontWeight`, `fontFamily`, `fontSize`, `color` — move glyphs inside an unchanged box, which Yoga does not model: identical geometry is expected for them and is NOT a FAIL. Their proof is a device screenshot per platform, attached to the PR; a platform with none becomes an author-declared untested surface and joins the Check 1 gate.

**Why (KindraApp PR #435, 2026-10-01):** the PR wrapped "Forgot Password?" in a `View` with `alignItems: 'center'` and tested exactly that property; the negative control passed. Yoga showed the Text node's left edge at the same x at BOTH commits — only the touch target resized. The real fix was `textAlign: 'center'` on the label. Running the layout engine was improvised; nothing here asked for it.

**Why (KindraApp PR #435 round 2, 2026-10-05):** the corrected fix restored `textAlign: 'center'`, `fontWeight: '500'`, `fontSize: 17` in `Button.tsx`; read literally, the rule above would have failed it for unchanged geometry. The reviewer had to reason past the rule; Android screenshots were the only pixel proof and iOS became the production gate.

---

**Check 6 — Full test suite passes (EVERY suite CI runs, not just the default).**

First, open the project's CI workflow (`.github/workflows/*.yaml`) and its `package.json` scripts to find EVERY test command CI runs. Run ALL of them locally — NOT a subset, no file path argument:
- kindra: `cd kindra && mix test`
- kinlia-web: `cd kinlia-web && yarn test` (`vitest run`; there is no `test:run` script). Its CI runs only `yarn lint` and `yarn build`, so run the vitest suite here anyway, plus `yarn lint` and `yarn build` (PR #303, 2026-12-15).
- kindraapp: `cd kindraapp && yarn test` AND `cd kindraapp && yarn test:expo`

WHY two commands for kindraapp: `yarn test` (jest.config.js) excludes all `*.expo.test.*` files via `testPathIgnorePatterns`; those component tests only run under `yarn test:expo` (jest.expo.config.js). CI's pr-tests workflow runs BOTH. A review that only runs `yarn test` can approve a PR that breaks CI — this happened with PR #394 (a CodeModal placeholder change broke an `.expo.test.` file that no local run ever executed; CI stayed red for weeks before anyone noticed).

If a suite fails, check whether the failure is PRE-EXISTING (fails on the base branch too, without this PR's changes) by checking recent CI runs on the base branch or running the suite on the base branch. A pre-existing failure is not the PR author's FAIL — but report it loudly as a separate finding, because a red baseline hides new breakage.

This applies to WARNINGS too, not just failures — "Jest did not exit", new console noise, and open-handle notices all get the same treatment. And "pre-existing" is a CLAIM: prove it with an isolation run before you write the word. Run the suite (a) with the PR's new/changed test files excluded and (b) with only those files, and paste both outputs.

WHY (2026-09-13, PR #416): the expo suite's "Jest did not exit one second after the test run has completed" warning was proven to live on the base — excluded-run still warned, new-files-only exited cleanly in 3.29s. Without that pair of runs it would have been guesswork, and a previous pipeline shipped a false "pre-existing" claim about an agent-made CardGame.tsx diff.

Refinements to the pre-existing check (PRs #413/#414/#417, 2026-09-13): run the baseline comparison at the MERGE-BASE commit (`git merge-base <base> <head>` — the point where the PR forked), not the base branch tip, so commits landed after the fork cannot pollute the result. Whenever you write "pre-existing", paste the baseline run's output next to the head run's, naming the SHA and the absolute path of the checkout it ran in. A warning you cannot attribute is an unresolved finding — report it as such rather than ignoring it. Also record base-vs-head test counts: the delta is a free cross-check of the PR's claimed new-test count (PR #413: 140 base vs 149 head independently confirmed the claimed 9 new tests).

**Normalize before you diff the two logs.** The base and head runs live in different worktrees, so every warning line carries a different absolute path and the diff is guaranteed dirty for a reason that has nothing to do with the PR. `sed` each run's worktree path to a fixed placeholder (and strip elapsed times) before comparing; only then is an empty diff meaningful evidence of "no new console noise." The same applies to the lint and type-check deltas above. Also strip tokens that change on every run — random request IDs such as `[API REQ #xxxxxxx]` — and stack-frame lines (`    at …`), and before trusting a still-dirty diff, read the differing lines: if they differ only by a run-random value, strip that pattern too and name it in the review. **Why (PR #460, 2026-10-29):** after path and time normalization, the only remaining base/head differences were request IDs and stack frames.

**Why (PR #431, 2026-09-28):** the console-noise comparison looked like new noise until `/tmp/pr-431` and `/tmp/pr-431-base` were normalized out — after which the diff was empty.

Paste the FULL terminal output of every suite. Note each suite's total test count. If a count is far below the project's known total, you ran a subset — re-run.

WHERE to run them: in the isolated worktree from Step 1, install dependencies with the lockfile frozen (`yarn install --frozen-lockfile`) so the deps match CI. To skip the slow install you may symlink `node_modules` from ANY local checkout of the project (e.g. `~/Sites/KindraApp` or `~/Sites/kindraapp-tf-build`) — the safety comes from the proof, not from which folder: BOTH the PR head's `package.json` AND its `yarn.lock` must be byte-identical to the donor checkout's (`shasum` all four files and paste all four hashes in the review; the lockfile matters because it, not `package.json`, determines what is actually installed). If either file differs, or the PR touches `package.json` or the lockfile, you MUST do a real install in the worktree — symlinked deps would no longer be the PR's deps. (PRs #413/#415, 2026-09-13/14: the main checkout was on a different branch with a different dependency list, so the tf-build copy was the valid donor — proven, then used.) A carve-out for non-dependency `package.json` edits (e.g. a prettier config key) was considered and REJECTED on 2026-09-17 — owner decision: the install costs seconds with a warm cache, every exception adds a judgment surface a session can reason itself past, and a from-scratch install doubles as the guaranteed-clean environment that exposed the Sept 2026 stale-`node_modules` false "upstream bug." The rule stays absolute; do not re-propose the exception.

FAIL if any test fails because of this PR. FAIL if you ran a subset or skipped one of the project's suites.

---

**Check 7 — Backwards compatibility.**

If the PR changes an API endpoint, response shape, status code, DB column, or any contract used by the mobile app:
- Will users on old mobile-app versions still work? Mobile app updates are not instant.
- Are old response fields still present, or did the PR remove fields?
- Did the PR change the TEXT of any message a response returns (`result`, `message`, `error`) — including indirectly, by swapping the library that produces it? The apps string-match some of these. Grep KindraApp and kinlia-web (`--exclude-dir=node_modules`) for a distinctive phrase of the old wording and paste the output; any match in app code is a broken client, not a cosmetic change.
- Are there migrations that drop columns the app still reads?

FAIL if the change breaks old clients without a deprecation path.

**Why (KindraApp PR #458, 2026-10-29):** kindra `2f9da99d` (2025-12-21) moved phone verification from Authy to Twilio Verify, and the success message changed from "Verification code is correct." to "Verification successful". The app checked `includes('code is correct')`, so for ten months every correct code was shown to users as a failure. The response shape and status code never changed, so this check as written would have passed it.

---

**Check 8 — No "filter out / hide features" anti-pattern.**

Grep the diff for: filtering, hiding, disabling, or excluding features as a "fix" for missing cross-repo support.

Example anti-pattern: "filter out donations from cart upsell because the cart UI doesn't have amount-entry yet." This is sabotage of features the business sells — NOT a fix. The real fix is a plan in the missing-support repo.

FAIL if found.

---

**Check 9 — No defaulting on user-decision flags.**

Grep the diff and commit messages for: "I picked the safer option," "defaulted to X for now," "going with Path A," or any indication the author defaulted on a decision that should have gone to the product owner.

FAIL if the author resolved a product decision unilaterally without evidence of asking.

**A label is not evidence of asking.** Also grep the diff, code comments, and linked plan for `owner decision`, `owner confirmed`, `owner correction`, `per the owner`, `the user decided`. A plan written in the author's own Claude session calls the author "the owner" or "the user", so these labels alone cannot tell you whether the product owner decided anything. A decision that names the product owner by name passes — "Gina agreed" or "Gina decided (Oct 1)" is enough; no link, message, or document is required, because most decisions here are made in conversation. A decision attributed only to "the owner" / "the user" gets listed in the review under its own heading as "needs Gina's confirmation". This is not a FAIL — the author did surface the decision — but it must not be reported as decided.

**Why (PR #438, 2026-10-05):** four product decisions (never delete the last photo and its alert wording; theme photos don't count; a photo-less profile shows name only; app-side guard only) were labeled "owner decision", alongside "Observed by the owner, reported in the session of 2026-10-01" — the intern's session. The phrase list above would have passed all four.

---

#### Tier 2 — Must Pass

**Check 10 — CI passed.**

Check the PR's CI status: `gh pr view <number> --json statusCheckRollup`. Every check must be `SUCCESS` or `NEUTRAL`. Any FAILURE / ERROR = FAIL.

If CI hasn't run yet, WARN and ask the user to wait for CI before merging.

**"Not yet" and "never" are different findings — distinguish them.** An empty `statusCheckRollup` can mean a run is queued OR that no run was ever created. Run `gh run list --branch <headRefName> --limit 10` and read the workflow's `on:` block; if the trigger matches this PR and still no run exists, say so explicitly and name the likely cause (fork / first-time-contributor approval gate, workflow added after the push, path filter). Then state what must happen for a run to appear (usually a new push, e.g. the conflict-resolution merge commit).
**Why (KindraApp PR #433, 2026-09-29):** `pr-tests.yaml` triggers on `pull_request` to `testflight`, yet zero runs existed for the head branch. "Wait for CI" would have told the merger to wait for something that was never going to arrive; the diagnosis was improvised because nothing here asked for it.

**MERGE-FRESHNESS: a green badge is not a green merge.** CI proved the PR against the code it FORKED FROM — the base branch has kept moving since. In every review (including the unchanged-PR short-circuit in Step 1), run a practice merge against the base branch's CURRENT tip:

```bash
git fetch origin <base>
git merge-tree --write-tree origin/<base> <head-sha>
```

(Non-zero exit / conflict markers in the output = conflicts. On older git without `merge-tree --write-tree`, do a throwaway `git merge --no-commit --no-ff` in a detached temp worktree and abort it.) Report how many commits the base has advanced since the PR forked (`git rev-list --count <merge-base>..origin/<base>`). Conflicts = FAIL — the PR cannot merge as-is. A clean practice merge with a much-moved base is a PASS with the advance count noted, so the merger knows the tested-against code and the merged-into code differ.

**Why (PR #415, 2026-09-14):** `testflight` had advanced 12 commits while the PR sat open. The badge was green against the fork point; nothing in this checklist required proving it still merged cleanly against the branch as it exists today. The reviewer did the practice merge on their own initiative — this makes it mandatory.

---

**Check 11 — PR not from a protected branch.**

The PR's head branch (`headRefName`) must NOT be one of: `main`, `master`, `staging`, `testflight`, `production`, `prod`, `release`. Work must happen on a feature branch and be merged BACK to a protected branch — never the other way.

FAIL if the head branch is protected.

---

**Check 12 — Migration / data change rollback safe.**

If the PR includes any file under `priv/repo/migrations/` (Elixir), `prisma/migrations/`, `db/migrate/` (Rails), or similar:
- Is there a `down` / `rollback` step?
- Does the migration drop columns or tables (irreversible data loss)?
- Are there backfill scripts? Are they safe to re-run?

FAIL on irreversible migration without explicit acknowledgment in PR body. WARN on missing rollback step.

---

**Check 13 — Commit hygiene.**

Look at the PR's commit list (`gh pr view <number> --json commits`):
- No `wip`, `fix`, `update`, `changes`, `asdf` commit messages (need to be squashed).
- Each commit message describes WHY the change, not just WHAT.
- No commits over 1000 lines (suggests bundled unrelated changes — should be split).

WARN on bad hygiene. Before recommending a merge method, grep the linked plan and the repo's CLAUDE.md (`grep -n -iE 'merge commit|squash|rebase|revert|pr merge'`); if either names one, tell the merger to use that method and do not recommend another. Otherwise recommend squash-on-merge.
**Why (KindraApp PR #448, 2026-10-21):** the plan's rollback (GitHub's Revert button, `git revert -m 1`) works only on a merge commit and its release section forbade squash; the line above used to say "Recommend squash-on-merge" unconditionally, and the conflict was caught only by an improvised read of the plan.

---

#### Tier 3 — Informational

**Check 14 — Documentation updated.**

If the PR changes a public API, configuration, or developer-facing behavior, the relevant README / inline docs / CHANGELOG should be updated. Grep the diff for changes to `.md` files, `README*`, `CHANGELOG*`, `/docs/`.

WARN if a contract changed but no docs touched. Not a hard FAIL.

Also grep the diff's ADDED comment lines for file:line cites (`grep -nE '^\+.*(//|#|\*).*[A-Za-z0-9_]+\.(tsx?|jsx?|exs?):[0-9]+'`). Each one is a Suggestion for the author: cite by a unique searchable phrase instead, per "Citing Other Code From a Comment" in `~/Sites/CLAUDE.md` — and check it at the head, since the PR may already have moved the line.
**Why (PR #439, 2026-10-05):** a new comment in `Event.tsx` cited `notificationsHandler.ts:379`; the same PR's own edit had moved that call to line 382 before merge.

---

**Check 15 — Reviewable size.**

`additions + deletions` from the PR metadata. If > 500 lines, WARN — large PRs are hard to review well and likely bundle unrelated changes. Recommend splitting.

Not a hard FAIL.

**Split the size number into code and docs, and read large docs-only files in a targeted way.** Report reviewable code lines separately from documentation lines. For a docs-only file over ~500 lines: read its header/status block, grep it for status and QA markers (`READY`, `NOT RUN`, `QA`, `TODO`, `DONE`), include it in the Check 3 secret scan — and do NOT read the body line by line. Say precisely that in "What I read this session", naming the line ranges you did read. (This is the one sanctioned exception to the "read in full" line in the output template.)

**Why (PR #430, 2026-09-27):** 4,426 of 4,815 lines were docs (a 4,273-line plan) around 375 lines of reviewable code. The targeted read cost minutes and found the actual defect — the plan's status header still instructed the next reader to re-review it as not-ready, weeks after the code shipped and Android QA passed.

---

### Step 3 — Write the review

Save to: `/tmp/pr-review-[number]-round[N].md`, where N is this review's round for this PR: 1 for the first review, otherwise one more than the highest existing `/tmp/pr-review-[number]-round*.md` (or one more than the round named in the last posted review comment, if the files are gone). Never overwrite an earlier round's file. (Or print to the conversation if the user prefers — ask if unsure.)
**Why (PR #452, 2026-10-29):** rounds 2 and 3 were both saved to `/tmp/pr-review-452.md`; round 2's findings survived only because they were copied aside by hand. A later round has to be compared against the earlier one, so each round keeps its own file.

### Step 4 — Lessons (after the review is delivered; never blocks completion)

After presenting the review (and posting it to GitHub if the user asked):
1. Get the repo name from `git remote get-url origin` (`kindra`, `KindraApp`, or `kinlia-web`) and the branch from `git branch --show-current`. Launch the `lesson-learner` agent in PROPOSE mode with: the review file path, the PR number, the repo path, repo name, branch, and a one-paragraph summary of the review (verdict, notable findings, anything the checks missed or the human corrected).
2. If it proposes nothing and carried over no waiting lessons, say "No lessons this run" and finish.
3. Otherwise launch the `lesson-evaluator` agent with: the proposal file path, the repo path, repo name, and branch. It checks every lesson against all three repos and every rule file — and against the bar that a lesson must improve the process, not just add a rule — and writes an evaluation file next to the proposal.
4. **Apply without asking.** Re-launch `lesson-learner` in APPLY mode with the proposal path, the evaluation path, and, as the approved numbers, every lesson (or split part) the evaluator did NOT mark DROP and did NOT mark **Owner decision needed: yes**. The owner's standing approval covers these. Then tell the owner what was added: one plain line per lesson saying where it went, and the commit.
5. **Ask only about lessons that need the owner.** If any lesson is marked **Owner decision needed: yes**, show only those, each in plain words with the one-line reason it needs her, and ask in plain text: "Apply these? (e.g. 'apply 2', or 'skip')". This ask comes after the run is already reported complete, so it never holds up the work. On approval, re-launch `lesson-learner` in APPLY mode for those numbers. List dropped lessons in one line; they are not applied unless the owner names them.
   **Why (2026-11-28, owner decision):** on the kindra clear-purchase-errors cascade, the lesson-evaluator finished in 3 minutes, then the run waited 3.5 hours on "Apply the recommendations?" for lessons the evaluator had already judged keep-as-written. The owner: apply what the evaluator recommends, and stop only when her decision is actually needed.
6. On 'skip' or no reply, do nothing — both files remain on disk (`/tmp/pr-review-[number]-round[N]-lessons.md` and its `-evaluation` file). If the evaluator errors, say so and show the learner's own proposals with "Apply any of these? (e.g. 'apply 1 and 3', or 'skip')". If the learner errors, say so and finish normally. Neither failure changes the review verdict.

## Output Format

```markdown
# PR Review — #[number]: [PR title]

## What I read this session
- PR metadata: `gh pr view [number]` — pulled
- PR diff: `gh pr diff [number]` — read in full (docs-only files over ~500 lines: targeted read per Check 15, with the line ranges actually read stated here)
- Files I opened in this repo: [list with paths]
- Test output: ran `[command]` — full output pasted below

## Verdict: APPROVE / REQUEST CHANGES / NEEDS DISCUSSION

- APPROVE = all Tier 1 + Tier 2 checks PASS. Tier 3 may have WARN.
- REQUEST CHANGES = any Tier 1 or Tier 2 check is FAIL.
- NEEDS DISCUSSION = the PR has a legitimate trade-off the author should explain (e.g., a Tier 2 WARN that may be acceptable).

## Summary
[2-3 sentences: what does the PR do, is it safe to merge, what's the biggest concern?]

## Checklist Results

| # | Check | Tier | Result | Notes |
|---|---|---|---|---|
| 1 | PR description vs diff | 1 | PASS / FAIL / WARN | [specifics] |
| 2 | Cross-project ripple | 1 | PASS / FAIL | [callers checked + verdict] |
| 3 | Security scan | 1 | PASS / FAIL | [findings] |
| 4 | No leftover noise | 1 | PASS / FAIL | [findings with file:line] |
| 5 | Tests prove behavior | 1 | PASS / FAIL | [weak tests] |
| 6 | Full test suite passes | 1 | PASS / FAIL | [count + result] |
| 7 | Backwards compatibility | 1 | PASS / FAIL / N/A | [breaks if any] |
| 8 | No "hide features" anti-pattern | 1 | PASS / FAIL | [findings] |
| 9 | No defaulting on flags | 1 | PASS / FAIL | [findings] |
| 10 | CI passed | 2 | PASS / FAIL / PENDING | [CI status] |
| 11 | Not from protected branch | 2 | PASS / FAIL | [head branch] |
| 12 | Migration rollback safe | 2 | PASS / FAIL / N/A | [migration details] |
| 13 | Commit hygiene | 2 | PASS / WARN | [issues] |
| 14 | Documentation updated | 3 | PASS / WARN / N/A | [docs touched] |
| 15 | Reviewable size | 3 | PASS / WARN | [line count] |

## Failed Checks — Specific Issues

[For each FAIL, give file:line + actual content + what to fix:]
- **Check N — [name]**: [file:line] — `[actual code or output]` — Fix: [specific action]

## Test Run Output (MANDATORY — full output, no summary)

```
[paste the complete terminal output here]
```

## Suggestions for the Author

[Friendly, specific suggestions beyond hard FAILs. Tier 3 warnings + tone advice for interns. Be kind but specific.]
```

## Rules

- **NEVER use memory.** Every claim comes from the PR diff or a file read in this session. Quote, don't paraphrase.
- **NEVER approve without running the tests yourself.** "The PR's CI passed" is not enough — run every test suite CI runs, locally (see Check 6). CI catches some things; you catch others.
- **NEVER approve without checking every changed symbol's callers.** Cross-project ripple is the #1 source of intern PR bugs.
- **Be specific in failures.** "Security issue" is not enough — "SQL injection at `src/foo.ts:42` via string interpolation into the query" is.
- **Be kind in tone.** This is for interns. Lead with what's good, then flag what needs to change. Don't pile on.
- **Don't approve with TODOs.** If you find ANY Tier 1 or Tier 2 FAIL, the verdict is REQUEST CHANGES. No "approve but please fix X next time."
- **Confirm memory compliance at the top of the review.** "I read the following in this session" — the user must see the evidence trail.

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
