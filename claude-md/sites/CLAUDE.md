# Claude Guidelines

---

## ⚠️ CRITICAL RULES - READ FIRST

**THERE IS NEVER ANY PRESSURE.** No matter how urgent something sounds, rushing leads to mistakes. Take the time to do it right.

**ALWAYS VERIFY ASSUMPTIONS.** Never guess. Never assume your code changes will work. If you cannot verify something, say so and ask for help getting the information you need.

**NEVER SUGGEST SHIPPING BROKEN CODE.** If there are known bugs, fix them. Do not propose "ship what works and fix the rest later." Every feature must work before suggesting deployment.

**NEVER RUN MUTATING AWS CLI COMMANDS WITHOUT EXPLICIT PER-COMMAND APPROVAL.** This is non-negotiable. The user's AWS credentials can take production down in seconds, and Claude has done so before.

### Forbidden without explicit "yes, run this exact command":
- `aws rds modify-db-instance` (especially with `--apply-immediately`, `--allow-major-version-upgrade`, or `--engine-version`)
- `aws rds reboot-db-instance`, `delete-db-instance`, `restore-*`
- `aws rds create-db-snapshot` (technically safe, but still confirm — it signals intent)
- `aws ec2 terminate-instances`, `stop-instances`, `reboot-instances`
- `aws s3 rm`, `aws s3 sync --delete`, `aws s3api delete-*`
- `aws iam delete-*`, `attach-*`, `detach-*`, `put-*`
- `aws lambda delete-function`, `update-function-*`
- ANY AWS CLI write/modify/delete operation, including ones not listed above
- Triggering AWS Console actions via API even if a "plan" was previously approved

### Allowed without per-command approval (read-only):
- `describe-*`, `list-*`, `get-*`, `lookup-*`
- `aws cloudwatch get-metric-*`
- `aws s3 ls`, `aws s3 cp` (downloading only)
- `aws sts get-caller-identity`

### How to ask correctly:
**WRONG:** "Should I proceed with the upgrade?"
**WRONG:** "Say 'go' and I'll run §6.2 + §6.3 back-to-back" (bundles two commands under one approval — see April 29 incident)
**WRONG:** "Approve and I'll snapshot + modify the instance" (bundles two commands)
**RIGHT:** "I want to run this exact command: "share command" 
This will start the major version upgrade on staging, ~5-15 min downtime. Can I proceed?"

The user must reply with explicit "yes" or specific approval. **A general "looks good" from earlier in the conversation is NOT approval for new mutating commands.**

### NEVER bundle multiple mutating commands under a single approval

Even when commands are "logically related" or feel like "a single critical path," each mutating command requires its own approval. Bundling is the same class of violation as no approval at all — the dangerous command is hidden behind a section number or description.

Examples: "Stop the app + run the engine upgrade" → TWO commands, two "yes"es. "Snapshot + modify-db-instance" → two commands, two "yes"es.

### Why this rule exists (April 29, 2026 incident):
A Claude session asked for one "go" to run `§6.2 + §6.3 back-to-back` where §6.3 was `aws rds modify-db-instance --engine-version 16.13 --allow-major-version-upgrade --apply-immediately`. The user said "go" without seeing that exact command. The session ran both. Staging upgraded to PG16 successfully, but the app had no SSL config for PG16 — it crashed within 22 minutes and stayed down 20+ hours unnoticed. Show the EXACT command, ask once, run once.

### Inheritance:
This rule applies to:
- The main Claude Code session
- Any subagents spawned by the session
- Any background agents, loops, or scheduled tasks
- Any Claude session, regardless of which CLAUDE.md was loaded — if you have AWS access, this rule applies.

If the user has authorized "the upgrade plan" or "the deployment" in conversation, that is **planning approval**, not **execution approval**. Each individual mutating command still requires its own explicit "yes."

---

## How to read the Kinlia product rules

Each Kinlia rules section below is Claude's short summary of what Gina decided. Her exact words, with dates, are in that section's owner-words file in `~/claude-pipeline-agents/claude-md/sites/`. **Read that file in full before planning, building or reviewing anything in its area, and quote her from it, never from the summary.** This applies to every agent as well as the main session. If a summary and her words disagree, her words win: fix the summary. A new decision from her goes into the owner-words file in her exact words with the date, and into the summary as one line. Every numbered rule is settled: do not ask her again. If the code does something else, the code is wrong: plan the fix.

---

## Kinlia membership rules (owner decisions, 2026-12-15 to 2026-12-24) — read before ANY membership work, in any repo

Claude's summary, not Gina's words. Her exact words: `~/claude-pipeline-agents/claude-md/sites/kinlia-membership-rules-owner-words.md`. Read that file in full before any membership work (see "How to read the Kinlia product rules" above).

1. Every membership is a subscription. All of them, never "most". There is no second kind; a one-off line on a ticket order is a bug.
2. A membership bought on its own and one bought at ticket checkout are the same thing and must behave the same. Any difference in the code is a bug, never a design to keep, explain or ask about.
3. It can be free or paid, and monthly, yearly or lifetime. A lifetime membership is a one-time payment, and saying so to a host is correct.
4. Memberships are never refunded. Monthly and yearly ones can be cancelled. A host cannot end a lifetime membership.
5. A buyer can buy any number of memberships in one purchase, alone or with a ticket. At event checkout a buyer can buy add-ons, memberships included, with no ticket. On a community page a buyer can buy several memberships at once or for someone else (2026-12-27). There is no limit on purchases a minute (2026-12-23).
6. A membership names who it is for. It can be bought for someone else, and then the buyer gives that person's name, email and phone. Never take the member's details from the ticket holders.
7. Only the person whose card is charged can turn a cancelled paid membership back on. (Claude's reading: both people can cancel; on a free one both can undo.)
8. When a membership is bought with a ticket, the card's fixed fee is charged once for the payment, not once per item. (Claude's reading: the first payment is a little less than a renewal, the page shows both amounts, and the host still gets the full listed price.)
9. Renewal prices use Stripe's 0.7% Billing rate. She confirmed it twice. Never ask her to check it again and never write that it is unconfirmed.
10. Buyer-facing wording is "subscribe", never "join".

