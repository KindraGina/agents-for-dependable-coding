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

### 2026-12-31 — kindra — The plan check refuses a plan that sets what someone pays until the amounts have been worked out with the real price code — skills/finalize-plan/SKILL.md

Run: `docs/plans/2026-12-17-addons-without-ticket-at-event-checkout.md` (kindra).

`agents/plan-creator.md` has required "a cart table here, run and not reasoned" since commit `9122aca` (2026-12-23). This plan was written and revised from 2026-12-27 and the words "cart table" appear in it zero times. Finalize rounds 9, 10 and 15 returned READY without noticing, because finalize-plan never mentions the table. Round 16 (finding F1, "CHANGES WHAT GETS BUILT") found that the plan did not say which of two price results feeds the answer: the easy choice would show someone buying only a $10 membership "item $0.00, Processing Fee $11.19, Total $11.19", and no planned test would have caught it. The fix in round 17 worked out four sums with the fee code "copied by hand into an `elixir` script", because the attempt to call the real `PriceCalculator` printed nothing. The table's "Kinlia's fee" column and its "each billing period on its own" and "quantity 2" rows are also close to what test review round 1 found missing: Kinlia's fee ignored in all three tests that save the card, a yearly plan that could be sold with a monthly Price, and stock checked only for one unit. Limits of this claim: the app code was right in every case; the table covers money, so it would clearly have asked for the fee, would probably have led to a yearly test, and would not by itself have asked for the stock checks. Cost: finalize rounds 16 and 17, and part of a test-only fix round with a second test review.

Passage shortened in the rule "An insertion point must also name its enclosing MODULE/CLASS" to pay for it, original text:

> **Why (2026-09-25, kindra `docs/plans/2026-09-25-fix-name-search-ranking.md`):** the plan said to insert the new query helper "before line 64" of `lib/kindra/dating/matching/query.ex`. That file holds two modules — `ProspectQuery` closes at `:55` and `MatchQuery` opens at `:57` — so line 64 is in the wrong module and the caller would have raised `UndefinedFunctionError`. The plan's own `grep -n "^  def "` paste had been truncated at line 42, which is precisely what hid the second module; the full grep showed it immediately. Same family as the control-flow rule above: the paste was individually correct and still misled.

### 2026-12-31 — kindra — A kindra full test run that freezes is often a known Erlang fault: stop it after 10 idle minutes, run it once more, report both — claude-md/sites/test-run-rules.md

Run: the same.

What the rules already cover: the 45-minute limit, checking whether ANOTHER terminal's run is frozen (idle 10 minutes), and not quietly retrying. What they do not cover: that the cause is known, that it is not the branch, and when to give up on your OWN silent run before 45 minutes. In this run 4 of 18 full runs of the branch froze. Test reviewer 1 took a crash dump and read it as "a deadlock in the mocking library"; test reviewer 2 corrected that; the coder hit three freezes in five runs after the develop merge, took another dump and ran develop twice to compare; then a separate diagnosis made five more full runs. It found Erlang 25.3.2.8 failing to wake its internal code purger (OTP-19008, erlang/otp#8119), fixed in 25.3.2.10. Evidence: `docs/plans/2026-12-17-addons-without-ticket-at-event-checkout-freeze-diagnosis.md`. On the same day the PR #2243 terminal also took a crash dump of a freeze in `SmsRemindersTest` waiting on Erlang's code_server (memory note `project_contact_form_really_sends_pr_2243.md`); that it is the same bug is likely, not shown. Strength of the claim: two of the four freezes have dumps that prove the cause; the other two only look the same. That upgrading stops the freezes is a strong hypothesis. The write-up in `docs/TODO.md` is on this branch only, and agents do not read that file before a test run. The lasting fix is the Erlang upgrade, which has its own card and needs the owner's approval; this sentence is meant to be deleted when it ships.

### 2027-01-02 — kindra — Test a separate working copy in its own containers, not through the main folder's container — docs/claude-rules/docker-and-js-tests.md (kindra repo)

Run: `docs/plans/2027-01-01-email-redesign-part-0-store-ticket-sale-price.md` (kindra).

