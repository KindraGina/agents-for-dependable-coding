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
