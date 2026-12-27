# Lesson log — the full stories behind lessons in the rule files, and passages moved out of them. No session loads this file.

### 2026-12-25 — kindra — When testing that the wrong person is refused, use someone with the same role in another community, once for every place the check is written — agents/plan-creator.md

Run: `docs/plans/2026-12-23-event-team-contacts-only-for-leaders-and-same-event-waterfall.md` (kindra).

Part 2 (who may change an event). Final audit round 1 (finding O1) found no test for a host who leads another community on the change-host route: its broken copy Z7 passed all 113 tests. Test review round 4 found two more gaps of the same kind (resending a ticket email; an assistant removing an assistant) and said "I missed both gaps in rounds 1 to 3". The plan-coder then built a table of every Part 2 permission function against people who lead another community, with one broken copy each; one survived until test C64 was written. Round 5 found the table covered creators of another community but not moderators.

Part 3 (lists, reminders and stops). In test review round 1 the reviewer made 15 new broken copies; 13 survived. Five of the 13 (t04, t05, t12, t13, t14) were this same gap, each in a different function: `Events.creator_listed?/2`, `FilterByUserRole`, `organizer_events_query/2`, `created_event?/2` and `own_events_only/2`. Test C41 used people who were on no list at all once removed, so a check that forgot which community it was asking about still refused them. Three more (t02, t06, t07) were another rule written out several times and tested in one place only. The code was right in every case. The real person at stake: someone who created an event in community B, is on the organizer lists of both A and B, and is taken off B's list only, but would keep B's orders and refunds because they are still on A's list. Closing the round took a coder pass and a second full-suite review.

Passages cut from `agents/plan-creator.md` to make room, word for word:

1. From the bullet "New endpoints and stored-then-sent data need a per-action matrix, not a per-feature one.":
   > **Why (2026-10-08, kindra scheduled-announcements):** test review proved by mutation that storing `subject` as `body` with hard-coded channels, deleting the permission check from cancel only, and making list/cancel super-admin-only each passed all 38 planned tests; six tests were added in an extra round.
2. From the bullet "Map every promise to a test.":
   > (2026-11-27, kindra reminders-1-of-3: seven such one-line reverts passed all 83 planned tests — the time-zone slack was tested only for zones ahead of Los Angeles, its size only to 17 of 22 hours, and the job's real clock never ran — costing two code-review and two test-review fix rounds.)
3. From the same bullet as 2 (kindra shipping-addresses, 2026-11-28):
   > so dropping the address on the paid branch passed every test; six reviewers missed it, costing a fix round and another test review.)

### 2026-12-25 — kindra — While a question is waiting for the human's answer, never build Claude's own guess at the answer into a later part — skills/waterfall/SKILL.md

Run: the same waterfall.

Part 2 stopped a host or creator who leads only another community from pressing the old admin panel's priority button. The plan and the audits labelled this "not decided by owner". The question went to the owner as not blocking (run log item 42). The Part 2 critique returned it as a `HUMAN QUESTION`, with "My recommendation: yes" and "It does not block the other work", under a CONCERNS verdict. The run log's next entry on it (item 44) reads "coordinator's call; replaces "asked the owner" in item 42" and told Part 3 to let an event's creator and hosts press the button, resting on her general sentence about who can change an event.

It became step 8 of Part 3 and was planned, built and tested. Gina, 2026-12-25: "ignore marking something as priority. that was something kinlia staff did to include events in emails." The second verification audit was stopped before it wrote a file, the `plan-creator` withdrew the step, the plan-coder put the code and tests back, the full suite ran again, and the audit then had to cover the removal as well (items 65 to 68).

### 2026-12-27 — kindra — When a test guards a link or message built for one person, also try it with the wrong person in it — agents/plan-coder.md

Run: `docs/plans/2026-12-25-email-unsubscribe.md`.

The plan's diff walk had 32 of 32 pieces covered and the verification audit accepted it. Its row for the link reads: `| 17 | link built in send_email_batch/5 | l1 link not passed | test 11 and V2b |`. The only break was leaving the link out. Test review round 1 kept the link and changed what was in it: the sender's address, the reminders kind, another community. Each version left 249 tests green. Two more swaps in Remind also survived: the address looked up as typed instead of lower-cased (182 tests green), and a stop from any community counting (134 tests green). No code was wrong. The cost was one test-only fix round, nine new tests and a second test review with another full suite run.

Passages shortened in step 18b to pay for it, original text:

1. > (2026-12-24, kinlia-web event visibility section: 32 breaks, but only one plain box cleared and no second question edited; test review found two boxes that could stop saving and a second question that could overwrite the first, all green)
2. > (2026-12-25, kinlia-web announcement audiences: the schedule test used only the starting group and channels, and no test checked what "Email only" sends, so "every scheduled message goes to app members" and "Email only also sends texts" each left all 99 tests of that window green)

### 2026-12-27 — kindra — A note saying the owner "has been told" something counts as speaking for her, and the check for such notes must show each line in full — agents/plan-coder.md

Run: the same.

Finalize round 1 said to ask Gina how far the reminder link should reach. The plan's round 1 notes say it was "not asked, by the coordinator's instruction" and, in the same line, that the plan "says Gina has been told". The coder copied that into the comment in `lib/kindra/messaging/sms_reminders.ex`: "(Claude's call, not decided by owner; Gina has been told)". The coder did run the step 21c listing (Self Review Item 14, titled "every hit sits next to Gina's exact words in the plan"), but its command ended in `cut -c1-210`, and the claim starts at column 257 of that line. The pasted evidence stops at "not just this event, like a te". The audits, the code review and the test reviews did not raise it. The critique did: "I found no record of her being told." The phrase is gone from the uncommitted copy of the file. The plan said she had been told before anyone had told her. The run's opening message on 2026-12-27 did tell her, among things she had not asked for, and she did not answer (reported by the run's coordinator). So the comment was true by then, but it had no quote or date, and being told is not a decision.

Passages shortened in steps 21c and 21b to pay for it, original text:

1. > about 30 added comments credited the owner with paraphrases; code review round 1 approved them, two later rounds found them in batches, and one pass of this listing cleared them all.
2. > (2026-12-13, kinlia-web server-purchase-errors: the Self Review's unscoped `git status --short` drifted as audit files arrived and had to be narrowed and re-checked.)
