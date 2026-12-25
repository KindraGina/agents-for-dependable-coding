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

## Kinlia membership rules (owner's words, 2026-12-17) — read before ANY membership work, in any repo

Gina, 2026-12-17: "1) membership is subscription. 2) membership can be purchase on its own or part of a ticket check out but people are purchasing hte SAME THING whether they buy it on its own or part of ticket. THey are buying a subscription. 3) The subscription might be free or cost money. 4) the Subscription can be monthly, yearly or lifetime 4) Subscriptions can not be refunded. Mnthly and yearly can be cancelled. 5) Someone can purchase numerous membership alone or as part of a ticket purchase. They can purchas eone membership or five memberhipss. Claude keeps creating random restrictions."

Gina, 2026-12-17, later the same day: "All memberships are subscription.. not MOST. ALL". Never write "most memberships are subscriptions" or describe a second, non-subscription kind of membership. Where the code makes one (a one-off line on a ticket order), call it a bug.

Her earlier decisions that still stand:
- A membership names who it is for (email and phone). It can be bought for someone else. Never take the member's details from the ticket holders. (2026-12-17)
- Gina, 2026-12-22: "if someone is buying a membership for someone else, they need to provide names , email, phone."
- Gina, 2026-12-22: "a lifetime membership is a one time payment". Saying so to a host is correct wording, not a break of "all memberships are subscription".
- Gina, 2026-12-22: "no only Ana can controll the payment". Asked whether Ben, whose monthly membership Ana paid for, may turn it back on after it was cancelled, so that Ana's card is charged again. (Claude's reading, not her words: only the person whose card is charged can undo a cancellation; both can still cancel; on a free one both can undo.)
- Gina, 2026-12-23, on a membership bought with a ticket: "i don't think it is fair for kinlia to keep the extra 30 cents do you? shouldn't the charge be less if they buy it with a ticket?" Then, asked "should I remove that extra, so the buyer pays $65.57 instead of $65.94?" (a $50 ticket and a $10 monthly membership): "yes remove the extra 30 cents". (Claude's reading, not her words: the card's fixed fee is in the price once per payment, for monthly, yearly and lifetime; the first payment with a ticket is therefore a little less than a renewal, and the page shows both amounts; the host still gets the full listed price.)
- Gina, 2026-12-24: ".7% is confirmed." Said after being told a card was open asking her to confirm that membership renewal prices use Stripe's 0.7% Billing rate instead of 0.5% (a $10 monthly membership renews at $11.27 instead of $11.25). Do not ask her this again. (Claude's reading, not her words: the rate is `@stripe_billing_rate_permille` in kindra `price_calculator.ex`. Not confirmed by Stripe: whether it also takes the fee on the first payment of a membership bought with a ticket; Work Board card `kindra:note:first-payment-billing-fee-check`.)
- Gina, 2026-12-24, asked again to look up the rate in Stripe: "I alredy checked stripe and confirmed the .7% . you shoud have that saved." Kinlia's Stripe rate is settled. Never ask her to check it again, and never write that it is unconfirmed. (She had sent a screenshot of Stripe's dashboard assistant on 2026-12-23 saying "Pay as you go: 0.7% of Billing volume, with no recurring fees.")
- A host cannot end a lifetime membership. (2026-12-15)
- Buyer-facing wording is "subscribe", never "join" ("join" means the community page in the app). (2026-12-17)
- At event checkout a buyer can buy add-ons, memberships included, with no ticket. (2026-12-17)

How to apply:
- A membership bought with a ticket and one bought on its own must behave the same. Any difference in the code is a bug to fix, never a design to keep, explain or ask about.
- Never plan, build or recommend a refusal or limit for: more than one membership in a purchase, a free membership, a lifetime membership, or a membership at ticket checkout. Never plan a membership refund.
- Do not ask Gina any of these points again. If the code does something else, say "the code breaks rule N" and plan the fix.
- A technical limit (for example, Stripe needs one payment per subscription) is yours to solve behind the scenes. It is not a reason to restrict what the buyer can buy.

**Why:** between 2026-12-11 and 2026-12-17 terminals in kindra and kinlia-web each treated a ticket-checkout membership as a different, lesser thing (a one-off refundable line; one membership per order; no lifetime; no free) and asked her the same questions again. Each repo's terminal has its own notes and could not see the others' answers.

---

## Kinlia event organizer rules (owner's words, 2026-12-22) — read before any Orders or refund work, in any repo

Gina, 2026-12-22: "event organizer ONLY see ticket orders for their own events"

Gina, 2026-12-22: "if i have the event organizer for an event, i MUST be able to refund tickets."