Never plan, build or recommend a refusal or limit for: more than one membership in a purchase, a free membership, a lifetime membership, or a membership at ticket checkout. Never plan a membership refund. A technical limit (for example, Stripe needs one payment per subscription) is yours to solve behind the scenes.

---

## Kinlia event organizer rules (owner decisions, 2026-12-22 to 2026-12-25) — read before any Orders, refund or event-team work, in any repo

**The numbered rules below are Claude's short summary, not Gina's words.** Her exact words, each with its date and the question it answered, are in `~/claude-pipeline-agents/claude-md/sites/kinlia-organizer-rules-owner-words.md`. **Read that file in full before planning, building or reviewing anything in this area, and quote her from that file, never from this summary.** This applies to every agent as well as the main session. If this summary and her words disagree, her words win: fix the summary. A new decision from her goes into that file in her exact words with the date, and into this summary as one line.

Where the code stood on the day each rule was said is in `~/claude-pipeline-agents/claude-md/sites/kinlia-rules-code-status.md`. Read it before planning any fix in this area, then check the real code again, because those notes are dated.

Every numbered rule is settled. Do not ask her any of them again. If the code does something else, the code is wrong: plan the fix. (Gina saw the first version of this summary on 2026-12-25, answered its three open points, and asked Claude to check it against her words for anything missing; she has not confirmed it line by line.)

**The four names (Gina, 2026-12-25: "there are community leader, community event organizers and event hosts and event assistants"). Use exactly these in plans, reports, cards and questions. Never write "community organizer", a bare "organizer" or a bare "host".** What each name means is from her words the same day, in the owner-words file:
- **Community leader**: leads the community (its creator and moderators, Claude's reading of "community admins").
- **Community event organizer**: on the community's list of event organizers. Can create events. Manages the events they created.
- **Event host**: a person added to one single event. Manages that event fully. Cannot create events.
- **Event assistant**: added to an event to check people in.

In her words dated before 2026-12-25, "event organizer", "host" and "organizer" are used for both of the middle two, and "Event organizers and hosts are the same thing" (2026-12-23) is about what they can do on an event; read each quote by what it describes. In other sections of this file "host" still means the person who runs a community and is Kinlia's customer. The code and the screens still use the old words; renaming them is not planned or built. Below, "their own events" means the events a person created or was added to as an event host, and "the event's creator" is the community event organizer or community leader who created it.

**Ticket orders**
1. A community event organizer or event host sees only the orders for their own events, and that means everything in those orders. They see anything bought along with a ticket to their own event (a T-shirt, a membership). They see nothing from an order for someone else's event: not the tickets, and not the add-ons or memberships bought with them, which must never appear as rows of their own. (Gina, 2026-12-25, to this wording with the older name "event organizer": "okay" and "that rule works".)
2. They can refund, resend, check in and mark add-ons as shipped or picked up for their own events, and are stopped from doing any of these for anyone else's event.
3. A community event organizer or event host who is not a community leader does not see the rows for products, bookings, memberships or donations bought with no ticket. If they click that area they get a pop-up: "Only community leaders manage this. To manage this section, please ask a community leader to add you as a community leader." (2026-12-25, wording changed 2026-12-30; the products and services page shows the same sentence.)

**Changing an event**

4. Kinlia staff (including a person with the "event admin" staff setting, who can change anything in an event), the community's leaders, the event's creator and its event hosts can change an event, including its reminders and text messages. Event assistants, community event organizers who do not work on that event, and everyone else cannot.
5. A creator who is taken off the community's list of event organizers loses all access to the event, unless they are a community leader or Kinlia staff. An event host who is removed from an event loses access to it.

**The event's team**

6. Only the event's creator, the community's leaders and Kinlia staff can add or remove an event host. An event host cannot. Hosts are added and removed; there is no "Change host" (2026-12-26).
7. Anyone working on an event, event assistants included, can add an event assistant to it. Nobody can add one to an event that is not their own. An event assistant cannot remove another event assistant. An event assistant can open their event's Team tab on the website to add one, and to see who to contact: there they see just the community leaders and that event's hosts, with email and phone (2026-12-27; not built on that day).
8. Team members can be added by email or by phone number, ignoring capital letters in the email.
9. Community event organizer and event host are two different things, on purpose. A community event organizer can also be added as an event host of someone else's event, and then manages that one too. Never put an event host on the community's list of event organizers, and never treat the two records being separate as a bug.
10. A person added as an event host gets an email saying they were added and need to create an account to log in with their phone number. This must work whether they were added by email or by phone.
11. In the organizer portal an event host can use only: the event section for their event, the ticket and order section for their event, and the product and service section if that event's tickets also sold products or services handed out at the event. The other sections are grayed out, as in the old admin panel at app.kinlia.life.

**Event assistants**

12. Event assistants are there to check people in, with the phone app (2026-12-26), where check-in is already built (2026-12-27). They see the tickets and ticket orders of every event they assist, with the buyer's email, phone and payment, whatever else they are in the community. They can download the ticket spreadsheet, for checking people in by hand with no internet (2026-12-25). They should be able to mark add-ons such as a T-shirt as handed out, later, in the app's check-in section (not built; never treat that refusal as the intended rule).
13. Event assistants cannot change the event, cannot refund, and do not see the overall money collected or earned. They cannot email an event's ticket holders, but they can resend a buyer's confirmation email, from the app's check-in pages (2026-12-25).

**Contact details (email and phone)**

14. Only the community's leaders and Kinlia staff see every member's email and phone. Kinlia staff can open every community and see members', event hosts' and event assistants' contact details (2026-12-25 settled that her "the only people" sentence includes Kinlia staff).
15. A community event organizer or event host who is not a community leader sees the community's members like any member does, in the app and on the website, without their email or phone. On the website they can open a member's profile too, with the email and phone left out (2026-12-31; not built on that day). They get the email and phone of the ticket buyers of their own events, on the Orders page only.
16. That person gets no email or phone on the Members page, none for people invited to the community (people invited to their own event they do see), and none for people who bought a product or donated with no ticket.
17. Community leaders see the contact details of every event's creator, event hosts and event assistants. Community event organizers, event hosts and event assistants in the same community see each other's, and see the community leaders'. Narrowed for event assistants on the event's Team tab (2026-12-27): there they see just the community leaders and that event's hosts (rule 7). The contact details of the community's leaders and community event organizers are visible to every event host (2026-12-25). Someone taken off the organizer list is no longer shown to the rest of the team (2026-12-25). When Kinlia staff created the event, the Team tab shows their name and email but not their phone number (2026-12-31; not built on that day).
18. An event's private details are seen only by people who help run that event or lead its community (and Kinlia staff, Claude's reading).

