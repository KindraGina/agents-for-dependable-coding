# Cross-repo plans: one piece of work, all its repos, one run

**Status:** DRAFT, waiting for the owner's approval. Nothing in the skills or agents has been changed.

## The Human's Words

1. "I want to stop pasting thing. I want to move to working on three repos at once." (Gina, 2026-12-22)
2. "Now let's move toward doing everything together and not in separate repo." (Gina, 2026-12-22)
3. On the paste that starts a run in a fresh terminal: "we can keep the /intent-check pasting." (Gina, 2026-12-22)
4. "why couldn't the three repo path keep all the whys from the other repos?" (Gina, 2026-12-22)

After this change, is the human's sentence true? **Not until the first trial run passes** (Step 2 below). Editing the skills alone does not make it true.

## In everyday words

Today a plan belongs to one repo, and a run may not touch any other repo. Work that needs the
backend (kindra), the website (kinlia-web) and the app (KindraApp) becomes two or three plans in
two or three terminals, and the owner carries notes between them.

After this change, one plan can cover every repo the work needs. One run builds all of it. The
run makes its own private working copy of each repo, so it cannot disturb another terminal. It
ends with one report and one pull request per repo, with the merge order stated. Work that
touches one repo runs exactly as it does today.

Every existing rule and "Why" note stays. The one rule that changes is "a run never leaves its
launch repo". It becomes "a run never works outside its own private working copies".

## What is wrong today

The one-repo rule was added after the July 2026 tag-taxonomy incident: a run launched in kindra
created a branch and edited files in the shared kinlia-web folder while another terminal was
working there. The rule fixed that by forbidding the second repo. The cost since then:

- kinlia-web PR #311 (2026-12-15 to 12-16): a note carried between terminals lost "not yet
  decided by the owner", and lifetime memberships were hidden from buyers.
- kindra PR #2168 (2026-12-14 to 12-17): the backend half merged and no website screen used it.
- No reviewer ever sees both halves, so nobody checks that they match before staging.

The real danger in July was editing a folder another terminal was using. A private working copy
per repo removes that danger without forbidding the repo.

## The design

### 1. The run's own working copies (replaces "launch repo")

At the start, the run creates one git worktree per repo the plan names, all on the same branch
name, each from that repo's staging branch:

| Repo | Main folder (never edited by a run) | Run's working copy | Staging branch |
|---|---|---|---|
| kindra | `~/Sites/kindra` | `~/Sites/kindra-worktrees/<name>` | `develop` |
| kinlia-web | `~/Sites/kinlia-web` | `~/Sites/kinlia-web-worktrees/<name>` | `staging` |
| KindraApp | `~/Sites/KindraApp` | `~/Sites/KindraApp-worktrees/<name>` | `testflight` |

The list of working copies is "the run's folders". The boundary rule in every skill and agent
becomes: **no branch, edit, test or git command outside the run's folders, and never in a main
folder.** A path that is in one of the three repos but not in the run's folders is still a
defect, exactly as a path in another repo is today.

### 2. The plan format

- `## Target` lists each repo: its working copy path, branch, and staging branch.
- `## Proposed Changes` has one `### <repo>` part per repo. Tests are listed per repo.
- `## Verified References` are grouped per repo, each pinned to that repo's commit.
- **New: `## Where The Repos Meet`.** One entry for each thing one repo sends and another reads
  (an endpoint, a field, a link). Each entry pastes both sides: the code that sends it and the
  code that reads it, with the exact names. This is the section the join check reads.
- **New: `## Merge Order`.** Which pull request is merged first, and one sentence on what a real
  person sees after each merge while the later ones are still unmerged.
- `## Cross-Repo Dependencies` remains, but only for work in a repo the plan does NOT build.
- The plan file lives in the repo that is merged first. Each other repo's working copy gets a
  short pointer file in `docs/plans/` with the same name, giving the plan's path and pull
  request.

A plan that names one repo is written and checked exactly as today.

### 3. Building: one coder per repo, in merge order

The plan-coder keeps its rule "work only inside the folder you were given". The pipeline launches
it once per repo, in merge order (normally kindra, then kinlia-web, then KindraApp), each time
with that repo's working copy as its folder and that repo's part of the plan as its scope. It may
READ the other working copies (to see what the backend now sends) and may never write to them.
This keeps every lesson in the plan-coder's file as it is.