The plan's Testing Plan said "`docker-compose exec app mix test <file>`; a worktree uses the ephemeral container recipe in kindra CLAUDE.md". Finalize round 5 (finding F1) found that no such `mix test` recipe exists there, and that the file `CLAUDE.md` points to gives a command that tests the main checkout, which was at the old commit `e126c6fd3` without this branch's files. `mix test` also runs migrations first (`mix.exs`: `test: ["ecto.create --quiet", "ecto.migrate", "test"]`) and `config/test.exs` fixes the name `kindra_test`, so a run against the usual database would have added the new column to the database every terminal shares. The plan needed a sixth round. The wrong claim was already known: a Claude memory note verified on 2026-07-09 says it "is WRONG and should be corrected in the repo", but the repo was never corrected. With the private database, this run's full suite passed: 6556 tests, 0 failures, 57 skipped.

The evaluator changed the fixed names `wt` / `wt-db` to a name unique to each worktree, because a second terminal using the same names would have tested against the first one's database.

Passage replaced in that file, original text:

**Instead, use the main project's running Docker container to run tests:**
```bash
# From ANY worktree, run tests via the main project's container:
cd ~/Sites/kindra && docker-compose exec app mix test test/path/to/test.exs

# Or use -e for test environment:
cd ~/Sites/kindra && docker-compose exec -e MIX_ENV=test app mix test test/path/to/test.exs
```

The test files are shared across worktrees (same git repo), so the main container can see them all. The worktree is just a different checkout of the same code — Docker only needs to run in one place.

### 2027-01-02 — kindra — When a plan saves a value that must stay fixed, plan a test that changes the original afterwards — agents/plan-creator.md

Run: the same.

Part 0 adds `event_tickets.sale_price_cents` because the two existing price fields are filled in later from that day's prices. The plan said "Written once when the ticket is created", but only in a migration comment, so it never became a row in the plan's promise table. Six finalize rounds and a plan review did not notice. The coder's own walk through the diff could not find it either: that step undoes lines that were added, and this fault is an extra save somewhere else. Test review round 1 saved the price again when a report fills in `net_price` (m4) and when the QR code is written at payment confirmation (m5). In both, a $50 ticket became 8000 cents after the host raised the price to $80, and all 35 new tests passed. The shipped code was right; only the test was missing. The fix was one test on both purchase routes and a second test-review round. That round also covered three missing carts, so this gap was not its only cause.

Passages cut from the bullet "Map every promise to a test." to pay for it, word for word:

1. > (2026-11-27, kindra reminders-1-of-3: seven such one-line reverts passed all 83 planned tests.)
2. > (2026-11-21, kinlia-web refund-reason-picker: test review's mutations found four named behaviors no test checked — keep the reason after a refusal, drop it after a network failure, lock the controls mid-refund, accept a "pending" refund — costing a test-review round, a fix round and a second code and test review.)

### 2027-01-02 — kindra — When a plan makes existing code call a new function, list the existing tests whose stand-in copy of that module lacks it — agents/plan-creator.md

Run: `docs/plans/2026-12-27-zero-dollar-donation-ticket.md` (kindra, server half).

The plan added `EventTickets.apply_own_prices/1` and called it from both ticket-create controllers. Its "Existing Tests Pinning Current Behavior" section said no existing test was affected, because none posts a pay-what-you-want ticket. That was true of the behavior but missed the mechanism: four test files replace the whole `Kindra.Dating.Events.EventTickets` module with `with_mock`/`with_mocks` and no `[:passthrough]`, so any request through the routes would raise `UndefinedFunctionError`. Finalize rounds 1 to 5 re-ran every pasted command and did not see it. Round 5 returned READY and had even cited `event_ticket_controller_test.exs` line 242 (a Stripe mock), eight lines below one of the mocks that would break (line 234). Round 6 built the planned call in a scratch copy and got `1993 tests, 111 failures, 6 skipped`, 110 of them `apply_own_prices/1 is undefined`. The fix was one line in each of 25 mocks. Limit of the claim: round 6 also had a second finding (test commands aimed at the wrong folder), so this was not the only reason for that round. Finalize round 7 found 32 mocks of `EventTickets`: the 25 listed, 3 with `[:passthrough]`, and 4 that never reach the new call.

Passages cut from the bullet "EXISTING-BEHAVIOR PRESERVATION (scope guardrail)" to pay for it, word for word (the second was shortened to one sentence; "Find those tests", which followed the first, became "Find the pinning tests"):

1. > The April 2026 tier-upsell incident happened because a plan treated intentional 200-with-error-body rendering as "dead FallbackController clauses" — the contract was pinned by `event_ticket_controller_upsell_tiers_test.exs:503` and the change broke staging.
2. > **Why (2026-10-31, kindra text-only-announcement-no-subject):** the plan read two test files and said no other test pinned the subject rule; controller test C5 did, through a `post_announcement/3` helper that defaults to `"channels" => ["sms"]`, and passed three finalize rounds before plan review caught it.

### 2027-01-02 — kindra — "The existing tests cover it" is not an answer unless the plan shows the exact test, one for each case — skills/finalize-plan/SKILL.md

Run: the same.

Finalize round 1 found the behavior-to-test table missing and built it. One of its rows read "Behavior: fixed tickets priced as before | 5, 6, existing suites". The plan copied that as "Fixed tickets priced as before | 5, 6, the existing suites". "Promo codes and affiliate links on fixed tickets unchanged", a separate promise in Behaviors to Preserve, got no row of its own. Six more finalize rounds and two plan-review rounds passed both. The change inserted a branch and a placeholder into two SQL price lists that are matched by position, so a slip could have moved a neighbouring price. Test review 1 broke the percentage affiliate line in `calculate_total_sum/1` and the percentage promo line in `calculate_total_sum_by_types/1`: 0 failures each time. Test review 2 repeated both against 562 tests: 0 failures. The first line decides what a buyer is charged ($20 instead of $15 with a 25% link). The app code was right; only tests were missing, and the gap was there before this branch. The coder's walk through the diff could not find it, because that step undoes lines the change added and these lines were already there. Fix: tests 15 to 18 and a second test-review round, which also covered smaller items.

Passages shortened in that file to pay for it, word for word (the first is in "Causal and scope claims need a NEGATIVE control", the other two in Check 9; the full story of the third is under 2026-12-31 above):

1. > **Why (Sept 18, 2026, Jest open-handle plan):** the plan claimed its fix was scoped to one Jest config by one mapping line. The mock file was in fact auto-registered in BOTH suites via `roots`, so deleting the mapping changed nothing. Three finalize rounds mechanically re-ran all 39 `Command:` blocks and could not see it — every block was a positive observation. Code review found it in one negative control.
2. > (2026-11-25, kindra stripe-connect-return-to-portal: five finalize rounds passed the plan, then all three plan reviewers sent it back for exactly these, and the table exposed an untested behavior.)
3. > (2026-12-28, kindra add-ons-without-ticket: no table and three READY verdicts; round 16 then found the plan could show a buyer $0.00 for a membership.)

### 2027-01-02 — kindra — When a fix makes something that used to crash go through, first find out what the crash was preventing — agents/plan-creator.md

The plan changed the whole-list save so that removing a promo code a buyer had used hides it instead of crashing. It named the older admin panel as one of the senders of that save and wrote under Behaviors to Preserve: "entries with `id: null` are inserted" and "Removal of a missing code now hides it if used and deletes it if unused instead of crashing". It never put the two together. That panel keeps its own copy of a just-added row with no id, so its next save drops the saved row and sends a new one. Before the fix, if a ticket had used the code, the database refused and the panel said "Save failed."; after it, the panel said "Event Details updated!", the used code was hidden and a new one started at 0 used, so a limited code could be used more times than its limit. Finalize round 5 (F2) came close: it noticed that a new row with the same name is accepted because the missing one is removed first, and treated it only as a mistake in a test. The browser look after the build found the effect by changing a limit from 20 to 21 after a ticket had used the code. It went to `docs/TODO.md` because the panel is being retired; the critique returned CONCERNS, saying a to-do is not enough because the evidence it had says production codes are still made in that panel (it did not check production itself). The organizer website is not affected: it takes ids back from the answer.

Passages shortened in that file to pay for it, word for word:

1. > **Why (Sept 27, 2026, kindra twilio-status-callback):** the plan named a unit test of the new `webhook_url/1` as its proof test and reasoned about an `"http://…" != "https://…"` assertion failure; pre-change the test would have raised `UndefinedFunctionError` instead. Plan review round 1 redesignated the full round-trip test (request signed for the forwarded https URL → 200 instead of 403) as the proof — the only test that fails on behavior rather than on an undefined function.
2. > **Why (Sept 18, 2026, Jest open-handle plan):** all 17 planned tests were static file/config assertions in the ts-jest suite while the leak lived in the jest-expo suite. Since Jest exits 0 with leaked handles, the fix could have silently stopped working with every test still green. Test review round 1 rejected the plan for it.

### 2027-01-02 — kindra — A break counts as caught only if the right test failed for the right reason, on a database with nothing left over in it — agents/plan-coder.md

At 01:24 the coder's migration check saved an event and two promo codes in its scratch database `kindra_pcf_m2` and left them there. At 01:38 and 01:40 it ran two breaks on the same database. Eleven cart tests use `Repo.one!(EventPromoCode)` and crashed with "expected at most one result but got 3", and three event tests failed too. The coder logged 14 failures as "T19 carts (14 failures)" for the break that lets a code work on any event, and 20 failures for a second break although the plan predicted 11. It did not notice the mismatch. Verification audit round 1 re-ran both on a clean database: 0 failures and 11. The run failed the audit and needed a fix round, which added tests T4e and T4f. Later the same day test review flagged `Repo.one!` on a whole table as a weak test for the same reason.

Passages shortened in that file to pay for it, word for word:

1. > **Why (2026-11-16, kindra short-event-urls):** a new `Kindra.Utils.EventsTest` duplicated an existing module; its 4 tests never ran in the full suite, and the coder, code review and three audits that ran the file by path all passed it.
2. > (2026-12-14, KindraApp people-tab-next-person-ready: the coder named the missing `eslint-config-expo` yet called 9 failing suites, lint and the bundle "pre-existing"; a 33-second install made all of them pass.)
3. > **Why this step exists (July 2026 AdminFixes29 incident):** All unit tests passed with hardcoded HTML, but three features failed against real-world URLs because the tests never exercised real data. Facebook returned HTML instead of images, Shotgun returned a bot challenge page, and a CSV insert hit a NOT NULL constraint — none caught by mocked tests.

### 2027-01-02 — kindra — When checking that tests protect a rule, also bend the rule in the ordinary ways it could go wrong — agents/plan-coder.md

The coder's diff walk had a row for nearly every piece, and each row was true, but the breaks were too blunt. For "a used code is hidden, not deleted" it tried always deleting and always hiding, never "only when the ticket is sold", so removing a code whose only buyer was refunded or left checkout was untested. For the 15-minute hold it tried no limit and a longer one, never a shorter one, so 1 minute passed 164 tests. For duplicating an event it broke the copying, never the "copy tickets" switch it had been moved beside. The phone app's purchase route, which calls the changed check, had no row; making it accept everything passed 1,444 tests. Test review 1 found all four, and test review 2 repeated them with the same result. No product bug was behind any of them. A fifth gap, the per-code save fields, is not part of this lesson: step 18b already says to break every saved field by name.

Passages shortened in that file to pay for it, word for word:

1. > (2026-12-23, kinlia-web memberships at ticket checkout: tests without the page's `setCartError` saw only the `alert()` fallback; sending the sentence to a pop-up left 124 tests green and cost a test-review round)
2. > (2026-12-16, kindra delivery-time-and-pickup: the first audit found 6 of 29 breaks uncaught, then test review broke 19 other places and all 19 passed 996 tests, costing a fix round and a second test review.)
3. > **Why (Sept 23, 2026, kindra stale-Jest-suites cascade):** the run stalled twice on hook prompts — once on `git checkout -- $H` used to revert negative controls, once on `git checkout -q develop ... git checkout -q fix/...` in a deploy step. The hook was right both times; the commands were wrong for a shared checkout.