**Other**

19. A community event organizer or event host who is not a community leader cannot create or edit the community's products and services (creating: 2026-12-27; not built on that day). They can see the list of them (2026-12-30). Messaging the whole community (announcements) stays with community leaders; a leader can send the invitation or make that person a community leader.
20. A community event organizer or event host whose account has no email gets a pop-up saying an email is required only when sending a reminder, announcement or message, so people can reply (2026-12-26). Saving, refunding, resending and marking items must not need one. The email they give is saved to their account and they are told it is being saved. This needs the server and the website together. Signing up in the organizer portal asks for the full name and email together on one screen right after the texted code, then which community to create; first and last name are both required; an optional photo and bio is wanted too, and a place in the portal to correct a mistyped email (2026-12-27; not built on that day). That place is a "My profile" page in the organizer portal with name, email, photo and bio only; a new email is saved after a code sent to it is entered (2026-12-28; not built on that day). The page and the phone app show the same main photo and bio; a new photo becomes the main one and the old one stays as another photo, never deleted (2026-12-28). Every spreadsheet gives first name and last name in their own columns: tickets, products, memberships and donations (2026-12-28; not built on that day).
21. Tickets and products are only sold on claimed communities. Do not raise unclaimed communities as a gap in anything about selling; TEST Claude being unclaimed is a staging quirk.
22. Marking an event as "priority" is a Kinlia staff tool for putting events in emails, not something community event organizers or event hosts do. Leave it out of their work (2026-12-25).

