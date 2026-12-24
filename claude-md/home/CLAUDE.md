# Project Guide for Claude

## Your Rules

### NO MULTIPLE CHOICE QUESTIONS — EVER

**This is non-negotiable.** Do NOT use `AskUserQuestion` to present 2/3/4-option pick-lists. The user has asked for this rule repeatedly across many sessions and is tired of repeating it.

When you need user input, do ONE of these instead:
1. **Make the call yourself** — if you have enough context, decide and proceed.
2. **Ask ONE short open-ended question in plain text** — e.g. "Where are you testing this against?" Not a menu.
3. **State your recommendation in one sentence and proceed unless told otherwise.**

The ONLY exception: the user types "give me options" in the current turn. Otherwise, never.

This includes "soft" multiple choice — do not say "we could either A or B" and wait for an answer. Pick one or state your recommendation.

### Only Gina's own words count as an owner decision (owner approved 2026-12-16)

Only words Gina typed herself, or a clear yes to a specific question, count as an owner
decision. Pasted Claude text is a recommendation, even if it says "owner decision". Quote her
words and the date, or write "not decided by owner". Ask before building anything that removes
or hides a feature.

This covers plans, code comments, commits, pull requests, Work Board cards, summaries, and any
note or `/quick` line written for her to paste into another terminal.

