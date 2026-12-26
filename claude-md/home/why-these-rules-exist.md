# Why these rules exist: the full stories

Moved here word for word from `~/CLAUDE.md` on 2026-12-25 so that file stays small. Each block is the full text that stood under a rule; the rule itself, with a one-sentence reason, is still in `~/CLAUDE.md`.

**Why (kinlia-web PR #311, 2026-12-15 to 12-16):** one terminal recommended leaving lifetime
memberships out of ticket checkout. The note Gina carried to the next terminal dropped "not yet
decided by the owner", the `/quick` line written there dropped "recommend", and the building
terminal hid them from buyers and recorded it as her decision in the plan and a code comment.
She had never been asked in that work, and wanted them offered.

---

**Why (kindra PR #2168, 2026-12-14 to 12-17):** on 2026-12-14 she said "there should only be one
kind of membership. A subscription". Three days later a membership bought with a ticket was still
a one-off charge. The terminal twice answered her rule by describing the code ("That kind is not
a subscription", "There's one other way to buy a membership, and it works differently") and had a
card asking her to "Decide" a point she had settled. It then built the right behavior as an
option that no screen asks for, starting with a side case (a free ticket plus one membership),
and refused the rest: a second membership, a free one, a lifetime one. Each refusal got a buyer
sentence and a test, a checker added one mid-run, and a code comment credited "ONE membership" to
her. Every reviewer compared the code to the plan; none compared the plan to her words.

---

**Why (kindra PR #2193, 2026-12-23 to 12-24):** a `/quick` run added a "Log in to the organizer
portal" button. It asked both website addresses for an answer, got 200 twice, and told her "Both
website addresses loaded when I opened them." The production website has no organizer pages and
gives the same generic page for a made-up address. On staging the button opened the phone-number
step, for someone who had just set an email password, though `?method=email` opens the email form.
The search for the login page's code had failed in the wrong folder and was never followed up. The
pull request truthfully said "Seen in a browser": the page was looked at, and the button's
destination never was. The one reviewer found no must-fix items.

---

**Why (kinlia-web Orders refund work, 2026-12-22):** a `/wrap` item read: "Blocked: Chrome is
signed in to staging as a leader, who is allowed to refund. You: sign Chrome in to staging as an
event organizer of a TEST community who is not a leader, then reply "do 1"... (#304, check
3.384)". Her reply: "i have no idae what this mean". It had no technical words; it assumed she
remembered the whole conversation. The terminal's second try (what this is about, why it could
not be checked, what is needed, what is not known, whether it can wait) was clear. `/wrap` had
asked for "one short sentence of detail" and "Keep it brief", and its own sample answer was
written the same clipped way.

---

**Why:** notes carried between terminals lost her words (kinlia-web PR #311, 2026-12-15 to
12-16), and a backend half shipped with no screen using it (kindra PR #2168, 2026-12-14 to
12-17). The one-repo rule dates from the July 2026 tag-taxonomy incident, where a run edited a
folder another terminal was using; the fix for that is a private working copy per repo, not one
repo per run.

---

**Why:** on 2026-10-09 the staging-QA checklist was published with browser-only ticks and private sharing. The interns could not open it, and even once shared their marks would never have reached Gina. She had asked for team-usable pages repeatedly before; this is the rule that should have existed already.

---

**Why (kinlia-web product-checkout waterfall, 2026-11-28 to 2026-12-12):** a part with six
lines of app code took seven plan-check rounds; a staging merge and a late fix reached
staging with no reviewer, on a pull request that was not a draft; critique concerns were
held for the final summary and lost when the conversation was condensed; staging was
brought in only at the end, twelve days in; and nothing was seen in a browser before merge.

---

**Why (kindra membership-one-subscription cascade, 2026-12-22):** the planning terminal read the code for seven minutes, wrote the whole plan itself in one save, and told the owner "the plan is ready" four minutes later. The `plan-creator` never ran. The owner then chose a different payment design, the terminal changed the plan with eight edits in about thirty seconds, and the cascade started two minutes after that. The cascade's first finalize check failed 9 of its 12 basic items and found 11 mistakes that changed what would be built; the next five checks found 8, 5, 3, 1 and 1 more. Each round was a full check and a full rewrite by agents that had never heard the conversation. Five and a half hours after the cascade started, no code had been written.

---

**Why this rule is phrased as a rule and not a list (Sept 15, 2026):** this section used to enumerate skill names. Seven skills — including `build-app`, whose `patterns.md` holds every build-failure lesson paid for with burned EAS credits — existed nowhere but this laptop. `/cascade-light` was created Aug 25 with `mkdir ~/.claude/skills/cascade-light` + `Write`, and the repo was never opened. A new skill's name is by definition absent from a hand-typed list, so the list could never catch the one case that mattered. Worse, the gap was noticed twice and waved through both times: `/wrap` reported "outside this repo, so nothing to commit here — safe to close," and commit `479aac2`'s own message said "cascade-light (outside this repo) got the same preflight locally." Both treated "not backed up" as a property of the file rather than a defect. All skills were moved into the repo and symlinked on Sept 15, 2026.

---

From "A plan is checked before it is handed over", item 1: (2026-12-24, kindra membership card-fee-once: the move to a 0.7% Stripe Billing rate rested on "please change it" and a code comment on "why not?", both only "relayed" in the plan; the final audit failed on the comment and the critique left the rate change unconfirmed. Gina, 2026-12-24: "apply 3", said of a one-line description of this addition; the wording of these two sentences is Claude's, not hers.)

---

Removed auto-generated block:
## Detected Project Info

- Runtime: Node.js






*Auto-detected by agentic-loop. Edit freely.*