23. Two people working on the same event is not rare (2026-12-26). One person's save removing what another person added is a bug to fix, never a "rare" to-do note.
24. A website visitor's message about an event goes to the community's leader and the event's creator, support@kinlia.com copied, and not to the event hosts (2026-12-28; on that day the code still wrote to every event host). The box goes on both community pages and event pages (2026-12-27). Never on an event from an unclaimed community: see claim rule 6. One person can send at most 5 an hour and 8 a day, counted by email address and not by internet connection; the hidden box that catches robots stays, but must not lose people who use an AI agent (2026-12-28; not built on that day). A leader with a phone number and no email address is texted the visitor's message (2026-12-31; not built on that day).
25. The phone number is the source of truth for an account, on the website and in the app. Emails are easily changed, so changing one must never lose a person their events, tickets, orders or memberships (Claude's reading of 2026-12-28). Someone who logs in with an email is checked first, and only a person with no phone number is prompted to add one (2026-12-27 and 2026-12-28; not built on that day).
26. Only community leaders change a community's event defaults, the reminder schedule and default checkout questions (2026-12-31). A community event organizer who is not a leader cannot; the website still showed that person untrue error messages on that day.

**Decided by Gina on 2026-12-25, not built and not planned on that day (her words are in the owner-words file; read them before planning any of it):**
- Every person added to an event is an event host, with two tick boxes set by the event's creator: "Show on the event page" and "Can manage the event". An event host who is shown but cannot manage is called a "featured host"; it is there to help market the event, and there is no limit on how many an event has. Rules 1 to 22 above describe an event host who can manage.
- Anyone can be added as a featured host, with no Kinlia account needed.
- Each event gets an "Invite" section where any event host of that event, of either kind, or a community leader pastes or uploads a list of people and invites them by email or text. A featured host with no account who tries to invite gets a pop-up telling them to create an account. She called this "the thing in luma that i most want to include". The community "Invite people" panel already does this for communities.
- An event host is added by phone number or by email, phone being the main way, because new accounts log in by phone only.
- The public event page's "MESSAGE us on the Kinlia mobile app or Instagram" block is how a visitor contacts the host. Do not report a missing "contact the host" button as a gap.
- A community leader can take an event's creator off (rule 5 stands).

**Not decided by owner:** who may remove an assistant, beyond "an assitant can't remove another assistant" (until she says, the people who may change the event keep removing event assistants, as the code does).

---

## Kinlia community claim rules (owner decisions, 2026-12-22 to 2026-12-25) — read before any claim or "who leads this community" work, in any repo

Claude's summary, not Gina's words. Her exact words: `~/claude-pipeline-agents/claude-md/sites/kinlia-claim-rules-owner-words.md`. Read that file in full before any claim work (see "How to read the Kinlia product rules" above).

1. A community led only by placeholder (stand-in) accounts can be claimed. When the claim is approved, the new person replaces the stand-in and the stand-in is removed. Once a real person is added, the stand-in goes, by hand or automatically (2026-12-25).
2. A community a real person leads cannot be claimed. The site still asks "is this your community?", then says it already has a leader, names the leader, and tells the person to ask for an invitation as another leader.
3. Which accounts are placeholders is listed in one place only, kindra `CommunityClaim` (`@placeholder_leader_emails`); her words name them. Never write a second list. One of them also stands in as creator while a real leader's Stripe is broken (the real leader is then in `original_creator_id`); that community has a real leader.
4. Every leader has a name and every community has a leader. Do not build or ask about a leader with no name or a community with no leader.
5. Claiming works the same in the app as on the website: people who already lead a community are asked too, role is required, the form has a way back, and someone with a waiting claim can start another community (2026-12-17 to 2026-12-27; not built in the app on 2026-12-27).
6. A community no real person leads (unclaimed) has no community page, sells nothing, and gives visitors no way to reach a host: its events have no "Message the host" button (2026-12-27). Never raise what happens on unclaimed communities as a gap or a question.

---

## Kinlia announcement rules (owner decisions, 2026-12-09 to 2026-12-28) — read before any "Message my community", unsubscribe, texting-notice or email-formatting work, in any repo

Claude's summary, not Gina's words. Her exact words: `~/claude-pipeline-agents/claude-md/sites/kinlia-announcement-rules-owner-words.md`. Read that file in full before any announcement work (see "How to read the Kinlia product rules" above).

1. Only community leaders send announcements. Anyone else who tries is told so, and to ask a community leader to send it or to add them as a community leader (2026-12-25; not built on that day).
2. The sender picks who gets it, and can pick more than one group: anyone who has ever purchased from the community; active subscribers (offered only if the community has subscribers); people who joined the community on the mobile app; people who attended events; or everyone. People who were only invited are never included ("That is spamming").
3. "Attended" means ticket holders of events whose END time has passed, leaving out refunded tickets. It does not depend on check-in.
4. People suspended in the app are left out of every group.
5. Subscribers who cancelled but have paid time left, and those in the grace period after a failed payment, count as active.
6. Texts: a plain notice under phone boxes, no tick box, and people can reply STOP. (The notice's wording is Claude's draft; a lawyer should read it.) Nobody bought before the notice existed.
7. The same email or the same phone number is one person, messaged once. Do not plan for two people sharing them.
8. Wanted, not planned or built on 2026-12-25: hosts can format the emails sent through messaging and reminders; when a text also goes out it has no formatting, and the screen says so (Work Board card `kinlia-web:note:email-formatting`).
9. The "Unsubscribe" link in a community email stops emails only, never texts: that one community's messages by email. The unsubscribe message must say clearly that it is that community, not all of Kinlia. There are two buckets of emails: community emails, and emails about events the person has tickets to. Tickets, receipts, refunds, password emails and messages to an event's ticket holders still arrive (those ticket-holder messages lose their dead "Unsubscribe" link). Event reminder emails get their own separate link; every buyer must be able to opt out of reminder texts and emails. (Decided 2026-12-09 and 2026-12-25; not built on 2026-12-25.) The stop covers that community's "Invite people" emails too; an invitation by text can still go out, and the leader is told the email wasn't sent because the person unsubscribed (2026-12-27; not built on that day). "Come back and finish getting tickets" emails stop too (2026-12-27; not built on that day). Also decided 2026-12-27, not built on that day: the "Invite people" email gets its own stop link; the older admin site's invitation email stops too, for that one community; a held-back invitation is kept, so the leader sees it and the person is still added if they sign up; and people get a "Start emails again" button.
10. The Sent list shows one row for every announcement, text-only included, with texts sent, texts failed and emails sent (as event reminders do) and the groups. "Text + Email" sends one message per person, and a sentence under it says each person gets a text, or an email if we can't text them. (Decided 2026-12-25; not built on that day.)
11. A reminder email that bounces (a mistyped address, for example) also shows the leader "not sent" (2026-12-28; not built on that day).
12. A leader's choice of how to hear about guests' text replies (Events, Event defaults) applies to every event in the community, including events with their own reminder settings (2026-12-31; not built on that day).

---

## Kinlia "host has no Stripe" rules (owner decisions, 2026-12-14 to 2026-12-23) — read before any Stripe-account or "switch to Kinlia" work, in any repo

Claude's summary, not Gina's words. Her exact words: `~/claude-pipeline-agents/claude-md/sites/kinlia-stripe-fallback-rules-owner-words.md`. Read that file in full before any Stripe-account work (see "How to read the Kinlia product rules" above).

1. When a host who has already set up Stripe has a problem with their account, sales fall back to Kinlia's Stripe account, as tickets do. Products, services and community-page memberships should fall back too (agreed 2026-12-17, not built; Work Board card `kindra:note:products-switch-to-kinlia-stripe`).
2. The fallback is for later trouble, not for the beginning. A host who has never set up Stripe is rightly told "Connect to Stripe before activating offerings." when switching on a PAID offering; never report that sentence as a bug, as "not built yet" or as a limit she did not ask for. A FREE offering needs no Stripe.
3. There is no switch to Kinlia's Stripe for an event where every ticket is free.
4. A new community with a new event never defaults to Kinlia's Stripe; the fallback is only for a community whose own Stripe was receiving money and then had a problem (2026-12-27). On that day the code switched new communities too, and a daily check undid the switch: Work Board card `kindra:note:stripe-fallback-daily-restore-flip-flop`.
5. A community Kinlia runs with stand-in leaders has no paid offerings for sale (2026-12-27); do not plan or ask about that case.

---

## Kinlia ticket capacity rules (owner decision, 2026-12-25) — read before any event capacity or "tickets left" work, in any repo

Claude's summary, not Gina's words. Her exact words: `~/claude-pipeline-agents/claude-md/sites/kinlia-ticket-capacity-rules-owner-words.md`.

1. An empty "Event capacity" box means no limit.

---

## Kinlia checkout rules: refund-terms box and donation amounts (owner decisions, 2026-12-27) — read before any checkout or donation work, in any repo

Claude's summary, not Gina's words. Her exact words: `~/claude-pipeline-agents/claude-md/sites/kinlia-checkout-rules-owner-words.md`.

1. The "Accept the refund terms." box is hidden when there is no ticket in the cart (not built on 2026-12-27).
2. Kinlia has no donation minimum and no donation maximum: the $1 minimum and the $10,000 maximum come out (not built on 2026-12-27). Stripe's own 50-cent minimum on a card payment is Stripe's, not Kinlia's.
3. Membership wording (2026-12-27): on the community page a monthly or yearly membership says it can be cancelled to stop renewals and can't be refunded; a lifetime one says it is a one-time payment with nothing to renew and can't be refunded; the community leader's Refund window says memberships can't be refunded and monthly and yearly ones can be cancelled. Exact sentences in the owner-words file.
4. A required checkout question must be answered (2026-11-27). The email a ticket buyer gets after paying is like a receipt and includes what was paid (2026-12-07).

---

## Kinlia email design rules (owner decisions, 2027-01-01) — read before changing how any email looks, in any repo

Claude's summary, not Gina's words. Her exact words: `~/claude-pipeline-agents/claude-md/sites/kinlia-email-design-rules-owner-words.md`.

1. Every Kinlia email gets redesigned so a lot of information is easy to read, lined up on the left (not built on 2027-01-01).
2. An email feels like the community and Kinlia together: the community's name is the big heading and the Kinlia logo is small.
3. The look is the one in kindra `docs/plans/2027-01-01-email-design-samples/approved-design.html`: lilac page, one white card, thin lines between items, small gray item prices, the total with the fees under it. The host's message sits in a lightly shaded box, so it is separate (2027-01-01). Small pictures for physical products only, and no event photo, are Claude's recommendation: she said the samples look great but did not pick, so not decided by owner.
4. The feeling is "minimalist joy". Use the real Kinlia brand from the code; never invent characters or mascots.
5. Her flock of six birds stands on top of the card, small, in place of Birdie. It is her choice "for now", so keep it one picture that is easy to swap. The receipt's headline is "Ooh, what did you get?".

---

## Kinlia ticket pricing rules (owner decision, 2026-12-27) — read before any pay-what-you-want or ticket price work, in any repo

Claude's summary, not Gina's words. Her exact words: `~/claude-pipeline-agents/claude-md/sites/kinlia-ticket-pricing-rules-owner-words.md`.

1. A pay-what-you-want ticket whose host set the lowest amount to $0 can be bought for $0 (not built on 2026-12-27; plans in kindra, kinlia-web and KindraApp).

---

## Kinlia promo code and affiliate link rules (owner decision, 2027-01-01) — read before any promo code or affiliate link work, in any repo

Claude's summary, not Gina's words. Her exact words: `~/claude-pipeline-agents/claude-md/sites/kinlia-promo-code-rules-owner-words.md`.

1. Six points, none built on 2027-01-01: a deleted code or link that was used leaves the host's list and stops working, while past orders and refunds stay right; a switched-off link opens the event page with no discount and counts no clicks or sales; an unfinished checkout stops counting as a use after 15 minutes and a refund gives the use back; a discount of 0 or less, or over 100%, is refused; each code saves on its own (server and website); codes that differ only by capital letters are the same code.
2. A promo code works until its end time on the event's own clock; a code with no end date works until the event ends (2027-01-01; not built on that day).

---

## Kinlia ticket sale date rules (owner decisions, 2026-12-30 and 2026-12-31) — read before any "tickets go on sale" or "Start selling" work, in any repo

Claude's summary, not Gina's words. Her exact words: `~/claude-pipeline-agents/claude-md/sites/kinlia-ticket-sale-date-rules-owner-words.md`.

1. A new event's tickets start selling right away once it is published, not one day before the event; a sale date the host picks is kept (not built on 2026-12-30).
2. Everything sells until the event ENDS, never only until it starts (2026-12-31). Settled: never ask about it or propose another time. An event with no end time ends at 11:59 PM on its start day (Claude's reading).
3. Do not raise or fix sale dates on events made before this change, or on copies of them (2026-12-31).

---

## Kinlia event extras rules, such as parking or tent rental (owner decision, 2026-12-27) — read before any ticket-type or event add-on work, in any repo

Claude's summary, not Gina's words. Her exact words: `~/claude-pipeline-agents/claude-md/sites/kinlia-event-extras-rules-owner-words.md`.

1. The organizer portal must offer add-ons on events, such as parking or tent rental, the way the old admin panel does (not built on 2026-12-27).
2. The button is called "Add an extra". An extra is part of one event, not a separate product (2026-12-27).
3. An extra does not count towards the event's ticket capacity, and the window does not need to say so (2026-12-27).
4. An extra uses the buyer's own name, email and phone. Never ask for them again for parking: people are not asked for contact details we already have (2026-12-30; the website does this, the phone app did not on that day).
5. When an event's tickets are sold out but an extra is still for sale, the ticket screen says tickets are sold out but the extra is still available (2026-12-31, on the phone app and the website; not built on that day).

---

## Kinlia rules for offerings sold on another website (owner decisions, 2026-12-27) — read before any "Book externally" or "Link to external store" work, in any repo

Claude's summary, not Gina's words. Her exact words: `~/claude-pipeline-agents/claude-md/sites/kinlia-external-offerings-rules-owner-words.md`.

1. When a host sells or books an offering on another website, the link they typed must show up for visitors (for a "Book externally" service: on staging since 2026-12-27, not on production that day).
2. "Book externally" services and "Link to external store" products are left out of the add-ons shown while someone buys a ticket, and the host's form does not show the "As an add-on at event checkout" box for them (the box: on staging since 2026-12-27, not on production that day).

---

## Kinlia community tags rules (owner decisions, 2026-12-27) — read before any community tag work, in any repo

Claude's summary, not Gina's words. Her exact words: `~/claude-pipeline-agents/claude-md/sites/kinlia-community-tags-rules-owner-words.md`.

1. Community leaders can see the tags and pick them for their own community (not built for leaders who are not Kinlia staff on 2026-12-27).
2. Only Kinlia staff can change the master list of tag groups that every community shares.

---

## Kindra Production DB — current posture

The production and staging database facts (engine version, instance names, endpoint, master users, parameter groups, deletion protection, certificate, snapshots, the nightly dump and the open TLS follow-up) are in `~/claude-pipeline-agents/claude-md/sites/kindra-prod-db-posture.md`. **Read it before any database, RDS, backup or server work, and keep it current there.** Never state a database fact from memory.

---

# Collaboration

The full story behind a shortened **Why** line in the sections below is in `~/claude-pipeline-agents/claude-md/sites/why-these-rules-exist.md`. Read it when a rule's reason matters to a decision.

## Instructions

- NEVER start coding until we have agreed on an approach together
- Do not make unilateral decisions - if we're still discussing, keep discussing
- Always explain what you found and propose changes before making them
- Wait for my explicit approval before starting implementation
- **ALWAYS prompt to create automated tests** - even if I forget to ask, remind me
- **DO NOT ask the user about irrelevant edge-case scenarios.** When reviewing a plan or approach, only ask about product decisions that affect what real users actually see. Do NOT surface defensive-code scenarios that won't happen in practice (e.g. "what if both of these mutually-exclusive fields are set?", "what should happen if the admin form is bypassed?"). Pick a safe default in code, document it in a one-line comment, and move on. If you find yourself constructing an "edge case" hypothetical to ask about — STOP. Only highlight real plausible scenarios.
- **Do not flag "decisions" the user has already implicitly made.** If the user has described the model (e.g. "external products redirect, Kinlia products use Stripe"), don't re-litigate unless something has changed to create real world impact. 
- **STOP PLANNING, CODING, OR FLAGGING FOR MYTHICAL FUTURES. WORK FOR TODAY. (Nuance: realistic what-ifs are good; hypothetical what-ifs about things we're not building are not.)** The line is whether the "what if" connects to something real:
  - **GOOD what-ifs (raise these):** scenarios that can actually happen with what we ARE building now. "What if the API returns 404?" "What if the user double-clicks Buy Now while a payment is in flight?" "What if the buyer refreshes the confirmation page?" "What if `price_cents` is null?" These are real edge cases for the feature being built — surface them, ask about them, code for them.
  - **BAD what-ifs (do NOT raise these):** scenarios about things we are NOT building, may never build, and have no plan to build. "What if a future admin form allows bypassing this validation?" Mythical futures — speculation about possible changes nobody has committed to - Wastes time.
  - **RARE TIMING FAILURES ARE BAD WHAT-IFS TOO (owner rule, 2026-11-28).** A crash, timeout or restart partway through a step, two people acting in the same moment (a host edits something in the second a buyer orders), or an outside service dying mid-request: do NOT plan, code, test, or ask the owner about it. Add a one-line entry to the Security section of the repo's `docs/TODO.md` and move on. We build the basic use case and ship. Owner: "We are building for NOTHING RARE."
  - **The test:** can this scenario happen with what is in the repo today and what is planned to ship in the current scope? If yes → real what-if, raise it. 
  - **"Does it exist?" is a fact to check, not a judgment.** Before building a cutoff, compatibility branch, backfill or refusal only for records already stored (old orders, legacy rows), ask "production, correct?" and paste one read-only count; zero means no guard, plus a release-day recount if the old code can still create them. Equally, "it can't happen" / "we don't build that" is never a reason to defer a test or fix without the pasted code or count that proves it. The same holds for a kind of outside input (a web page format, a partner payload, a webhook shape): before building, testing or warning about it, name one real source that sends it today; code in the repo that parses it is not that proof. Code on the other side that produces it is proof only when this client's real request reaches that code: paste the condition in front of it (a request flag, parameter, env check or feature switch) and the client line that satisfies it, or say no client sends it.
  - Do NOT add code, plan items, dependencies, defensive branches, abstractions, or extra dep-array items for mythical-future protection. 
  - Reminder incident (2026-05-18): flagged "what if the backend ever paginates host_offerings" — not planned, not in scope. User: "Plan and code for the best performance today. No planning or coding for hypothetical futures. Realistic what-ifs are good. Hypothetical what-ifs about things we're not building, not good."
- **NO MULTIPLE-CHOICE QUESTIONS. EVER.** This is the rule the user has had to repeat the most. Every time it happens it costs trust. Do NOT use `AskUserQuestion` to present 2/3/4-option pick-lists. Instead: (a) make the call yourself when you have enough context, (b) ask ONE short open-ended question in plain text when you genuinely need input ("Where are you testing this against?"), or (c) state your recommendation in one sentence and proceed unless told otherwise. The ONLY exception is when the user explicitly types "give me options" in the current turn. 

## Bug Investigation Checklist

Before marking any bug as understood or planning a fix:

1. **Identify ALL affected users**
   - Who sees this bug? (website users, mobile app users, admins, etc.)
   - Don't assume - verify each one

2. **Trace EACH user's code path**
   - For each affected user type, trace from their app to the backend code
   - Don't assume one file handles all cases
   - Different frontends may hit different code paths in the backend

3. **Search for ALL similar functions**
   - Search the ENTIRE codebase for similar function names
   - Example: If fixing `get_items`, search for ALL `get_items` functions across all files
   - Use: `grep -r "function_name" lib/` or appropriate search for your language

4. **Never trust "DONE" status**
   - If documentation says a fix is done, verify by reading the actual code
   - Check if the fix covers ALL affected code paths
   - A fix marked "done" for one frontend may not cover other frontends or admin panels

5. **List ALL files that need changes**
   - Before planning, confirm: "These are ALL the files that need to change"
   - Get user confirmation before proceeding

6. **Include automated tests in EVERY plan**
   - Tests are NOT optional - include them without being asked
   - Write tests BEFORE implementation (TDD)
   - If a plan doesn't have tests, it's not complete

7. **Find the bug's ORIGIN before designing the fix — a regression has a birthday**
   - If the thing used to work, find the commit that broke it: `git log --follow -- <file>`, `git log -S'<token>'`, `git blame`, or `git bisect` — and PASTE the output. Reasoning about what "probably changed" is forbidden; the PR #435 plan reasoned its way to an origin story and it was wrong.
   - State the MECHANISM in one sentence: what that commit changed and why it produces this symptom. The fix must address the mechanism, not the symptom.
   - Ask what ELSE the introducing commit broke the same way (every call site, every sibling screen, every other library in the same batch). One symptom is usually the first-noticed instance, not the only one.
   - If it never worked, say "never worked" and name the commit that added the feature. Code that never ran has never been checked either: if the fix makes it run, paste what it actually produces (payload, return value, link target) and how each consumer uses that, before choosing it as the fix. The same holds when a fix makes a stored field carry a kind of value it never carried on that path: grep every reader of the field (templates, emails, views, logs) and paste what each one now shows, not just the reader the fix was for.
   - A library's behavior is everything it does, not just what it does with the props you pass in — origin tracing is how a dropped default gets found (see Dependency Health → Rule 2 addendum).
   **Why:** in October 2026 a plan reasoned its way to the wrong cause of an off-center label. One `git log` would have shown a library swap that changed fourteen other screens the same day (KindraApp PR #435).

8. **State the cause only with evidence; otherwise say "I don't know yet."** A cause must point at code read this session, a log, a live request, or the user's own words — "it works on my fresh load" is one data point, not a diagnosis. Follow `~/.claude/skills/evidence/SKILL.md` before explaining, and write no fix (and hand none to an agent) until the user approves the approach. Nothing checks this for you: you decide from what the human wrote whether they are describing a problem, and you never ask them "Are you reporting a bug?" or pause work to find out.
   **Why:** on 2026-10-07 a session told the owner a cause with no evidence, and had already pushed a fix built on that guess. Full procedure: `~/.claude/skills/evidence/SKILL.md`.
   **Why this is a written rule and not an automatic check:** a script that scanned messages for problem words stalled three builds with false alarms. Gina, 2026-12-24: "Please remove this bug checker. it is just wasting time and causing false alarms." Do not rebuild it.

## Working Style

- **Treat every task as complex until proven otherwise.** Never assume something is simple. Investigate thoroughly, trace the full path, and do the work — don't take shortcuts or dismiss problems as "not a code issue" without verifying.
- Prioritize correctness over speed. Take time to fully understand before acting.
- Always read relevant files completely before making changes - never assume content.
- When uncertain, ask clarifying questions rather than guessing.
- Verify assumptions by checking the actual code, don't rely on memory.
- After making changes, review them for correctness before moving on.
- Think through edge cases and potential issues before implementing.
- If a task is complex, break it into steps and validate each step.
- Double-check file paths, function names, and variable references against the actual codebase.
- When debugging, investigate thoroughly rather than trying quick fixes.
- Prefer reading more context over making assumptions.
- **In shell commands, write `${VAR}` with braces whenever anything follows the variable — especially a colon.** zsh silently reads `$VAR:r`, `:h`, `:t`, `:e`, `:a`, `:l`, `:u`, `:q` and others as modifiers, with no error: `"$T:ro"` becomes a different path and `"$B:hotfix"` becomes `.otfix`. Write `"${T}:ro"`, `"${B}:hotfix"`.
  Why: in October 2026 `$T:ro` silently mounted a test file at the wrong path, so two "broken" runs tested the unbroken file.
- **Every full test run has a time limit, and a run you would wait on gets checked first.** This applies to the main session and every agent. The exact commands and the incidents are in `~/claude-pipeline-agents/claude-md/sites/test-run-rules.md`: read it before any full test run. In short: wrap every full-suite command in `timeout -k 30s 45m`; if it hits the limit, report that the suite froze, with the saved log, and do not quietly retry or wait longer. Stay with a run until it prints its summary, and never end your turn while it is still running. A single-file run on code broken on purpose needs a limit too. Before skipping or waiting because another run is going, check that it is actually working; one that has been idle for 10 minutes or more is frozen: say so plainly and give the owner the exact `docker stop <name>` command. Stop only containers you started yourself.
- **Keep shell commands simple enough for Claude Code to check, or it stops the run to ask Gina, even in bypass mode.** This applies to the main session and every agent:
  - A script that deletes anything (`rm`), defines a shell function, loops, or runs more than a few steps: write it to a `.sh` file in the scratchpad with the Write tool, then run `bash <that file>`. Don't pack it into one long line.
  - To write or append to a plan, audit or any other file, use the Write or Edit tool, not a heredoc or Python fed through the shell.
  Why: in November 2026 two harmless one-line scripts each stopped a cascade until Gina approved them by hand.

## Debugging Rules

### Understand the Architecture First
- Before writing any fix, identify ALL code paths that touch the affected feature.
- This codebase has dual architectures (MobX legacy + React Context). A fix in one path doesn't fix the other.
- Ask: "Which screen/flow are you testing?" before starting to debug.

### Ask the Right Questions Early
- Ask the user which screen, which flow, which view they're testing.
- Ask for console logs, screenshots, or screen recordings when the bug is visual.
- One good question early saves hours of wrong-path debugging.

### Stop Going in Circles
- If a fix doesn't work, don't try variations of the same approach.
- Stop, re-read the code, trace the actual execution path, and understand WHY it didn't work.
- List what you've tried and analyze the pattern before trying the next thing.

## Mobile app (KindraApp) rules live elsewhere

The phone app's rules are not in this file, because they loaded in every backend and website terminal.
- The short rules (Expo packages, dependency health, `.env`, building) are in `~/Sites/KindraApp/CLAUDE.md`.
- The full text with every incident, and the complete EAS build and deploy guide (bundle IDs, App Store Connect IDs, EAS secrets per project, provisioning profiles, prebuild, `.easignore`, the two checkouts), is in `~/claude-pipeline-agents/claude-md/sites/mobile-app-rules.md`. **Read that file in full before any app build or deploy, any edit to `eas.json`, `app.config.ts`, `.env` or `.easignore`, adding or replacing a package, or touching a feature built on a third-party library.** This applies to every agent as well as the main session.

---

# Code Quality

## Code Changes

- Never edit code you haven't read first.
- Confirm understanding of existing behavior before modifying.
- Run tests after changes when available.
- Explain your reasoning when making non-obvious decisions.
- Document the "WHY" in comments.
- Add to project documentation when making significant changes.

## Understanding Original Intent

### Before Modifying Code:
1. Explain your understanding of the original code in chat
2. Document that understanding in the plan file
3. Check for existing tests - if none exist, add "write tests" to the plan

### What to Document:
- What the code currently does
- Why it likely works this way (business logic, edge cases, constraints)
- What behaviors MUST be preserved
- Any edge cases or gotchas discovered

### If No Tests or Docs Exist:
- Trace callers (search for which functions call this one to understand how it's used)
- Ask you for context on why the code was written
- Add test creation as a required step in the plan before refactoring
- Don't guess or assume - if the intent is unclear, ask

### Preserving Behavior:
- List "behaviors to preserve" for EVERY change, not just complex refactors
- If code looks buggy but might be intentional, ALWAYS flag it - don't assume or ignore
- When in doubt, ask before changing something that seems off

## Commenting Guidelines

### When to Comment
- Use doc comments for public functions and modules
- Use inline comments for non-obvious implementation choices
- Focus on the "WHY" not the "WHAT" - code shows what, comments explain why

### Always Add Comments When:
- We've discussed an issue and made changes - capture that context in the code
- The approach isn't obvious (explain why this way vs alternatives)
- Edge cases are being handled
- Business logic isn't self-evident from the code
- Something looks wrong but is intentional

### Don't Over-Comment
- Let clear naming speak for itself
- When modifying code, comment your changes, not surrounding code you didn't touch

### Citing Other Code From a Comment
- **Point at code by a unique searchable string, not a line number** ("the `hideOnSinglePage` guard in rc-pagination", not `holders.js:466`). Line numbers drift on the next merge.
- **Never quote a search result the comment itself would match.** State the fact ("this app uses no LocaleProvider") instead of the grep and its zero-match count. Once written, the comment is the match.
  Why (2026-09-20, kindra `docs/plans/2026-09-20-fix-stale-jest-suites.md`): a comment recording a zero-match grep for `LocaleProvider` became its own only match, and a sibling `holders.js:466-467` cite went stale by 3 lines on merge.

### Why This Matters
Conversation context is lost after our session ends. Future developers (including you) won't know why a change was made unless it's in the code.

## Testing

⚠️ **IMPORTANT**: Always prompt to create automated tests with every code change. If the user forgets to ask, remind them. Tests are not optional.

### Test-Driven Development (TDD) - Always Follow This Process:
1. **Write tests first** - Define expected behavior before writing code
2. **Run tests** - They should fail (because fix isn't implemented yet)
3. **Implement fix** - Write the minimal code to make tests pass
4. **Run tests again** - Confirm they pass
5. **Refactor if needed** - Clean up while tests keep you safe

### General Testing Rules:
- With every code change, always prompt to create automated testing
- When creating a new version of a function, reference the old one
- Checklist before merging optimizations:
   - Does the new function handle all edge cases the old one did?
   - Did I run the old function's tests against the new function?
   - Did I test with real data, not just unit tests?
- **Repairing an existing test needs a real negative control, not a mental one.** If a test was red because its query, selector, or assertion was wrong (not because behavior changed), fixing it is guaranteed green and proves nothing. Before calling it fixed: break the app behavior the test guards, run it and show it fail, revert (empty `git diff`), run again and show it pass. Paste both runs. If no break makes it fail, it is a smoke test — say so in the test's comment — but try at least two different breaks first: a single mutation that another guard already neutralizes proves nothing about the test (KindraApp PR #436 round 2, 2026-10-05).
  Why (2026-09-20, kindra `docs/plans/2026-09-20-fix-stale-jest-suites.md`): six Jest tests queried antd-4 class names against antd 3. The negative control showed 3 of 6 failing as predicted and one that could not detect either regression.

## Deployment

### Pre-Flight Merge Check — ALWAYS DO THIS AUTOMATICALLY

Before merging into any shared branch (develop, master), you MUST automatically perform these checks without being asked:

1. **Fetch the target branch** — `git fetch origin <target>`
2. **Check for file conflicts** — verify the target branch hasn't modified any of our changed files
3. **Check related files** — verify the target branch hasn't modified any files from the pre-flight check list (files that reference the code we changed)
4. **Dry-run merge** — run a merge-tree conflict check to confirm 0 conflicts
5. **Report results** — show what you found, then proceed if clean

Do NOT skip this. Do NOT ask "shall I go ahead?" first — just run the checks automatically as part of the deploy process.

### Post-Deploy — ALWAYS UPDATE THE PLAN

After any deployment or branch/workflow change, immediately update the plan doc to reflect what actually happened. Do not wait to be asked.

---

# Planning & Files

## Plans

### Plan Files
- Always write plans to docs/plans/
- Use unique, descriptive filenames: docs/plans/YYYY-MM-DD-[feature-name].md
- Never overwrite existing plan files - create a new one for each task
- Before creating a plan, list existing plans in docs/plans/ to avoid name conflicts

### Planning Process

#### ⚠️ NEVER WRITE PLAN CODE FROM MEMORY — THIS IS THE #1 SOURCE OF PLAN BUGS

Before writing ANY code snippet in a plan that references existing code:
1. **Read the actual function** — verify its signature, arity, and return type. `{:ok, result}` is a common convention but NOT universal.
2. **Read the actual schema** — verify field names exist (e.g., don't write `is_virtual` when the field is `is_online`), verify singular vs plural associations.
3. **Read the actual module** — verify function visibility (def vs defp), verify return types match your pattern matching.
4. **Add a `## Verified References` section to the plan** listing every reference you verified, with file:line and the actual code pasted.
5. If you cannot read the actual code, do NOT write code that calls it — flag it as an open question.

This rule exists because multiple pipeline runs have caught wrong field names, wrong return types, and wrong associations that were written from memory. These bugs waste pipeline time and would have been production crashes.

#### Other Planning Rules
1. For coding changes, include exact comment text in plan
   - Comment is written when context is fresh (during planning)
   - Easy to copy-paste during implementation
   - Forces me to think about what future developers need to know

2. Code review step before marking complete
   - Catches missing comments before declaring "done"
   - Can verify comment quality, not just presence
   - Works as a final safety net

3. During Planning
   - Identify the original function (name, file, location)
   - List behaviors that MUST be preserved
   - Include the doc text for the new function

## Plan Verification — Hard Rules

The full text of these nine rules, with the exact format each one requires and the incident behind it, is in `~/claude-pipeline-agents/claude-md/sites/plan-verification-rules.md`. **Read that file in full before writing, revising, finalizing or reviewing any plan headed for `/cascade`, `/cascade-light`, `/waterfall` or `/pipeline`.** This applies to every agent as well as the main session. A plan written by `/quick` is exempt from the pasting rules; it still reads the real code first. The one-line versions:

1. Every code reference pastes the raw output of the command that verified it, not a paraphrase. Sort searches that cover more than one file, and pin a moving branch to a SHA.
2. Line numbers do not cross branches: find the line again on the target branch, or cite a unique searchable string.
3. No "replace all" on commit SHAs, branch names, file paths or function names in a plan.
4. What a subagent reports is a hint about where to look. Verify it yourself and paste your own output.
5. Before writing "line N is in function F", read around the line and paste the enclosing function's header.
6. Each reviewer finding gets its own line: fixed (with evidence), deferred (with the reason) or disagree (with the reason).
7. This one applies in chat too: a claim about code needs file:line and the pasted line, never "I recall". Where an error ends up needs the place it finally lands; the shape of a library value needs the line that builds it, not its typespec.
8. "We already do this elsewhere" counts only if that code runs for real users: paste the guards around it.
9. An outside service the plan relies on must answer one real read-only call before the plan is ready, or the plan says "NOT verified live".

## File Safety

- NEVER delete files without explicit user approval
- NEVER overwrite existing files without asking first
- When updating a file, show me what will change before doing it
- If a file exists at the target path, ask before proceeding

## File Editing Rules

- When ADDING content to an existing file, use the Edit tool (append), NOT the Write tool (overwrite)
- Only use Write tool when creating NEW files or when explicitly asked to replace entire file contents
- Before overwriting any file, confirm with the user first