What this means (Claude's reading, not her words): on the organizer portal's Orders page, a person who is an event organizer and not a leader of the community sees ticket orders only for their own events, and can refund tickets for those events. Anything paid for together with a ticket for someone else's event (an add-on, a membership) belongs to that hidden order and must not show up for them as a row of its own.

Where the code stood on 2026-12-22 (staging, community 2765): the ticket lists already follow the first sentence. The community product order list does not, so the code is wrong there (Work Board card `kindra:note:organizer-sees-other-events-addons`).

Not decided by owner: whether an event organizer sees the ROWS for products, bookings, memberships or donations bought with no ticket at all. The buyers' and donors' email and phone are settled: not sent (Gina, 2026-12-24, below).

Gina, 2026-12-22, later the same day: "event organizers have email and phone numbers for everyone attending their events.. not everyone in the community."

Where the code stood on 2026-12-22 (kindra `develop` after PR #2185): the code is wrong. An event organizer who is not a leader of the community is still sent every member's email and phone number by the community Members list, and can download paying members' emails and phone numbers. `KindraWeb.OrganizerAuth.authorize_community_access/2`, added that day, lets event organizers into those actions because the plan kept what they could already do. Do not ask her this again; plan the fix (Work Board card `kindra:note:organizer-sees-all-member-contacts`).

Gina, 2026-12-22, on who sees the contact details of the people running an event: "The people who can see the email and phone number of event's hosts and assistance are teh community leaders. The event hosts/organizers can see other event organizers and assistance at the same event, same as event assistants.. others working on the same event. Event hosts and organizer and assitance can see contact infor for community leaders so they can contact them."

Where the code stood on 2026-12-22 (kindra `develop` after PR #2185, per that day's intent check, which ran the request): the code is wrong. Any signed-in person can fetch another community's event and receive its hosts' emails and its assistants' names, emails and phone numbers. Do not ask her this again; plan the fix (Work Board card `kindra:note:event-team-contacts-open-to-anyone`).

Gina, 2026-12-23, asked "should Kinlia staff still be able to open every community and see these contact details?": "yes they still can." Kinlia staff keep opening every community and keep seeing members', hosts' and assistants' contact details; neither privacy fix above takes that away. Do not ask her this again.

Gina, 2026-12-23, later the same day, confirming two sentences a terminal had written for her: "i confirm this: "The only people who should see every member's email and phone number are the community admins".; and "People would see an event's private details only if they help run that event or lead its community."" Claude's reading, not her words: "community admins" means the community's leaders (its creator and moderators). Read word for word, "the only people" leaves out Kinlia staff, which disagrees with her "yes they still can." above; she was asked on 2026-12-23 which one holds, and until she answers, do not pick one. (Her sentence is about seeing an event's details; who may change an event she answered separately, in the next paragraph.)

Gina, 2026-12-23, asked "Should a person who is not Kinlia staff, not a leader of the event's community, and not working on the event be stopped from changing that event?": "Yes. Stop anyone who is not Kinlia staff, not a leader of the event's community and not working on the event from changing it."

Where the code stood that day (kindra `develop` after PR #2185): the code is wrong. A leader of any community can change an event in a community they have no part in (`Events.Policy` `:update_event` asks only "does this person lead any community?"; the 2026-12-22 probe changed another community's host and it saved). Do not ask her this again; the fix is planned in kindra `docs/plans/2026-12-23-event-team-contacts-only-for-leaders-and-same-event.md`.

Gina, 2026-12-23, later the same day, asked who besides Kinlia staff, the community's leaders and the event's creator may change an event and its reminders: "Luma has multiple hosts on events and let's anyone who is a host change an event. so thinking we should do that . Anyone who is an event organizer of that specific event, plus the community leader can change the event .  Event organizers of the same community who do not work on that event can NOT change the event." Where the code stood that day: the code is wrong on both counts. A host cannot change the event they host, and an event organizer of the community who does not work on an event can still change its reminders and send its text messages. (Claude's reading, not her words: "event organizer of that specific event" means its creator and its hosts; "change the event" includes its reminders, because the question she answered named them.)

Gina, 2026-12-23, asked "Can an event's assistants change the event too, or only its hosts?": "Event assistants can NOT change the event. only the hosts/event organizers". And, told that an event organizer of the same community who does not work on an event would no longer be able to change that event's reminders or send its texts: "yes.. if i create an event called LA and someone else creates an event called DA.. DA can't edit my event. that would make no sense." Do not ask her either point again.

Gina, 2026-12-23, told that a plan left two things as they were (whether an event organizer may refund tickets for another organizer's event; and that a person with only the "event admin" staff setting can change an event but not its reminders): "an event organizer can NOT refund tickets for another organizer's event. A person who is an event admin can cahgne anythning in an event." Do not ask her either point again. (Claude's reading, not her words: "event admin" is the Kinlia staff setting `is_event_admin`; "anything in an event" includes its reminders.)

Gina, 2026-12-23, later the same day, asked "should an event organizer be stopped from refunding, resending or checking in a ticket for an event that isn't theirs?": "yes . they should be stopped". Do not ask her this again. Where the code stood that day (kindra `develop` at `2906b4e7`): the code is wrong; any event organizer of the community passes `Events.Policy` `:admin_tickets_info`. The fix is planned in kindra `docs/plans/2026-12-23-organizer-app-orders-own-events-only.md`. Asked the same day "Should an event organizer also be stopped from marking add-ons, such as a T-shirt bought with a ticket, as shipped or picked up for someone else's event?": "yes should be stopped". Same plan; do not ask her this again.

Gina, 2026-12-23, asked who can remove a host and who can remove an assistant: "an assitant can't remove another assistant". Do not ask her this again. (Not decided by owner: who may remove a host. Until she says, removing a host follows adding one: the event's creator, the community's leaders and Kinlia staff; and the people who may change the event keep removing assistants as the code does today.)

Gina, 2026-12-23, correcting a chart of who can do what on one event: "Event organizers and hosts are the same thing". "note that the leader could be the creator of the event." "Didn't i say that within the community, organizers and assistants should be able to see each other email and phone so they can collaborate if they want. so you need to fix that. Otehr organizer in same community CAN See See email and phone of this event's organizersand assistants. An assistant can add another assistant to an event. Assistans can see teh event's ticket orders with buyer's email and phone and payment for each ticket. Asisstants can not see overall total money collected and earned from an event." "Refund tickets to this event.. assistnats can NOT." This replaces "at the same event" in her 2026-12-22 sentence above for who sees an event team's contact details: organizers and assistants within the same community see each other's. It also answers who "anyone" is in "anyone can add an event assistant" as far as assistants go. Do not ask her these again. (Not confirmed in the code on 2026-12-23: that an assistant is already kept from the event's money totals and from refunds; she believes the totals part is already built.)

Gina, 2026-12-23, on an event organizer adding an assistant to an event they are not on: "organizers can add assitants to their own events. they can not add assistants to events that they are not the organizers or hosts of". Do not ask her this again.

Gina, 2026-12-23, on who may change an event's team: "I think only the creator of the event and the community lead should be able to add another host. But anyone can add an event assistant." And, the same day, on Kinlia staff saving a change to any event's team: "kinlia staff shouldn't be rejected".

Gina, 2026-12-23, later the same day, asked who "anyone" covers and whether an added host can add another host: "assistants can add another assistant. Assistants can NOT change the event or refudn or do antying like they. They are just there to check people in. They can add another assitant to help with the check ins. Only the host/organizer who created the event and the community leaders can add new hosts to an event." Do not ask her either point again. (Claude's reading, not her words: everyone working on an event, its assistants included, can add an assistant; a host who was added to an event can change the rest of the event, per her "anyone who is a host change an event" above, but cannot add a host. Not decided by owner: who may remove a host or an assistant.)

Where the code stood on 2026-12-23 (kindra `develop`, `Kindra.Dating.Events.Policy` `authorize(:update_event, ...)`, read that day): the code is wrong. One check covers both the host and the assistants. It lets in Kinlia staff, the event's creator, and anyone who created or leads ANY community, so a leader of one community can change the host of another community's event (seen on staging: a leader of other communities was not refused on someone else's event). It refuses a named host who is not the creator and leads no community, so that person cannot add an assistant to their own event. Plan the fix (Work Board card `kindra:note:event-team-who-may-change`).

Gina, 2026-12-23, told that a plan would keep giving access to a person who created an event but is no longer on the community's list of event organizers: "No, if for some reason they were taken off the community's list of event organizers, they can't have access anymore." Do not ask her this again. (Claude's reading, not her words: "access" is everything the chart gives an event's creator for that event: changing it, its reminders, its ticket orders, refunds, resending, check-in. A creator who is a leader of the community or Kinlia staff keeps access for that reason.)

Gina, 2026-12-23, asked whether a person a leader names as a host of one event, who was never on the community's list of event organizers, gets access to that event: "If the leader names some a host/event organizer.. then they are now a host/event organizer". Do not ask her this again. Then, correcting Claude's reading of that sentence: "when a leader invitesa person to be an event organizer for the whole community, that means they can create events for the community. They still only see the work and manage the work of the events that they create or the events that they are added to. When you add a host/event organizer for a specifci event, they can manage that event and do all the things for that event, but don't have the permission to create a new event because they aren't an event organizer for the entire community." So there are two things, on purpose: an event organizer for the whole community (on the community's list, `communities_event_organizers`; may create events) and a host of one event (named in that event's `manager_emails`; manages that event only; may NOT create events). Never put a named host on the community's list, and never treat the two records being separate as a bug. Where the code stood that day (read, not run): a person who is only a named host of one event has no way into the organizer portal, so they cannot reach the event they manage; that part is not built (Work Board card `kindra:note:named-host-not-made-event-organizer`).

Gina, 2026-12-23, on Ben, whom Ana (the event's creator) names as a host of her event LA by typing his email: "First, Ben needs to be able to login in. So if Ana adds him he should get an email that says he is added and need to create an account to login with his phone number." "Ben gets teh host access to LA. for this event only he can do all the things. If he is removed  by Ana, then he can't have access anymore. To confirm also, since Ana created the event, Ben can not add or remove event organizers /hosts , only Ana can and community leaders." This settles who may REMOVE a host: the event's creator and the community's leaders (and Kinlia staff, per "kinlia staff shouldn't be rejected"); an added host cannot. Do not ask her these again. Where the code stood that day (read, not run): the code is wrong on the email. Saving the "Event host" box (`update_manager/4`, `Events.update_manager_emails/2`) only stores the typed addresses; nobody is emailed, and a host is recognised only if their account's email equals the typed address, so a person who signs up with only a phone number is never recognised as that host (Work Board card `kindra:note:named-host-not-made-event-organizer`).

Gina, 2026-12-23, on what the organizer portal shows a person who is a host of one event: "ben gets a hosts access to taht event. NOTE: when the event organizer /host is adde dfor one event when they go to the portal, they only have access to edit content in the event section about their event and the ticket /order section about their event, and the product/service section if any of the tickets also sold products /services that might be disctributed at the event. they don't have access to the other sections. it is grayed out." "the organizer portal needs to open to event organizeers but also show them some sections. that is how the current old legacy admin panel works. app.kinlia.life. please look at athat. we need to fix how ben gets access.. if he is added by email or phone." Not built on 2026-12-23 (Work Board card `kindra:note:named-host-not-made-event-organizer`).

Gina, 2026-12-23, on event assistants and add-ons bought with a ticket: "let say an event assistant is checking peopel in and giving out tshirts taht people purchsed. they shoudl be able to mark that they have been given.. but that might be another plan. in terms of what event assistans can do." Where the code stood that day: an assistant cannot mark an add-on as picked up (`OrganizerAuth.authorize_handover/3`). Not built; never write a test or a sentence that treats the assistant's refusal there as the intended rule (Work Board card `kindra:note:assistant-marks-addons-handed-out`).

Gina, 2026-12-24, asked whether Ben, a host of the event LA who is also an assistant at the event DA in the same community, should see DA and its ticket orders in the organizer portal too: "so undreastng that asitantts have to check people in which means they ahve to be able to see tickets and ticket order. Undrestand?" Do not ask her this again, and never drop it as a "rare case". (Claude's reading, not her words: every assistant sees the tickets and ticket orders of the events they assist, whatever else they are in the community; her 2026-12-23 limits stand, so no overall money totals, no refunds and no changing the event.) Where the code stood that day (kindra `develop` at `bc12a0d3`, read not run): the code is wrong. The portal's ticket list refuses a person who is only an assistant, and a host or organizer who assists another event does not get that event's rows (`FilterByUserRole.filter_query/3`). The portal and the app also have no screen for an assistant (Work Board card `kindra:note:assistant-has-no-screen`). Not decided by owner: whether an assistant may download the ticket spreadsheet.

Gina, 2026-12-23, on whether an event organizer may edit the community's products: "event organizer who is not a community leader should NOT be able to edit the community's products."

Where the code stood on 2026-12-22 (staging, community 2765, seen in the portal): the code is wrong. Signed in as an event organizer of TEST Claude who is not a leader, the portal's products page opened TEST Mug, saved a change, and the change showed on the public community page. Do not ask her this again; plan the fix (Work Board card `kindra:note:organizer-can-edit-products`).

Gina, 2026-12-23, asked "Ben is the host of an event that Ana created. Does Ben get the email and phone of the people who bought tickets to it?" (Ben is an event organizer who is not a leader; Ana is a leader): "yes". Where the code stood that day (kindra `develop`): the code is wrong. An event counts as an organizer's own only if they created it, so a host of someone else's event sees neither its ticket orders nor its buyers' contact details. Do not ask her this again; plan the fix.

Gina, 2026-12-23, on what an event organizer who is not a leader sees of the community's members: "like any member , ben can see on the mobile app all teh community members, and he could see them int ehw ebsite but he can't see their emails and phone numbers. only the email and phone numbers of the people who went to his events." (Her 2026-12-22 sentences above still give him the contact details of the community's leaders and of the others working on the same event.)

Gina, 2026-12-24, asked "On the Members page, should Ben see the email and phone of his own ticket buyers, as built, or should that page show him no contact details at all? He would still see his buyers' details on the Orders page." (Ben is an event organizer who is not a leader): "ben shouldn't see details of people on members page.. he can access what he needs from the order page." This replaces, for the Members page only, "only the email and phone numbers of the people who went to his events." above. Do not ask her this again. (Claude's reading, not her words: no email or phone on Members for anyone, the leaders and the event team included; their contact details stay on the event's Team screen and Community Basics.)

Gina, 2026-12-24, on the list of invited people: "so Ana invites 50 friends to the community or to an event? If it is an event then ben would see it. if it is the communnity , no." So an event organizer who is not a leader is not sent the email or phone of people invited to the community. Do not ask her this again.

Gina, 2026-12-24, on people who bought a product or donated with no ticket to his events: "so Ben doesn't get that list.. but he should be able to invite the entrie community.. but he can do that via email or text without him actually ahving access to teh actual emails and phon enumber." And, asked "Should Ben be stopped from getting Cara's and Dan's contact details?": "ben shoudl be able to invite them but not have access to their contact details.. what do i mean? Sending an email or text about an event. how is that done? Throught announcements.. but right now only community leaders have access to announcements. I thin that is fine. the community elader can send the invitation or can maek ben a community leader." Do not ask her this again. (Claude's reading, not her words: messaging the whole community stays with leaders; an organizer's messages to the ticket holders of their own events are not changed by this.)

Where the code stood on 2026-12-24 (kindra `develop` at `bc12a0d3`, read not run): the code is wrong on all three. Members and join requests still fill in email and phone for the organizer's ticket buyers, event team and leaders (`kept_contact_emails/2`); the invitations list sends every invited person's email and phone; product lines and donations, and their downloads, send every buyer's and donor's. Plan the fix (Work Board cards `kindra:note:organizer-members-page-no-contacts`, `kindra:note:organizer-sees-invited-peoples-contacts`, `kindra:note:organizer-sees-product-buyers-and-donors-contacts`).

Gina, 2026-12-23: "if an organizer has no email, if they try to do things that require an email, they should get a pop-up that tells them they need to update their email." (Some accounts were made with only a phone number.)

Gina, 2026-12-23, later the same day: "If the event organizer only has an phone number, any time they do something that requires an email, they should get a pop-up that says, an email is required, and that email should be saved and added to the database for them. This needs a kinlia-web side. And a message that says , we are saving this email ." Where the code stood that day (kindra `develop`): the code is wrong. There is no pop-up, and the portal's community event list crashes for an event organizer whose account has no email (Work Board card `kindra:note:phone-only-organizer-event-list-crashes`). Do not ask her this again; plan the fix, server and website together.

Gina, 2026-12-23, on adding someone to an event's team: "yes let the organizer add a team member by email or phone number, and ignore capital letters in the email". And: "i thought we already have the bility to add by phone or email."

Where the code stood that day (kindra `develop` at `2906b4e7`, read not run): the code is wrong. Adding a community leader or event host (`LeaderInviteController`) already takes an email or a phone number and ignores capitals. Adding a person to ONE EVENT's team (`new_assistants_have_accounts/1` and `nested_params_ids/1` in the admin `event_controller.ex`) looks them up by exact email only, so someone who signed up with only a phone number can never be added and the organizer is told "No Kinlia account uses X". Do not ask her this again; plan the fix (backend, website and app Team screens together).

Gina, 2026-12-23: "people only sell tickets and products on a community have have claimed." Do not raise unclaimed communities (where buyer replies go to support@, or any other difference) as a gap or a wording problem in anything about selling; TEST Claude being unclaimed is a staging quirk, not a real case.

---

## Kinlia community claim rules (owner's words, 2026-12-22 and 2026-12-23) — read before any claim or "who leads this community" work, in any repo

Gina, 2026-12-22: "Tehre is a difference between someone claiming a community that we set up... so has as a placeholder ginarlevy@gmail.com or bravokim888@gmail.com as the leader.. those are placeholders.. and this is correct. Is someone other than me or her is listed, then that means there already is a leader adn so the response should be different. We can still ask, is this your community? If yes, then say, “This community already has a leader. Are you also part of the leadership team? The leader is _____ . Please ask them to invite you as another leader.”"

Gina, 2026-12-23, asked "Is gina@kindra.life also a placeholder, the same as ginarlevy@gmail.com?": "yes gina@kindra.life is also a placeholder."

Gina, 2026-12-23: "all leaders have names". And: "a community must have a leader". Do not build or ask about a leader with no name or a community with no leader.

Gina, 2026-12-23: "treat jon@kinlia.com and gina@kinlia.com and gina@kindra.life as not real hosts". The same day she named twelve outside accounts as "stand in people (not real leaders/hosts)" and "yes all these people are not real hosts." (their emails are only in the kindra list named below). And: "yes. jon@kinlia.com is NOT a real host."

Gina, 2026-12-24, on what happens when a claim is approved: "for every placeholder/stand-in, when a new person claims it , they should repalce the stand-in and the stand-in should be removed." Do not ask her this again. (Built in kindra pull request 2184, not merged on 2026-12-24.)

What this means (Claude's reading, not her words): a community led only by placeholder (stand-in) accounts can be claimed. One a real person leads cannot; the host is told who leads it and to ask for an invite. The list lives in kindra `CommunityClaim` (`@placeholder_leader_emails`); never write a second list. gina@kindra.life is also the account that stands in as creator while a real leader's Stripe is broken (the real leader is then in `original_creator_id`); that community has a real leader.

---

## Kinlia "host has no Stripe" rules (owner's words, 2026-12-14 to 2026-12-23) — read before any Stripe-account or "switch to Kinlia" work, in any repo

Gina, 2026-12-14: "If the host has no stripe, it defaults to kinlia, liek with tickets". 2026-12-17, asked whether products, services and community-page memberships should also move to Kinlia's Stripe account when a host's account is broken: "yes agree with this" (not built yet; Work Board card `kindra:note:products-switch-to-kinlia-stripe`).

Gina, 2026-12-23, on when that fallback applies: "fall back to kinlia stripe is when they ahve already set up stripe and there is problem. It is not at teh begining.. jsut a fall back later." This is the newer, more exact rule: read the 2026-12-14 sentence through it. (Claude's reading, not her words: a host who has never set up Stripe is rightly told "Connect to Stripe before activating offerings." when switching on a PAID offering, so never report that sentence as a bug, as "not built yet" or as a limit she did not ask for. A FREE offering needs no Stripe; that is separate.) Do not ask her this again.

Gina, 2026-12-23, asked "should the switch to Kinlia's Stripe account for hosts without Stripe also happen for events where every ticket is free?": "no to this". Do not ask her this again.

Where the code stood that day (kindra, `WebsiteTicketing.ensure_stripe_connected/1`, read that day): the code is wrong. Opening the ticket page of any event in a community with no working Stripe, a free one included, emails the leaders and makes gina@kindra.life the community's creator; nothing checks whether the event has anything to pay for. Plan the fix (Work Board card `kindra:note:free-event-no-stripe-switch`). Not decided by owner: a free event that also offers a paid add-on (a paid membership, for example), where money does move.

---

## Kindra Production DB — current posture (as of 2026-05-24)

Updated after the prod PG13 → PG16 upgrade ran cleanly on 2026-05-24; snapshot + nightly-dump lines corrected 2026-09-28. Keep this current — if any field changes, update here AND in the relevant memory file.

- **Engine:** PostgreSQL 16.13 (was 13.20 prior to 2026-05-24 upgrade)
- **Instance identifier:** `kindra-dating-db-prod-02`
- **Endpoint:** `kindra-dating-db-prod-02.cunx1gykbiqd.us-west-1.rds.amazonaws.com:5432`
- **Master user (RDS-level):** `kindraadmin01` on PROD. Note: staging RDS uses a DIFFERENT master (`postgres`) — see staging mirror line below. App-side, both envs connect AS `kindraadmin01` via `DATA_DB_USER` in the EC2 `.env` (verified live 2026-05-24).
- **DB name:** `kindra_prod`
- **Parameter group:** `kindra-prod-pg16-no-force-ssl` (custom — `rds.force_ssl=0`). Known temporary divergence from AWS default `default.postgres16` (which has `rds.force_ssl=1`). The eventual TLS fix flips both staging and prod back to default param groups; until then, `force_ssl=0` is required for the app to connect.
- **Deletion protection:** ON (enabled 2026-05-24)
- **CA cert:** `rds-ca-rsa2048-g1` (valid until 2027-05-11)
- **Manual snapshots:** NONE exist as of 2026-09-27 (`aws rds describe-db-snapshots --snapshot-type manual` returns empty; the pre-upgrade `kindra-prod-pre-pg16-20260523` is gone). Only the 7-day automated window covers prod. The last pre-PG16 copy anywhere is a PG13-era `pg_dump` archived on the prod box at `/home/ubuntu/backups-archive/20260524_020001/` — getting it off the box is an open owner decision.
- **Server-side nightly dump:** `/home/ubuntu/kindra_backup.sh` (cron `0 2 * * *` UTC) silently produced 0-byte dumps from 2026-05-25 to 2026-09-27 because its v14 `pg_dump` refused PG16; repaired 2026-09-28 (PG16 client, cleanup-first, dump validation). Runbook: kindra `docs/plans/2026-09-27-prod-disk-and-nightly-backup-repair-runbook.md`. Lesson: after a DB major-version upgrade, check every client tool on every box, not just the app.
- **Staging mirror:** RDS instance `kindra-dating-staging-2`, custom param group `kindra-staging-pg16-no-force-ssl` (same `force_ssl=0` divergence). **RDS master is `postgres`** (not `kindraadmin01` — staging was created with a different master at instance birth; doesn't affect the app, which uses `DATA_DB_USER=kindraadmin01` in `.env`).

**Open follow-up:** TLS in Phoenix + flip both envs back to default param groups. Tracked at `docs/plans/2026-05-11-postgres-ssl-fix.md` on the `chore/postgres-ssl` worktree. Nothing is "done" until that ships.

---

## Table of Contents
- [Collaboration](#collaboration)
  - [Instructions](#instructions)
  - [Bug Investigation Checklist](#bug-investigation-checklist)
  - [Working Style](#working-style)
- [Code Quality](#code-quality)
  - [Code Changes](#code-changes)
  - [Understanding Original Intent](#understanding-original-intent)
  - [Commenting Guidelines](#commenting-guidelines)
  - [Testing](#testing)
- [Planning & Files](#planning--files)
  - [Plans](#plans)
  - [Plan Verification — Hard Rules](#plan-verification--hard-rules)
  - [File Safety](#file-safety)
  - [File Editing Rules](#file-editing-rules)

---

# Collaboration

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
  - **"Does it exist?" is a fact to check, not a judgment.** Before building a cutoff, compatibility branch, backfill or refusal only for records already stored (old orders, legacy rows), ask "production, correct?" and paste one read-only count; zero means no guard, plus a release-day recount if the old code can still create them. Equally, "it can't happen" / "we don't build that" is never a reason to defer a test or fix without the pasted code or count that proves it. The same holds for a kind of outside input (a web page format, a partner payload, a webhook shape): before building, testing or warning about it, name one real source that sends it today; code in the repo that parses it is not that proof. Code on the other side that produces it is proof only when this client's real request reaches that code: paste the condition in front of it (a request flag, parameter, env check or feature switch) and the client line that satisfies it, or say no client sends it. (2026-11-19, kindra partial refunds: two refund cutoffs took about seven review rounds; one count showed zero such payments ever, and a "not built today" deferral was false.) (2026-11-28, kindra event time zones: a reviewer took the scraper's UTC-time reader as proof that UTC pages exist; the guard built for them mislabelled real Denver, Arizona and Hawaii imports, the owner knew of no such page, and removing it cost a full review cycle.) (2026-12-10, kinlia-web ticket checkout errors: a plan said kindra sends three membership refusals to the ticket page; the code existed, but only behind a `subscribe_memberships: true` request flag no website or app request sends. Seven finalize rounds and an owner decision rested on it before plan review checked the flag.)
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
   - If it never worked, say "never worked" and name the commit that added the feature. Code that never ran has never been checked either: if the fix makes it run, paste what it actually produces (payload, return value, link target) and how each consumer uses that, before choosing it as the fix. The same holds when a fix makes a stored field carry a kind of value it never carried on that path: grep every reader of the field (templates, emails, views, logs) and paste what each one now shows, not just the reader the fix was for (2026-11-23, kindra refund emails: passing the updated order put a bcrypt hash into the field two emails print as "Payment ID", for buyers and for leaders; it took two plan-review rounds to find both). (2026-11-16, kindra manual-event Branch link: the plan revived a never-run `generate_from_url/1` call that mints a link the app cannot route and the website cannot open; three finalize rounds passed it, plan review caught it.)
   - A library's behavior is everything it does, not just what it does with the props you pass in — origin tracing is how a dropped default gets found (see Dependency Health → Rule 2 addendum).
   **Why (2026-10-01, KindraApp PR #435, "Forgot Password?" off-center):** the label had been centered until the 2026-07-13 library swap (`8931025c`) replaced `react-native-button` with a hand-written component that dropped the library's default `textAlign: 'center'`, `fontSize: 17`, `fontWeight: '500'`. One `git log` on the file would have found that in a minute. The plan instead reasoned from the current code alone, invented a prop-contract story that fit the symptom, and shipped a wrapper that moved zero pixels — and never asked the real question, which was that fourteen other screens had changed the same day. Tracing the origin is what turns one symptom into the actual defect.

8. **State the cause only with evidence; otherwise say "I don't know yet."** A cause must point at code read this session, a log, a live request, or the user's own words — "it works on my fresh load" is one data point, not a diagnosis. Follow `~/.claude/skills/evidence/SKILL.md` before explaining, and write no fix (and hand none to an agent) until the user approves the approach. Nothing checks this for you: you decide from what the human wrote whether they are describing a problem, and you never ask them "Are you reporting a bug?" or pause work to find out.
   **Why (2026-10-07, kinlia-web Leaders & hosts card):** the session told the owner "your screenshot caught the page before the data loaded" with no evidence, AND had already coded, committed, pushed and opened PR #214 on that guess before she pushed back. The real cause (leaders load only on page mount) took three minutes once she did. Full procedure: `~/.claude/skills/evidence/SKILL.md`.
   **Why this is a written rule and not an automatic check (2026-12-24):** a script used to scan every message for wording such as "why is" or "missing" and hold code edits until the owner answered. It stalled three builds and questioned her about pasted reports and ordinary questions. Gina, 2026-12-24: "Please remove this bug checker. it is just wasting time and causing false alarms." Do not rebuild it.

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
  Why (2026-10-10, kindra prospect-show-drop-app-accesses run): two auditors mounted a deliberately broken file with `$T:ro`, Docker mounted it at the wrong path, and both "broken" runs silently tested the unbroken file; the same trap mangled branch names in a plain `git` command.
- **Every full test run has a time limit, and a run you would wait on gets checked first.** Applies to the main session and every agent.
  - **Time limit:** wrap every full-suite command in `timeout -k 30s 45m` (inside a kindra Docker run: `bash -lc "timeout -k 30s 45m mix test ..."`; on the Mac, `timeout` is installed). `-k 30s` sends a hard kill 30 seconds after the limit, because a frozen test run can ignore the first stop signal (2026-12-07, kindra come-back emails: `timeout 45m` fired, the test program kept running, and the reviewer had to stop its container by hand and re-run the suite). If it hits the limit, report "the full suite froze after 45 minutes" with the saved log. Do not quietly retry or wait longer. Stay with the run until it ends: a suite that may pass the Bash tool's 10-minute limit can be started in the background, but keep checking its log in the same turn until it prints its summary or the 45-minute limit stops it, and never end your turn while it is still running — an agent that does has returned without its review (2026-11-28, kindra reminders 2 of 3: a test reviewer ended its turn "waiting on background", the run sat about 3 hours at 0.5% CPU, and the review was written only after the orchestrator stopped the containers and redirected it). A single-file run on code broken on purpose needs a limit too, because the break itself can hang the runner: use the same `timeout -k` form with about three times that file's normal run time, and send the output to a log; exit 124 or 137 counts as "the test caught it" only if the log names the failed test, otherwise it is no result, so break the behavior another way (2026-12-24, kinlia-web PR #342: one broken Vitest run hung with no limit, then hung again under a 40-second limit after its test had failed; cause not known).
  - **Before skipping or waiting because another run is going:** check that the other run is actually working. (1) `docker stats --no-stream <name>`: a working run shows high CPU, a frozen one sits near zero. (2) `docker exec kindra-db-1 psql -U postgres -Atc "select client_addr, max(query_start) from pg_stat_activity where datname='kindra_test' and client_addr is not null group by 1"`: a working run's connections ran a query in the last minute. If the other run has been idle for 10+ minutes, it is frozen. Say so plainly in your report, naming the container and the folder it runs from (`docker inspect -f '{{range .Mounts}}{{.Source}} {{end}}' <name>`), and give the owner the exact `docker stop <name>` command. Never treat a frozen run as a reason to skip your own suite silently. Stop only containers you started yourself: give them a run-specific `--name` and `docker stop` only those names; never stop every container of a shared image such as `kindra-app`, because other sessions on this Mac run their own (2026-12-07, kindra come-back emails: the plan-coder, clearing its own stuck run, stopped every running `kindra-app` container without checking whose they were).
  Why (2026-11-28): a full `mix test` from the event-reminders worktree froze about 3 minutes in and sat for 9 hours (9 minutes of CPU time, no database query since it started). Every other cascade saw "a full run is in progress" and skipped its own full suite, so the clear-purchase-errors work finished a whole day without one.
- **Keep shell commands simple enough for Claude Code to check, or it stops the run to ask Gina, even in bypass mode.** This applies to the main session and every agent:
  - A script that deletes anything (`rm`), defines a shell function, loops, or runs more than a few steps: write it to a `.sh` file in the scratchpad with the Write tool, then run `bash <that file>`. Don't pack it into one long line.
  - To write or append to a plan, audit or any other file, use the Write or Edit tool, not a heredoc or Python fed through the shell.
  Why (2026-11-28, kindra event-reminders and clear-purchase-errors cascades): a verification auditor's one-line mutant runner (a shell function with `rm -rf` of scratch copies) and an implementer's Python-heredoc append to a plan both stopped the cascade with "could not be checked" / "can't rule out a dangerous removal." Both were harmless, and each cost Gina a manual approval mid-run.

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

## Mobile App — Not a Server

**This is a mobile app, not a web server.** Do not apply server-side best practices that don't apply to mobile:

- **Never gitignore `.env` or environment config files.** On a server, `.env` has database passwords and API secrets. On a mobile app, `EXPO_PUBLIC_` variables are baked into the client bundle and downloaded by every user — they are public by definition. Gitignoring `.env` breaks EAS builds for zero security benefit.
- **Never change `.env`, `.gitignore`, build config, or environment setup without asking first.** These are infrastructure decisions, not code fixes. Changing them unilaterally can break builds and deployments in ways that are hard to diagnose.
- **EAS builds run on remote servers.** They do NOT read `.env` files. All production environment variables must be in the `eas.json` build profile `env` block. If you add a new `EXPO_PUBLIC_` variable to `.env`, you must also add it to `eas.json`.

### What happened (.env incident, April 2026):
`.env` was added to `.gitignore` based on server-side convention. EAS production builds lost all `EXPO_PUBLIC_` config values (Cloudinary, Stripe, Zendesk, etc.). After login, the app crashed trying to render a profile image with `cloud_name = undefined`. This caused every App Store submission from April 10 onward to be rejected.

## Package Management — Expo Version Compatibility

### ALWAYS use `npx expo install` for Expo packages
- **NEVER** use `yarn add`, `npm install`, or `npx expo install --fix` for any Expo-related package.
- **ALWAYS** use `npx expo install <package>` — this installs the version compatible with the current Expo SDK.
- **Why this matters:** `yarn add` installs the latest version, which may be built for a newer SDK. The package will install without errors but can cause fatal runtime crashes because it expects different React Native internals than what the current SDK provides.

### What happened (expo-image incident, April 2026):
`yarn add expo-image` installed v3.0.11 (built for a newer SDK). At the time the app used SDK 53, which required ~2.4.1. (Corrected 2026-10-05: KindraApp has been on SDK 54 with `expo-image ~3.0.11` since `7476b455`, 2026-07-28 — these numbers are the incident's history, not today's target; `package.json` is the source of truth.) The version mismatch caused a FATAL `IncompatibleClassChangeError` crash on Android — the app died the moment it tried to display any image, affecting every Android user.

### Before every build, run compatibility check:
```bash
npx expo install --check
```
This shows any packages that are incompatible with the current SDK. Fix ALL incompatibilities before building.

## Dependency Health — Check the Foundation Before Building On It

### Rule 1 — Never add a new dependency without a health check
Before adding ANY new package (via `npx expo install` or otherwise), check and report in chat/plan:
- **Last release date** — if no release in ~18 months, it is presumed abandoned. Pick something else or escalate.
- **Maintenance signals** — recent commits, responsive maintainer, open-issue pileup.
- **React Native New Architecture support** — required for anything we add from now on.
- **Prefer, in order:** React Native built-ins → Expo-maintained modules (`expo-*`) → actively maintained community packages. A dead library is never acceptable just because a tutorial or old code uses it.

State the check results explicitly ("last release 3 months ago, New Arch supported") before installing. If the check was not done, the install does not happen.

### Rule 2 — Touching a feature means checking what it stands on
When fixing, rebuilding, or extending ANY feature, identify the third-party libraries its screens/components import and check them against the Legacy Library Refactor list in `docs/TODO.md` and against Rule 1's health criteria. If the feature sits on an unmaintained library:
- **Say so immediately and out loud** — first response, not buried mid-plan: "Heads up: this feature is built on react-native-X, which is unmaintained."
- **Default:** include the library swap in the work, since the feature is being rebuilt anyway.
- **If the swap would blow up scope:** deferring is allowed, but ONLY as an explicit user decision — present it, get a yes/no, and record the deferral in `docs/TODO.md`.
- Silently rebuilding a feature on top of a known-dead library is the same class of failure as shipping untested code.

**Rule 2 addendum — a replaced library takes its DEFAULT behavior with it, at every call site.** A library's behavior is what it does with the props you pass AND what it does on its own: default styles, default props, platform tweaks. A home-grown replacement that forwards the same props faithfully still deletes the second half, and nothing at the call sites will say so because they never asked for it. Before writing any replacement: read the old library's source top to bottom including its stylesheet and `defaultProps`, list every value it applied unasked as a "behavior to preserve" with an explicit keep/change decision for the owner, and compare the affected screens on a device before and after — Jest cannot see a label that moved. The reverse also bites: grep every prop and style key callers still pass and confirm the replacement reads each one — an ignored key fails silently, and a test that inspects the style object instead of the render keeps "passing" over it (KindraApp PR #472, 2026-11-23: Theme Inspiration's bullet styles). **Incident (KindraApp, July–Oct 2026, commit `8931025c` / PR #435):** `react-native-button` was swapped for `src/Components/Button/Button.tsx` with the prop contract matched exactly, but the library's built-in `fontSize: 17`, `fontWeight: '500'`, `textAlign: 'center'` had no counterpart in the replacement. Every text-only button in the app quietly changed; three months later "Forgot Password?" was mis-diagnosed as a prop bug and the fix PR moved zero pixels. The July plan had traced the defaults for a sibling library in the same batch and skipped them for this one.

### Rule 3 — No suppressions. The exclude list stays empty.
The `expo.doctor.reactNativeDirectoryCheck.exclude` list in `package.json` stays EMPTY (owner decision 2026-07-14, PR #342 — "stop all suppression"), and the same applies to lint ignores or any other warning-suppression mechanism for dependency-health signals. Any exception requires (a) the user's explicit approval of that specific single-package suppression, given in response to a plainly-worded ask — "this hides the Unmaintained warning for X permanently; approve?" — never bundled with other changes, and (b) a corresponding entry in `docs/TODO.md` naming why the flag is wrong or accepted and what the plan is. A suppression without a tracked plan is deleting the smoke alarm instead of putting out the fire. Additionally: any suppression ask justified by "it's an upstream/third-party bug" MUST arrive with proof the bug reproduces in a guaranteed-clean environment (fresh worktree, dependencies installed from scratch — pasted output, not a summary). Reproductions that all ran inside one installed environment are one piece of evidence, not several. (Sept 2026 ESLint incident: four "independent confirmations" of an unfixable upstream crash all shared the same corrupted `node_modules`; a clean reinstall fixed it, and three of the four workarounds offered would have permanently hidden code from linting.)

### Why this exists (April 2026, snap-carousel incident):
During the April 2026 Expo upgrade, roughly a week was spent rebuilding the swiping between theme responses in the profile pop-up (`ProfileCollagePopUp.js`) — on top of `react-native-snap-carousel`, a dependency dating to 2017 whose import there dates to 2022, and which was already abandoned. Across that entire week, no session ever mentioned the library was dead. Meanwhile, commit `831a7bfc` ("suppress doctor noise for legacy libs") had silenced the expo-doctor warnings for 15 legacy packages during a build-pipeline firefight. That commit did document the debt (it created docs/TODO.md's "Legacy Library Refactor" section in the same change), but the decision to keep carrying 15 abandoned libraries was never surfaced for explicit user approval — and once suppressed, no tool ever mentioned them again. The rebuild work now has to be partially redone when the library is replaced. The moment the feature was being rebuilt was the cheapest possible moment to swap the library — and it was missed because nothing required anyone to look down.

### Why this exists, part 2 (March–April 2026, video-player incident):
Worse than the carousel: ~3 weeks (builds 80–123, per `docs/plans/2026-04-03-build-chart.md`) were spent debugging black-screen video playback caused by `react-native-video-player` (a dependency since 2017) silently ignoring its own renamed `video={{` → `source={{` prop in v0.16 — the signature failure mode of an unmaintained wrapper. The plan doc wrote "deprecated prop" at least five times across those weeks, but every session treated it as "fix the prop at 11 call sites" and no one ever escalated to "the library itself is dead — should we still be on it?" A 13-file workaround (`disableAudioSessionManagement`) was then bolted onto the dying wrapper; all of it was redone three months later when the library was finally replaced (PR #340). Lesson: when a bug's ROOT CAUSE is a library behaving like abandonware (silent API changes, no errors, no docs), that is Rule 2's trigger — question the dependency, not just the symptom.

### Inheritance:
Applies to the main session, all subagents, pipeline agents (plan-creator must include the dependency check in plans; plan reviewers must reject plans that build on TODO-listed libraries without an explicit deferral decision), and Ralph stories.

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

### NEVER DEPLOY FROM AN UN-MERGED FEATURE BRANCH

**Non-negotiable.** Before invoking ANY deploy command (`yarn build:*`, `eas-cli build`, GHA trigger), the feature branch MUST be merged into the deploy branch (`testflight` for staging, `master` for production). Then `git checkout <deploy-branch>`, `git pull`, and deploy from there.

Why this rule exists (May 16, 2026): EAS build `33966b53` was shipped to TestFlight directly from a feature branch without merging back to `testflight`. The build worked (EAS builds from working tree), but `testflight` was left out of sync — the next person to deploy from it would have shipped a regressed build. **The PR+merge is not "one more step" — it is the deploy.**

Branch-deploy divergence IS broken state, even if the binary works — the next person to deploy will ship the wrong thing. Re-read "THERE IS NEVER ANY PRESSURE" before any deploy.

The correct sequence, every time, with no exceptions:
1. Commit all changes on the feature branch.
2. Push the feature branch to origin.
3. Run the Pre-Flight Merge Check (below) against the deploy target.
4. Open a PR from feature → deploy branch.
5. Merge the PR.
6. `git checkout <deploy-branch>`, `git pull`.
7. THEN run `yarn build:testflight` or `yarn build:production`.

If the merge has conflicts or the PR is blocked, the deploy is also blocked. Do not invent a workaround by building from the feature branch directly.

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

### EAS Build & Deploy — HOW IT WORKS

#### TL;DR — use the yarn scripts

Two one-line commands, defined in `package.json` since 2026-05-16. **These are the canonical way to build. Do not paste the raw EAS commands into a terminal — zsh line-wrap can drop flags (e.g. `--auto-submit`).**

```bash
yarn build:testflight    # dev bundle → TestFlight (life.kinlia.dev → ASC 6748651413)
yarn build:production    # prod bundle → App Store (life.kindra.Kindra → ASC 1292021975)
```

Each script wraps three steps that MUST happen together:
1. `EAS_BUILD_PROFILE=<profile> npx expo prebuild --clean` — regenerates `ios/` so the native dir's bundle ID matches `app.config.ts` (otherwise EAS uses the stale value from the last build's profile, since EAS reads bundle ID from `ios/<App>/Info.plist` when the dir exists).
2. `EAS_BUILD_PROFILE=<profile> npx eas-cli build --platform ios --profile <profile> --non-interactive --no-wait --auto-submit` — uploads, builds in EAS cloud (~10–20 min), auto-submits to the correct ASC app on completion.
3. The env var must be set for BOTH commands so `devMode` resolves correctly in `app.config.ts`. The yarn scripts handle this.

#### TestFlight build (staging — dev bundle)

`yarn build:testflight`

- **Profile semantics (since 2026-05-16):** TestFlight is the staging channel for the dev app, **not** a pre-release of production. Different bundle, different ASC entry. `devMode = true`.
- **Project:** `@kiniliaapp/kinliadev` (dev)
- **Bundle ID:** `life.kinlia.dev`
- **ASC App ID:** `6748651413` (dev/staging TestFlight)
- **Credentials:** Distribution cert `F5D51AB76A35B61C24CBCCF4E072529` (shared), provisioning profile `GWDS4A6QGA` (kinliadev-scoped)

Note: from 2026-04-18 to 2026-05-16, testflight was bundled with production (`devMode = false`, used production bundle/project). This was reverted because TestFlight should be testable as the dev app, not as the production app pre-release.

#### Production build (App Store — production bundle)

`yarn build:production`

- **Project:** `@kiniliaapp/kinlia` (production)
- **Bundle ID:** `life.kindra.Kindra`
- **ASC App ID:** `1292021975` (production Kinlia App Store entry)
- **Credentials:** Distribution cert `F5D51AB76A35B61C24CBCCF4E072529` (shared), provisioning profile `HFR7AS66D2` (kinlia-scoped)
- Version is set in `app.config.ts` → `version` field
- Build number auto-increments via `appVersionSource: "remote"` in `eas.json`

#### Android — no yarn script yet

Only iOS scripts exist in `package.json` as of 2026-05-16. For Android production:

```bash
EAS_BUILD_PROFILE=production npx eas-cli build --platform android --profile production --non-interactive --no-wait
```

- **Package:** `life.kindra`
- **Build type:** AAB (app-bundle) for Play Store
- Must use the correct Play Store upload keystore (not the EAS dev keystore)
- No auto-submit configured for Android — Play Store upload is manual

#### GitHub Actions workflow — manual-dispatch only since 2026-05-20

The `TestFlightDeploy.yaml` workflow is configured to trigger ONLY on `workflow_dispatch` (manual). Merging to `testflight` does NOT fire an EAS build. This is intentional — see incident below.

To run the cloud build manually: `gh workflow run "TestFlight Deploy" --ref testflight` or use the Actions tab. To run locally (canonical path): `yarn build:testflight`.

⚠️ **Do NOT re-enable `on: push: branches: [testflight]` without reading this.** On 2026-05-20, push-trigger + local build ran in parallel for the same commit — two EAS credits burned. Manual-dispatch eliminates this. Also: the workflow doesn't set `EAS_BUILD_PROFILE` before `eas build` (2026-04-22 issue), so even with push-trigger it would fail with a project-ID mismatch. Fix that too before re-enabling.

#### Key Configuration Files
- `app.config.ts` — `devMode = (EAS_BUILD_PROFILE !== 'production')`. Controls bundle ID, slug, project ID. **TestFlight uses devMode=true (dev bundle).**
- `eas.json` — Build profiles and submit profiles. Submit `ascAppId`: `1292021975` for production, `6748651413` for testflight.
- `package.json` — `build:testflight` and `build:production` scripts.

#### Important Notes
- **EAS builds from the working directory**, not just committed code. Always `git stash` uncommitted changes before building if you only want committed code.
- `appVersionSource: "remote"` means build numbers auto-increment on EAS servers. The `buildNumber`/`versionCode` in `app.config.ts` is ignored for actual builds.
- Two EAS projects exist: `kinliadev` (dev, project ID `d6399725...`) and `kinlia` (production, project ID `b45916c5...`). The `devMode` flag in `app.config.ts` switches between them.
- **Never paste the raw `eas-cli build` command into a terminal manually.** zsh line-wrap can drop `--auto-submit` (the line-break gets interpreted as a separate command), and then you have to run submit by hand. The yarn scripts pass the whole command as a single string from `package.json` and avoid this.

#### EAS Secrets are Scoped to a Project — Always Force the Right Project When Inspecting

**The rule:** EAS environment variables (Secrets) are scoped to a specific EAS project. The Kindra app has TWO EAS projects (`@kiniliaapp/kinliadev` for dev/testflight, `@kiniliaapp/kinlia` for production). A secret stored on the wrong project is **invisible** to the build. When inspecting or creating production secrets, ALWAYS prefix the command with `EAS_BUILD_PROFILE=production` so the CLI resolves the correct project.

**Why (April 28, 2026 incident):** Two production builds (iOS `3240a10b...`, Android `a7f101ea...`) failed at the Sentry source-map upload step with `Auth token is required for this request`. The `SENTRY_AUTH_TOKEN` had been created on `kinliadev` (where dev/testflight builds saw it) but not on `kinlia` (the production project). A pre-flight auditor was supposed to catch this but ran `eas env:list` without forcing the profile, so it resolved to the dev project and reported the token as "Present". Two build credits were burned at 100%+ usage (overage charges).

**How to apply:**
- To inspect production secrets: `EAS_BUILD_PROFILE=production npx eas-cli env:list --environment production`. Confirm the resolved project slug/ID matches `@kiniliaapp/kinlia` / `b45916c5...` before trusting the result.
- To create a production secret: `EAS_BUILD_PROFILE=production npx eas-cli env:create --name <NAME> --type secret --environment production --value <value>`.
- When verifying a token, do a live API ping (e.g., `curl -H "Authorization: Bearer $TOKEN" https://sentry.io/api/0/`) — "Present" is not the same as "valid".

#### Apple Pay / Capability Changes Require Provisioning Profile Regeneration

**The rule:** Whenever you add, remove, or rename a Bundle ID capability or its associated identifiers (Apple Pay Merchant IDs, Push environment, App Groups, associated domains, iCloud containers, etc.) — whether the change is in `app.config.ts` Expo plugin blocks, in the entitlements file, or in the Apple Developer Portal — the EAS-cached provisioning profile becomes stale. You MUST regenerate the profile via `EAS_BUILD_PROFILE=<profile> npx eas-cli credentials -p ios` → "Set up a new provisioning profile" before the next build. Otherwise the build will fail at Xcode's `GatherProvisioningInputs` step with `Provisioning profile "..." doesn't include the <X> capability` or `doesn't match the entitlements file's value for the <Y> entitlement`.

**Why (May 1, 2026 incident, build `88a27522...`):** Changing `merchantIdentifier` from `merchant.kinlia` to `merchant.com.Kinlia` made the EAS-cached provisioning profile stale (created before Apple Pay was enabled on that Bundle ID). Build failed at code-signing. Cost: 1 build credit. No pre-flight auditor catches this yet — see `~/.claude/skills/build-app/patterns.md` FASTLANE-004.

**How to apply:**
- Before any build that follows a change to `app.config.ts` Expo plugin blocks (Stripe, Branch, expo-notifications, expo-apple-authentication, etc.) or to entitlements: ask "did this change the requested capabilities or any named identifier?" If yes, ASK FIRST — do not auto-build.
- Two valid responses: (A) update Apple Developer Portal (enable the capability, associate the Merchant ID / App Group / etc.), then `eas-cli credentials` regenerate the profile; OR (B) conditionalize the change so dev/testflight builds skip the capability they cannot satisfy (flag the resulting coverage gap).
- For Apple Pay specifically: the Merchant ID name MUST match exactly across `app.config.ts`, the entitlements file, the Apple Developer Portal Merchant IDs list, and the Bundle ID's Apple Pay capability associations. `merchant.com.Kinlia` and `merchant.kinlia` are not the same.

#### Native dirs are gitignored — always prebuild after `app.config.ts` edits

**The rule:** `android/` and `ios/` are fully gitignored in this repo (zero tracked files under either). When `app.config.ts` is edited — especially `version`, `ios.bundleIdentifier`, `android.package`, or any Expo plugin block — the local native dirs do NOT update automatically. EAS uploads the working tree as-is and uses the LOCAL `android/app/build.gradle` `versionName` and `ios/<App>/Info.plist` `CFBundleShortVersionString`, NOT the values declared in `app.config.ts`. After every `app.config.ts` edit that touches one of those fields, run `npx expo prebuild --clean` to regenerate the native dirs from `app.config.ts` BEFORE building.

**Why (May 2, 2026 incident, Android build `5678bffe...`):** `app.config.ts` version was bumped to `1.80.11` but no one ran `expo prebuild`. The Android build stamped the AAB with the old `versionName "1.80.06"` from `android/app/build.gradle`. Cost: 1 EAS credit, could not upload to Play Console. EAS's warning about ignoring `android.package` applies to `version`/`versionName` the same way.

**How to apply:**
- After any `app.config.ts` edit, before building: run `npx expo prebuild --clean` from repo root. The `--clean` flag is required — without it, prebuild merges instead of regenerating, and stale values can still survive.
- Hand-editing `android/app/build.gradle` or `ios/<App>/Info.plist` as a workaround is fragile because (a) `git status` shows clean (the dirs are gitignored, so auditors cannot see the drift) and (b) any future `expo prebuild` run wipes the hand-edit. Treat hand-edits as time-sensitive emergencies only, and note them in the commit message so they are not forgotten.
- The `build-prereq-auditor` should compare `app.config.ts` `version` against `android/app/build.gradle` `versionName` (Android builds) or `ios/<App>/Info.plist` `CFBundleShortVersionString` (iOS builds), scoped per-platform — see `~/.claude/skills/build-app/patterns.md` VERSION-001 for the full auditor spec.

#### `.easignore` REPLACES `.gitignore` for EAS uploads — "gitignored" does NOT mean "not shipped"

**The rule:** When a `.easignore` exists at repo root (it does, in KindraApp), EAS uses it *instead of* `.gitignore` to build the upload archive — replacement, not addition. So a gitignored secret file (e.g. `.env.sentry-build-plugin`) is still uploaded to the remote EAS builder unless `.easignore` also excludes it. For secret-bearing files, **absent-from-disk is the safe state at build time**; secrets belong in EAS environment variables, not on disk.

**Why (Aug 5, 2026, build `a0a56da9...`):** Verified during the post-mortem for iOS testflight build 172 — `.gitignore` was found to have zero influence on the archive contents because `.easignore` supersedes it. No incident yet; documented before one happens.

**How to apply:** Before any build, confirm no secret file is sitting on disk; if a file must exist locally but never upload, add it to `.easignore` explicitly and verify — adding it to `.gitignore` accomplishes nothing. See `~/.claude/skills/build-app/patterns.md` DECISION-009 and DECISION-006.

#### More than one KindraApp checkout exists — verify the directory before every fix

**The rule:** KindraApp has at least two working copies: `~/Sites/KindraApp` (day-to-day, feature branches) and `~/Sites/kindraapp-tf-build` (the testflight build worktree, on `testflight`). Any dependency install, config edit, or pre-flight remediation must `cd` to the ABSOLUTE path of the checkout that will actually be built, print `pwd` + `git rev-parse --abbrev-ref HEAD`, and re-run the failing check in that same directory to prove the fix landed.

**Why (Aug 25, 2026, builds `91651c8e` iOS 176 / `cf885a62` Android vc19):** an expo-doctor version-drift fix was run in `~/Sites/KindraApp` while the build uploaded from `~/Sites/kindraapp-tf-build`. `npx expo install` reported success against the wrong tree; the build tree was still drifted. Caught pre-flight, no credit lost. Agent bash calls reset cwd between invocations, so cwd drift is the default, not the exception.

**How to apply:** Never trust a "fix applied" or an auditor PASS that does not name the absolute path it ran in. See `~/.claude/skills/build-app/patterns.md` SKILL-006, DOCTOR-006, DOCTOR-007.

#### A missing config block is not proof it was never wanted — read the file's history

**The rule:** Before concluding that an absent config key (`eas.json` env block, a plugin entry, a script) is a deliberate omission, run `git log -S'<key>' -- <file>` or `git log -p --follow -- <file>`. If the key once existed and disappeared inside a revert, a merge-reapply, or a commit about something else, that is accidental LOSS, not design — say so and cite the removing SHA.

**Why (Aug 25, 2026):** the `build.testflight.env` block added at `bc137882` (2026-05-01) was silently dropped by the `d94e42df` revert/reapply (2026-05-15) and fully removed at `a55116fb` (2026-08-05). A July post-mortem had recorded the absence as an intentional design decision because builds still worked — they work only because git-tracked `.env` rides along in the EAS archive. "It works" never establishes "it was designed this way."

**How to apply:** `eas.json` is ASK-FIRST — report the loss and propose restoration; do not auto-edit. See `~/.claude/skills/build-app/patterns.md` META-006 and `KindraApp/docs/plans/2026-08-25-restore-testflight-env-block.md`.

**Status update (Sept 18, 2026) — this specific block is RESTORED; the rule stands:** `1f25cafb` (PR #409, 2026-08-27) put all 5 `EXPO_PUBLIC_*` vars back into `build.testflight.env`, verified at build commit `8f188d09` via `git show 8f188d09:eas.json`. Do not re-report it as lost, and treat the restoration plan doc as closed.

#### A documented config claim expires — re-verify before restating it

**The rule:** Before restating any "still missing / still broken / still unresolved" config claim from CLAUDE.md, a patterns.md entry, or a prior post-mortem, re-run the one command that proves it at the current commit and cite the output. An inherited claim is a hypothesis, not evidence — the same standard as Plan Verification Rule 1.

**Why (Sept 18, 2026):** the note above sat stale for three weeks, and a build post-mortem (patterns.md DECISION-014, 2026-09-16) copied "the testflight env block is still unrestored" forward from an earlier entry without running `git show <commit>:eas.json`. It had been restored since Aug 27. Documentation that repeats itself unchecked propagates errors faster than chat does, because the next reader treats it as settled.

**How to apply:** when you cannot re-verify, write "not re-verified this run" instead of asserting continuity; when you do correct a stale claim, append a dated correction rather than rewriting history. See `~/.claude/skills/build-app/patterns.md` META-010.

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

## File Safety

- NEVER delete files without explicit user approval
- NEVER overwrite existing files without asking first
- When updating a file, show me what will change before doing it
- If a file exists at the target path, ask before proceeding

## File Editing Rules

- When ADDING content to an existing file, use the Edit tool (append), NOT the Write tool (overwrite)
- Only use Write tool when creating NEW files or when explicitly asked to replace entire file contents
- Before overwriting any file, confirm with the user first