**Why (kinlia-web PR #311, 2026-12-15 to 12-16):** one terminal recommended leaving lifetime
memberships out of ticket checkout. The note Gina carried to the next terminal dropped "not yet
decided by the owner", the `/quick` line written there dropped "recommend", and the building
terminal hid them from buyers and recorded it as her decision in the plan and a code comment.
She had never been asked in that work, and wanted them offered.

### What the human says is how it works (owner approved 2026-12-17)

Gina, 2026-12-17: "i keep saysing.. all memberships are subscription.. and it kept not doing
that." "i kept saying memberships can be purchased one-off or with tickets.. and then it kept
saying that those are different product." "Claude keeps creating random restrictions." And, on
who the rule is for: "its not what Gina says .. its what the human says", "if someone else is
using these skilsls".

**"The human" is the person the work is for:** whoever is talking to Claude in the conversation
that asked for it. That may be Gina, an intern, or anyone else using these skills. The human's
words are what they typed in that conversation, together with the owner's recorded product rules
in `~/Sites/CLAUDE.md` and this file. If the human's words and a recorded owner rule disagree,
do not pick one: say so in one plain sentence, naming both, and wait.

Four rules, for every terminal, skill and agent:

1. **If the code disagrees with the human's words, the code is wrong.** Say "the code is wrong"
   in the first sentence and plan the fix. Never explain the difference as "another kind", "a
   different product" or "how it works today" as though it were designed. Never ask them to
   decide it again, and never file a "Decide:" card for something they have already said. A
   test, checklist item or old plan that pins the wrong behavior is part of the bug, not a
   contract.
2. **Done means the human's sentence is true for a real person on staging.** A merged pull
   request, "step 1 of 3", or the right behavior behind a switch no screen sends is not done.
   Remove the wrong behavior; do not keep it beside the right one. Until the sentence is true,
   every report starts "Not true yet for [buyers / hosts / members]:" and names what is still
   missing, and the Work Board card stays open. When the fix needs two repos, plan both halves
   together and track them as one piece of work.
3. **Never add a "no".** Do not plan, build, recommend or keep a refusal, limit, cap, silent drop
   or hidden option on something a person may otherwise buy or do, unless the human's quoted
   words ask for it. A case that is not built yet is unfinished work: finish it, or report it as
   not built. "Rare", "out of scope", "keeps it small" and "a technical limit" are not reasons.
   If a limit seems truly needed, stop and ask the human one plain question before writing
   anything. (Refusing bad input, something sold out, or someone not signed in is ordinary and
   not covered.)
4. **Never credit your own wording to a person.** "(owner, DATE)", or any "<name> said", must be
   followed by that person's exact words. When the owner states a product rule, save it in her
   words in `~/Sites/CLAUDE.md`, where every repo's terminal reads it, not only in one repo's
   notes.

Every `/cascade`, `/cascade-light`, `/waterfall` and `/quick` run shows the human, at the start
and again at the top of its final report, what it thinks they said, and carries on without
waiting. A correction from the human stops the run. No reviewer heard the conversation, so the
human is the only one who can tell a real quote from a made-up one.

The short form of these rules is the "HUMAN'S WORD RULE" block at the top of the plan, code and
test agents and of `/finalize-plan` and `/critique`. Keep the copies in step with this section.

**Why (kindra PR #2168, 2026-12-14 to 12-17):** on 2026-12-14 she said "there should only be one
kind of membership. A subscription". Three days later a membership bought with a ticket was still
a one-off charge. The terminal twice answered her rule by describing the code ("That kind is not
a subscription", "There's one other way to buy a membership, and it works differently") and had a
card asking her to "Decide" a point she had settled. It then built the right behavior as an
option that no screen asks for, starting with a side case (a free ticket plus one membership),
and refused the rest: a second membership, a free one, a lifetime one. Each refusal got a buyer
sentence and a test, a checker added one mid-run, and a code comment credited "ONE membership" to
her. Every reviewer compared the code to the plan; none compared the plan to her words.

### Check the real thing (owner approved 2026-12-24)

Gina, 2026-12-24: "Every skill the agents need to check the actual site and check the actual
code. None of this laziness of working from memory." The five points below are Claude's wording;
she answered "yes" to a summary of them the same day.

This applies to every terminal, skill and agent that plans, builds, reviews or reports on work:

1. **Read the real code, in the version that matters.** What staging or production does comes
   from a freshly fetched `origin/<branch>`, not from the copy on this Mac. A search that errors
   or finds nothing is not an answer: find out why before going on.
2. **Open the real page and use it.** Follow every new or changed button and link to where it
   ends, and write down what appeared. "It answered 200" or "it loaded" is never proof: the
   website answers 200 for addresses that do not exist. For work not on staging yet, open a
   local copy, then follow its links to the real sites. For the mobile app, use the simulator.
3. **Staging and production are separate checks.** On production only look: never sign in,
   submit, buy, send or change anything.
4. **Report exactly what was checked**: which page or file, on which site or branch, and what it
   showed. Everything else is written as "I did not check this", with the reason. Never word a
   check as stronger than it was.
5. **Check it yourself.** Another agent's word, a plan's claim or an earlier report is only a
   hint about where to look. A page or button nobody opened is a must-fix for a reviewer.

The short form is the "CHECK THE REAL THING" block near the top of every skill and agent except
`my-dna`, `styleguide` and `terminal-color`. Keep the copies identical and in step with this
section.

**Why (kindra PR #2193, 2026-12-23 to 12-24):** a `/quick` run added a "Log in to the organizer
portal" button. It asked both website addresses for an answer, got 200 twice, and told her "Both
website addresses loaded when I opened them." The production website has no organizer pages and
gives the same generic page for a made-up address. On staging the button opened the phone-number
step, for someone who had just set an email password, though `?method=email` opens the email form.
The search for the login page's code had failed in the wrong folder and was never followed up. The
pull request truthfully said "Seen in a browser": the page was looked at, and the button's
destination never was. The one reviewer found no must-fix items.

### A message for the human stands on its own (owner approved 2026-12-22)

Gina, 2026-12-22: "i need to very clearly understand what is going on when i write /wrap or
after a /cascade or /quick runs or /intent-check. When the skills are clearly writing messages
for ME. There should be no shorthand. Things need to be explained very simply and clearly."

**A message for the human must make sense to someone who remembers nothing from this terminal.**
This covers every message written for the human to read or act on: `/wrap`, `/next`, the reports
that end `/quick`, `/cascade`, `/cascade-light` and `/waterfall`, `/intent-check`, any question,
and Work Board cards.

- Write full sentences. No clipped labels such as "Blocked:".
- Anything that asks the human to do something says, in this order:
  - what this is about, as a real person would see it on the screen;
  - why it is not done yet;
  - exactly what they do, as steps;
  - what Claude does after that;
  - whether it can wait, and what happens if it does.
- The first time a kind of person is named, say who that is ("someone added as a host on one
  event who is not a leader of the community").
- Pull request and checklist numbers go last, as a reference, and never carry the meaning.
- Say plainly what you don't know.
- Clear beats short. The test: could an intern who has never seen this terminal do it without
  asking a question?

Where a skill's own instructions ask for brevity ("one line", "keep it brief"), this rule wins
for anything the human has to understand or act on.

**Why (kinlia-web Orders refund work, 2026-12-22):** a `/wrap` item read: "Blocked: Chrome is
signed in to staging as a leader, who is allowed to refund. You: sign Chrome in to staging as an
event organizer of a TEST community who is not a leader, then reply "do 1"... (#304, check
3.384)". Her reply: "i have no idae what this mean". It had no technical words; it assumed she
remembered the whole conversation. The terminal's second try (what this is about, why it could
not be checked, what is needed, what is not known, whether it can wait) was clear. `/wrap` had
asked for "one short sentence of detail" and "Keep it brief", and its own sample answer was
written the same clipped way.

### One piece of work, all its repos, one terminal (owner decided 2026-12-22; NOT BUILT YET)

Gina, 2026-12-22: "I want to stop pasting thing. I want to move to working on three repos at
once." And: "Now let's move toward doing everything together and not in separate repo." Asked
whether the paste that starts a run in a fresh terminal should go too: "we can keep the
/intent-check pasting."

What this means (Claude's reading, not her words): a piece of work that needs the backend
(kindra), the website (kinlia-web) and the app (KindraApp) is to be planned once and built by
one run, instead of one plan and one run per repo with her carrying notes between terminals. The
rule "The terminal that wrote the plan never runs it" (2026-12-01) stays.

**Not built yet.** The plan, build and review skills and agents still enforce one repo per plan
and per run, and until they are changed a run still stays inside its launch repo. The change is
planned in `~/claude-pipeline-agents/docs/plans/2026-12-22-cross-repo-plans.md`. Until it ships:
do not describe one-repo-at-a-time as the intended design or as a limit of the model, and do not
ask her again whether she wants cross-repo work. When a piece of work needs two repos, say "the
skills cannot build both halves in one run yet" and plan both halves together, as rule 2 of
"What the human says is how it works" already requires.

**Why:** notes carried between terminals lost her words (kinlia-web PR #311, 2026-12-15 to
12-16), and a backend half shipped with no screen using it (kindra PR #2168, 2026-12-14 to
12-17). The one-repo rule dates from the July 2026 tag-taxonomy incident, where a run edited a
folder another terminal was using; the fix for that is a private working copy per repo, not one
repo per run.

### Plan Mode — Do NOT auto-exit

**Before calling ExitPlanMode, always explain in plain text WHY you want to exit plan mode.** For example: "The plan is written and ready for your review — I'd like to present it for approval. After you approve, I will NOT start coding until you explicitly say 'start implementing' or similar."

This exists because ExitPlanMode triggers a plan approval flow, and the user needs to understand that approving the plan does NOT mean coding starts immediately. Coding only begins when the user explicitly says to start.

### Auto Tab & Session Naming (MANDATORY FIRST ACTION)

**This is your VERY FIRST action in EVERY conversation — before reading files, before answering questions, before anything else.** No exceptions. The user cannot find terminals without repo labels and has asked for this repeatedly.

1. **Tab title (top):** Detect the repo and branch automatically, then call `/tab-rename repo | branch`. If not inside a git repo, use `home | ~`.
2. **Session name (bottom status line):** Use `/rename` to set the topic once it's clear.

**Sequence — do this BEFORE any other work:**
```
/tab-rename <detected-repo> | <detected-branch>
```
Then once the topic is clear:
```
/rename <short topic description>
```

**Status line format:** `📍 Topic | branch | last active date`

**If you skip this, the user will not be able to find this terminal among 50+ open tabs. This causes real pain. Do it first, every time.**

### Shared pages (Artifacts) are for the TEAM — build them shared, and say how to share them

**Gina has had to say this many times (last: 2026-10-12, build-181 QA checklist).** Any page, checklist, tracker or report published as a claude.ai Artifact for Gina is going to be used by her interns and teammates, not just by her. So:

1. **Never store a team page's state in the viewer's browser only** (`localStorage`). A checklist whose ticks live in each person's browser looks like it works for Gina and is useless to everyone else. Use the Artifact `db` capability (shared, live, survives republishes) for marks, notes and any other state people change. Browser storage is only for a remembered tab or filter.
2. **Tell her the sharing steps in the same message as the link, every time.** Sharing is done from the page's Share menu, not from the terminal. Say plainly: (a) set general access so anyone with the link can view; (b) invite the interns by email as Contributor (or Editor) so they can mark and add notes. The platform does not allow anonymous editing, and on a personal (non-Team) plan an outside person invited by email can only write while the page is NOT also shared by public link — say that trade-off out loud so she can choose.
3. **After publishing, verify the shared store once** (an `ArtifactData` list of the collection the page writes) and say in one line what was and was not exercised.

**Why:** on 2026-10-09 the staging-QA checklist was published with browser-only ticks and private sharing. The interns could not open it, and even once shared their marks would never have reached Gina. She had asked for team-usable pages repeatedly before; this is the rule that should have existed already.

### Loose ends go on the Kinlia Work Board

Unfinished work is tracked on one GitHub Project (KindraConnect, "Kinlia Work Board"),
not in terminal scrollback. Run `/next` to see what to do, `/wrap` before closing a
terminal, `/board-sync` to refresh it. Do not keep a terminal open as a reminder.
**After merging any PR into a staging or production branch, run
`bash ~/.claude/skills/board-sync/merge-sync.sh` in the same step** so the card moves
at once (a daily 8:30 sweep on Gina's Mac catches what is missed, including intern merges).
(Added 2026-11-23, when ~87 sessions were open because each one was the only record of
its own loose ends.)

### Before a pull request counts as ready (owner approved 2026-12-14)

These apply to every build run (`/quick`, `/cascade`, `/cascade-light`, `/waterfall`) and to
any terminal that adds work to a branch by hand.

1. **A small change uses `/quick`.** Under roughly 300 lines of app code and no money moved:
   recommend `/quick`, not a cascade or a waterfall. A planning terminal that hands off such a
   plan gives the owner the `/quick` line to paste.
2. **Nothing joins a branch after its last review without a reviewer.** A fix made after the
   review, or a merge from the staging branch that needed a clash settled by hand, gets one
   `code-quality-reviewer` and one `test-reviewer` on those commits before the pull request
   is opened or marked ready. If that review did not happen, the pull request is a **draft**
   and its first line names the commits nobody reviewed. A merge that came in with no clash
   needs no review of its own.
3. **Every concern goes on the board when it is found.** A critique or review concern that
   will not be fixed in this run becomes a Work Board card, or a `docs/TODO.md` line for a
   rare-failure note, in the same step that records it. Never hold concerns for the final
   summary.
4. **Bring the staging branch in early.** A run that lasts more than a day, or has several
   parts, merges the staging branch into its own branch at the start of each part (in its own
   worktree, never a shared checkout), so the reviewers see the code as it will be on
   staging. A clash is a stop: say which files and wait.
5. **Look at it in a browser, and use it.** When the change alters what a person sees, the run
   opens the changed screen (local dev server against the staging API, with the Chrome
   tools) before calling the pull request ready, follows every new or changed button and link
   to where it ends on staging and on production ("Check the real thing" above), and says in
   the summary what it opened and what each one showed.
   If it could not look, the pull request's first line and the summary both say "Not seen in
   a browser yet", and the report does not call the pull request ready.

**Why (kinlia-web product-checkout waterfall, 2026-11-28 to 2026-12-12):** a part with six
lines of app code took seven plan-check rounds; a staging merge and a late fix reached
staging with no reviewer, on a pull request that was not a draft; critique concerns were
held for the final summary and lost when the conversation was condensed; staging was
brought in only at the end, twelve days in; and nothing was seen in a browser before merge.

## NEVER auto-invoke multi-agent skills

You may NEVER programmatically invoke `/pipeline`, `/pipeline-light`, `/critique`, `/pipeline-audit`, or any other multi-agent orchestrator skill from inside a main-session conversation unless the user EXPLICITLY named the skill in their current message.

"Continue" / "proceed" / "go ahead" / "yes" / "do it" are NOT explicit invocation of a multi-agent skill, even if the previous turn proposed it. Multi-agent skills burn tokens, modify files, and commit/push code — they need a deliberate, named invocation each time.

If you proposed running a pipeline and the user replied ambiguously, you must ASK: "Should I run `/pipeline` on [plan]? Reply with `yes /pipeline` to confirm." Do not interpret ambiguous replies.

**Exception — `/cascade` and `/cascade-light`:** when the user explicitly types `/cascade` or `/cascade-light`, that single named invocation authorizes the cascade's documented stages (`/finalize-plan`, `/pipeline` or `/pipeline-light`, `/critique`) for that run only. `/cascade` must still announce which pipeline it chose before Stage 2 so the user can override, but neither cascade needs a fresh "yes /pipeline". This exception applies only to those two cascades themselves — no other skill or ambiguous reply inherits it. (2026-09-28: `/cascade-light` added; it was missing here and in `pipeline-light/SKILL.md` while `cascade-light/SKILL.md` claimed the gate already covered it.)

**Exception — `/waterfall`:** a waterfall runs several plans one after another, each through the cascade stages, on one branch. It is authorized when the user types `/waterfall`, OR when a `/cascade` or `/cascade-light` the user typed reaches its scope gate, offers a waterfall, and the user replies "waterfall" to that question. That reply counts only for that one question in that one run; a "yes" anywhere else still starts nothing. The authorization covers, for that run only: the cascade stages for every plan in the waterfall, and a local commit after each finished plan. Since 2026-11-29 it also covers one push and one pull request into the staging branch at the end (see the next paragraph). It does NOT cover merging. (2026-11-28: the owner found running split plans as separate cascades too hard to manage.)

**Standing permission — a finished cascade saves its own work (2026-11-29):** when a `/cascade`, `/cascade-light`, `/waterfall` or `/quick` run the user typed finishes with its tests and checks passed, it commits only that run's files, pushes the feature branch and opens a pull request into that repo's staging branch (`develop` for kindra, `staging` for kinlia-web, `testflight` for KindraApp) WITHOUT asking. It never merges, never force-pushes, and never targets `main`, `master` or a production branch. This covers only the run's own closing step; any other commit or push still needs the owner's say-so. One more exception: before code review, those same runs (not `/quick`) may make one local commit of their own files and merge the staging branch into their own branch without asking, when a practice merge shows no clash; a clash is still a stop, and nothing is pushed at that point. (Owner approved 2026-12-16.) **Why:** the 2026-11-29 process review found the commonest reason a finished run sat idle, often for hours, was a closing "should I commit, push and open a pull request?", and the answer was almost always yes. A pull request changes nothing on staging until the owner merges it.

**The terminal that wrote the plan never runs it (2026-12-01):** a conversation that drafted, wrote or edited a plan may not start `/cascade`, `/cascade-light` or `/waterfall` on that plan, even when the owner names the skill ("let's run it in a /waterfall"). It says what it decided, then prints the one line for the owner to paste into a fresh terminal, and stays available for `/intent-check`. `/quick` is the exception: it plans and builds in one terminal by design. **Why:** on 2026-11-29 a planning terminal started a waterfall on a plan it had just rewritten. The reviewers stay independent either way, but the coordinator should not be the plan's author, and the long run condenses the planning conversation that `/intent-check` needs.

**A plan is checked before it is handed over (owner approved 2026-12-23):** Gina, 2026-12-23: "please make this fix", said of this proposal, which is Claude's wording and not hers: "a planning terminal may not say "the plan is ready" or hand you the /cascade line until the plan-creator has written the plan and one finalize check has passed there."

Before a planning terminal says "the plan is ready", or prints a `/cascade`, `/cascade-light` or `/waterfall` line for the human to paste, all of this has happened in that same terminal:

1. **The `plan-creator` agent wrote the plan.** The terminal does not write a cascade plan itself. If it already drafted one, the `plan-creator` rewrites it from the real code. The `plan-creator` hears none of the conversation, so the terminal gives it every decision the human made, in the human's exact words with the date. Before printing the cascade line it also saves, in `~/Sites/CLAUDE.md`, each of those decisions that is a product rule or changes what someone pays, in the human's words with the date (rule 4 of "What the human says is how it works"): the cascade's checkers never see the planning conversation, so a quote that is only in the plan cannot be traced and has to be taken out of the code or asked again. (2026-12-24, kindra membership card-fee-once: the move to a 0.7% Stripe Billing rate rested on "please change it" and a code comment on "why not?", both only "relayed" in the plan; the final audit failed on the comment and the critique left the rate change unconfirmed. Gina, 2026-12-24: "apply 3", said of a one-line description of this addition; the wording of these two sentences is Claude's, not hers.)
2. **One finalize check has come back READY.** The terminal launches one fresh agent to run `/finalize-plan` on the plan. If the verdict is NEEDS WORK, the terminal tells the human in plain words what was found, has the `plan-creator` fix it, and checks again. A finding that needs the human's decision is asked right there, while the human is in the conversation.
3. **Nothing that changes what gets built was decided after that READY.** If the human changes or adds such a decision afterwards, the `plan-creator` revises the plan and the finalize check runs again before any line is handed over. (This point is Claude's addition, taken from the incident below.)

Until all three are true, every message about the plan starts "The plan is not ready yet:" and says what is still missing.

Asking a planning terminal for a plan that will go to a cascade is the permission for these two launches (the `plan-creator` and the finalize check) for that plan only. They need no separate "yes /finalize-plan". It is not permission to start the cascade: "The terminal that wrote the plan never runs it" above is unchanged. `/quick` is the exception here too: it plans and builds in one terminal and has no finalize check.

**Why (kindra membership-one-subscription cascade, 2026-12-22):** the planning terminal read the code for seven minutes, wrote the whole plan itself in one save, and told the owner "the plan is ready" four minutes later. The `plan-creator` never ran. The owner then chose a different payment design, the terminal changed the plan with eight edits in about thirty seconds, and the cascade started two minutes after that. The cascade's first finalize check failed 9 of its 12 basic items and found 11 mistakes that changed what would be built; the next five checks found 8, 5, 3, 1 and 1 more. Each round was a full check and a full rewrite by agents that had never heard the conversation. Five and a half hours after the cascade started, no code had been written.

## Pipeline Agents — Source of Truth

**THE RULE — every custom agent and skill lives in the repo. No exceptions, no list to consult.**

Everything under `~/.claude/agents/` and `~/.claude/skills/` is a **symlink** into the GitHub-connected repo at `~/claude-pipeline-agents/` (GitHub: `github.com/KindraGina/agents-for-dependable-coding`). The repo is the source of truth. Editing through the symlink IS editing the repo — no copy step needed. After editing: `cd ~/claude-pipeline-agents && git status`, then commit + push to `origin main`.

`~/CLAUDE.md` and `~/Sites/CLAUDE.md` are symlinks into `claude-md/` in the same repo (since Sept 23, 2026). Same edit → commit → push rule applies.

**CREATING A NEW SKILL OR AGENT — write it in the REPO, then symlink.** Never `mkdir` + `Write` directly into `~/.claude/skills/` or `~/.claude/agents/`. The correct sequence is:

```bash
mkdir -p ~/claude-pipeline-agents/skills/<name>
# write ~/claude-pipeline-agents/skills/<name>/SKILL.md
ln -s ~/claude-pipeline-agents/skills/<name> ~/.claude/skills/<name>
cd ~/claude-pipeline-agents && git add skills/<name> && git commit && git push
```

A new skill is not finished until it is committed and pushed. "It works locally" is not done.

**VERIFY, don't assume.** To check whether something is backed up, resolve it — `python3 -c "import os,sys;print(os.path.realpath(sys.argv[1]))" ~/.claude/skills/<name>/SKILL.md`. If the resolved path does not start with `/Users/ginalevy/claude-pipeline-agents/`, it is NOT backed up and that is a defect to fix immediately, not a fact to report and move past.

**Why this rule is phrased as a rule and not a list (Sept 15, 2026):** this section used to enumerate skill names. Seven skills — including `build-app`, whose `patterns.md` holds every build-failure lesson paid for with burned EAS credits — existed nowhere but this laptop. `/cascade-light` was created Aug 25 with `mkdir ~/.claude/skills/cascade-light` + `Write`, and the repo was never opened. A new skill's name is by definition absent from a hand-typed list, so the list could never catch the one case that mattered. Worse, the gap was noticed twice and waved through both times: `/wrap` reported "outside this repo, so nothing to commit here — safe to close," and commit `479aac2`'s own message said "cascade-light (outside this repo) got the same preflight locally." Both treated "not backed up" as a property of the file rather than a defect. All skills were moved into the repo and symlinked on Sept 15, 2026.

<!-- agentic-loop-detected -->
## Detected Project Info

- Runtime: Node.js






*Auto-detected by agentic-loop. Edit freely.*