### 4. Reviewing: per repo as today, plus one join check

- Code review, test review and the verification auditor run per repo, unchanged, each in that
  repo's working copy.
- **New join check**, run once after the per-repo code reviews pass, by one
  `code-quality-reviewer` given every working copy's diff together and the plan's `## Where The
  Repos Meet`. It answers three questions, with file and line:
  1. For each entry, does the sending side send exactly what the reading side reads (names,
     shape, when it is absent)?
  2. Does any screen actually send the request the backend half was built for? (If none does,
     the human's sentence is not true: rule 2 of "What the human says is how it works".)
  3. Following `## Merge Order`, is each merge safe while the later ones are unmerged? (The
     owner merges them minutes or days apart.)
- `/finalize-plan` Check 7 changes from "Single-repo only" to "Every file is inside one of the
  run's folders, and `## Where The Repos Meet` pastes both sides of every entry".
- The plan reviewers' "SINGLE-REPO ENFORCEMENT" and the pipeline's "SINGLE-REPO RE-CHECK after
  every revision" become the same check against the run's folders. A revision that adds a repo
  the plan's `## Target` does not list is still an automatic NEEDS CHANGES: only the human adds a
  repo.

### 5. Tests

Each repo's full suite runs once in its own working copy, under the existing 45-minute rule. The
report gives one line per repo.

### 6. Saving the work

- One commit set, one push and one pull request per repo, each into that repo's staging branch.
  Each pull request's first lines name the others and state the merge order.
- **If any repo's part fails its final check or the join check:** the parts that passed are
  still pushed and opened, but every pull request is a **draft** whose first line says which
  part failed. Nothing is called ready until all parts pass.
- Never merged by the run; never a production branch. As today.
- One Work Board card for the whole piece of work, listing every pull request.

### 7. Looking at it once

- Website change: one look in a browser, as today.
- App change: one look in the iOS simulator. Verified possible on 2026-12-22 (see Verified
  References).
- **NOT verified:** whether the website dev server and the app can be pointed at the run's own
  kindra working copy running locally. Until that is proven, the joined result (new screen
  talking to new backend) cannot be seen before the backend half is on staging. In that case the
  report says "The two halves have not been seen working together yet" and gives the staging
  check to run after the first merge. This is the first thing Step 2 tries.

### 8. The Final Report

Same sections. "Is the human's sentence true for people now?" is answered once, across all
repos. "Result of each stage", "Tests" and "Saved" have one line per repo. A new line, "Merge
order", tells the owner which pull request to merge first and what people see after each merge.

### 9. What does not change

- "The terminal that wrote the plan never runs it" and `/intent-check` (her words, item 3).
- No merging, no production branches, no AWS commands without a per-command yes.
- The human's-word rule, the nothing-rare rule, the plain-language and no-shorthand rules.
- A one-repo plan and a one-repo run.

## Files that change

Skills: `plan`, `finalize-plan`, `quick`, `pipeline-light`, `cascade-light`, `pipeline`,
`cascade`, `waterfall`, `critique`, `review-code`, `verify`, `pipeline-audit`, and (wording only)
`wrap`, `next`, `intent-check`, `overview`, `board-sync`.

Agents: `plan-creator`, `plan-coder`, `plan-reviewer`, `plan-reviewer-2`, `plan-reviewer-3`,
`code-quality-reviewer`, `code-quality-reviewer-2`, `test-reviewer`, `test-reviewer-2`,
`verification-auditor`.

Rules files: `claude-md/home/CLAUDE.md` (the decision is already recorded there as "NOT BUILT
YET"; that label is removed when Step 4 is done).

Read in full so far: `quick`, `wrap`, `intent-check`. Read in part: `cascade`, `cascade-light`,
`waterfall`, `pipeline`. Found by search only: everything else. Each file is read in full before
it is edited.

## Steps

1. **`/quick`, the plan format and `/finalize-plan`.** `/quick` gains the per-repo working
   copies, per-repo tests, the join question added to its one reviewer, and one pull request per
   repo. Its size limit stays about 300 lines of app code in total across repos. `plan-creator`
   and `finalize-plan` gain the new plan format.
2. **Trial 1.** One small real change that needs kindra and kinlia-web and moves no money, run
   with the new `/quick`. Also tries pointing the website at the local kindra working copy
   (design item 7). Whatever goes wrong is fixed in the skill, with a dated "Why" note, before
   Step 3.
3. **`/pipeline-light`, `/cascade-light`, `plan-coder`, one of each reviewer, and
   `verification-auditor`.** Then **Trial 2**: a medium change with `/cascade-light`, including
   KindraApp and one look in the simulator.
4. **`/pipeline`, `/cascade`, `/waterfall`, `/critique` and the second and third reviewers.**
   Remove "NOT BUILT YET" from the home rules file.
5. **Wording.** `/wrap`, `/next`, `/intent-check`, `/overview` and `/board-sync` stop writing
   "paste this in a kindra terminal" for work a cross-repo run can do, and offer to do it.

Each step is committed and pushed to `origin main` on its own.

## What must stay the same

- A run never edits a main folder or another terminal's working copy (the July 2026 lesson).
- Only the human adds a repo to a plan; a reviewer or a revision cannot.
- Every "Why" note already in the skills and agents.
- One-repo work behaves exactly as today.

## How each step is checked

- After each step, a search of the edited files for the old wording (`LAUNCH REPO`,
  `SINGLE-REPO`, `Repo containment`, `confined to the repo`, `Single-repo only`) returns no line
  in a file that step claims to have changed. The search and its output are pasted in the
  commit message.
- A one-repo plan is run through the edited `/finalize-plan` and must get the same verdict as
  before the edit.
- The trials in Steps 2 and 3 are the real test. A trial passes when the report's "Is the
  human's sentence true for people now?" is Yes, each repo's suite passed in its own working
  copy, no main folder shows a change in `git status`, and the pull requests name each other.

## Not decided by owner (Claude's choices; say if any is wrong)

- The plan file lives in the repo that is merged first.
- If one part fails, the passing parts are opened as draft pull requests instead of being held
  back.
- One coder per repo in merge order, instead of one coder across all repos.
- KindraApp joins at Step 3, after one two-repo trial, not at Step 1.

## Verified References

All commands run 2026-12-22 in `~/claude-pipeline-agents` at commit `56407df` unless stated.

### Where the one-repo rule is written today
Command: `command grep -nE "SINGLE-REPO|REPO BOUNDARY|Repo containment|confined to the repo|Check 7 — Single-repo|plan step that targets another repo|against this repo and branch|SCOPE WARNING|LAUNCH REPO" skills/*/SKILL.md agents/*.md | cut -c1-118 | sort`
Raw output:
```
agents/plan-coder.md:143:- **REPO BOUNDARY: Before starting, run `pwd` and `git remote -v` and `git branch --show-curr
agents/plan-coder.md:144:  - **A plan step that targets another repo is a PLAN DEFECT, not an instruction.** This incl
agents/plan-coder.md:145:  - **Why this rule exists (July 2026 tag-taxonomy incident):** a backend plan's Pipeline Rou
agents/plan-creator.md:113:All file references and verifications MUST be against this repo and branch. Do not referenc
agents/plan-creator.md:231:- **REPO BOUNDARY: Before starting, run `pwd`, `git branch --show-current`, and `git remote
agents/plan-creator.md:234:- **SINGLE-REPO PLANS ONLY: A plan MUST only contain changes for the repo it lives in. If y
agents/plan-reviewer-2.md:196:- **SINGLE-REPO ENFORCEMENT — a cross-repo step in the plan is an automatic NEEDS CHANGE
agents/plan-reviewer-3.md:213:- **SINGLE-REPO ENFORCEMENT — a cross-repo step in the plan is an automatic NEEDS CHANGE
agents/plan-reviewer.md:212:- **SINGLE-REPO ENFORCEMENT — a cross-repo step in the plan is an automatic NEEDS CHANGES.
skills/cascade-light/SKILL.md:135:**The pipeline is confined to the repo this cascade was launched in.** If the pipeli
skills/cascade-light/SKILL.md:198:9. **Repo containment.** The cascade and everything it invokes run entirely inside t
skills/cascade/SKILL.md:174:**The pipeline is confined to the repo this cascade was launched in.** If the pipeline (or
skills/cascade/SKILL.md:303:9. **Repo containment.** The cascade and everything it invokes run entirely inside the rep
skills/finalize-plan/SKILL.md:149:**Check 7 — Single-repo only.**
skills/pipeline-light/SKILL.md:206:  - **SINGLE-REPO RE-CHECK — mandatory after EVERY revision.** The finalize-plan si
skills/pipeline-light/SKILL.md:214:- Prompt: "You are the plan-coder agent. Implement the approved plan at [plan-path]
skills/pipeline-light/SKILL.md:345:- **REPO BOUNDARY — THE PIPELINE NEVER LEAVES ITS LAUNCH REPO.** The `pwd` recorded
skills/pipeline-light/SKILL.md:358:- **PLAN-CODER PROMPTS MUST INCLUDE THE SCOPE WARNING.** Every prompt you send to t
skills/pipeline-light/SKILL.md:59:**The `pwd` output is this run's LAUNCH REPO.** Every branch, file edit, test run, a
skills/pipeline/SKILL.md:264:  2. **SINGLE-REPO RE-CHECK — mandatory after EVERY revision.** The finalize-plan single-
skills/pipeline/SKILL.md:276:- Prompt: "You are the plan-coder agent. Implement the approved plan at [plan-path]. Read
skills/pipeline/SKILL.md:45:**The `pwd` output is this run's LAUNCH REPO.** Every branch, file edit, test run, and git
skills/pipeline/SKILL.md:488:- **REPO BOUNDARY — THE PIPELINE NEVER LEAVES ITS LAUNCH REPO.** The `pwd` recorded at st
skills/pipeline/SKILL.md:507:- **PLAN-CODER PROMPTS MUST INCLUDE THE SCOPE WARNING.** Every prompt you send to the pla
```

### The finalize check that rejects a cross-repo plan
Command: `sed -n '149,152p' skills/finalize-plan/SKILL.md`
Raw output:
```
**Check 7 — Single-repo only.**

Every file in `## Proposed Changes` must be in the current repo (match the plan's `## Target` repo path). Cross-repo work goes in a separate `## Cross-Repo Dependencies` section (informational only — the plan-coder MUST NOT act on it).

```

### Where each repo's main folder is
Command: `for r in ~/Sites/kindra ~/Sites/kinlia-web ~/Sites/KindraApp ~/kindra ~/kinlia-web; do echo "${r}: $(git -C ${r} rev-parse --git-dir 2>&1 | head -1) $(git -C ${r} remote get-url origin 2>&1 | head -1)"; done`
Raw output:
```
/Users/ginalevy/Sites/kindra: .git git@github.com:KindraConnect/kindra.git
/Users/ginalevy/Sites/kinlia-web: .git git@github.com:KindraConnect/kinlia-web.git
/Users/ginalevy/Sites/KindraApp: .git git@github.com:KindraConnect/KindraApp.git
/Users/ginalevy/kindra: /Users/ginalevy/.git error: No such remote 'origin'
/Users/ginalevy/kinlia-web: .git git@github.com:KindraConnect/kinlia-web.git
```
`~/kinlia-web` is a second checkout of the website and `~/kindra` is not a repo of its own. NOT
verified: which worktree folders already exist beside `~/Sites/` for each repo, and whether the
table in design item 1 matches the names in use. Check with `git worktree list` in each repo
before Step 1.

### An agent can see the app in the iOS simulator
Run 2026-12-22 from a Claude Code terminal, main session. Commands, in order:
`xcrun simctl boot 4F7EA320-B110-408D-8564-1DF1C3EE09E9` (iPhone 17 Pro);
`xcrun simctl launch <device> life.kinlia.dev`;
`npx expo start --dev-client --port 8081` in `~/Sites/KindraApp` (branch `Eventtags`);
`xcrun simctl openurl <device> "kinlia://expo-development-client/?url=http%3A%2F%2Flocalhost%3A8081"`;
a Maestro flow that taps "Open"; `xcrun simctl io <device> screenshot`.
Raw output (Metro log and Maestro):
```
iOS Bundled 13516ms index.ts (4472 modules)
Tap on "Open"... COMPLETED
Assert that "DEVELOPMENT SERVERS" is not visible... COMPLETED
```
The screenshot showed the Kinlia People screen ("Sorry, no more people meet your current
preferences.", tabs Events / Communities / Home / People / Convos). NOT verified: a subagent
doing the same, and signing in inside the simulator (the app was already signed in).
