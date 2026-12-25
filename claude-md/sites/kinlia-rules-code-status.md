# Kinlia product rules — where the code stood

Moved here word for word from `~/Sites/CLAUDE.md` on 2026-12-25. Each note records what the code
did on the date it names; it is a hint about where to look, not the current state. The rules
themselves, in the owner's words, stay in `~/Sites/CLAUDE.md`.

---

**After this rule:** What this means (Claude's reading, not her words): on the organizer portal's Orders page, a person who is an event organizer and not a leader of the community sees ticket orders only for their own events, and can refund …

Where the code stood on 2026-12-22 (staging, community 2765): the ticket lists already follow the first sentence. The community product order list does not, so the code is wrong there (Work Board card `kindra:note:organizer-sees-other-events-addons`).

---

**After this rule:** Gina, 2026-12-22, later the same day: "event organizers have email and phone numbers for everyone attending their events.. not everyone in the community."…

Where the code stood on 2026-12-22 (kindra `develop` after PR #2185): the code is wrong. An event organizer who is not a leader of the community is still sent every member's email and phone number by the community Members list, and can download paying members' emails and phone numbers. `KindraWeb.OrganizerAuth.authorize_community_access/2`, added that day, lets event organizers into those actions because the plan kept what they could already do. Do not ask her this again; plan the fix (Work Board card `kindra:note:organizer-sees-all-member-contacts`).

---

**After this rule:** Gina, 2026-12-22, on who sees the contact details of the people running an event: "The people who can see the email and phone number of event's hosts and assistance are teh community leaders. The event hosts/organizers c…

Where the code stood on 2026-12-22 (kindra `develop` after PR #2185, per that day's intent check, which ran the request): the code is wrong. Any signed-in person can fetch another community's event and receive its hosts' emails and its assistants' names, emails and phone numbers. Do not ask her this again; plan the fix (Work Board card `kindra:note:event-team-contacts-open-to-anyone`).

---

**After this rule:** Gina, 2026-12-23, asked "Should a person who is not Kinlia staff, not a leader of the event's community, and not working on the event be stopped from changing that event?": "Yes. Stop anyone who is not Kinlia staff, not …

Where the code stood that day (kindra `develop` after PR #2185): the code is wrong. A leader of any community can change an event in a community they have no part in (`Events.Policy` `:update_event` asks only "does this person lead any community?"; the 2026-12-22 probe changed another community's host and it saved). Do not ask her this again; the fix is planned in kindra `docs/plans/2026-12-23-event-team-contacts-only-for-leaders-and-same-event.md`.

---

**After this rule:** Gina, 2026-12-23, later the same day, asked who "anyone" covers and whether an added host can add another host: "assistants can add another assistant. Assistants can NOT change the event or refudn or do antying like they…

Where the code stood on 2026-12-23 (kindra `develop`, `Kindra.Dating.Events.Policy` `authorize(:update_event, ...)`, read that day): the code is wrong. One check covers both the host and the assistants. It lets in Kinlia staff, the event's creator, and anyone who created or leads ANY community, so a leader of one community can change the host of another community's event (seen on staging: a leader of other communities was not refused on someone else's event). It refuses a named host who is not the creator and leads no community, so that person cannot add an assistant to their own event. Plan the fix (Work Board card `kindra:note:event-team-who-may-change`).

---

**After this rule:** Gina, 2026-12-23, on whether an event organizer may edit the community's products: "event organizer who is not a community leader should NOT be able to edit the community's products."…

Where the code stood on 2026-12-22 (staging, community 2765, seen in the portal): the code is wrong. Signed in as an event organizer of TEST Claude who is not a leader, the portal's products page opened TEST Mug, saved a change, and the change showed on the public community page. Do not ask her this again; plan the fix (Work Board card `kindra:note:organizer-can-edit-products`).

---

**After this rule:** Gina, 2026-12-24, on people who bought a product or donated with no ticket to his events: "so Ben doesn't get that list.. but he should be able to invite the entrie community.. but he can do that via email or text withou…

Where the code stood on 2026-12-24 (kindra `develop` at `bc12a0d3`, read not run): the code is wrong on all three. Members and join requests still fill in email and phone for the organizer's ticket buyers, event team and leaders (`kept_contact_emails/2`); the invitations list sends every invited person's email and phone; product lines and donations, and their downloads, send every buyer's and donor's. Plan the fix (Work Board cards `kindra:note:organizer-members-page-no-contacts`, `kindra:note:organizer-sees-invited-peoples-contacts`, `kindra:note:organizer-sees-product-buyers-and-donors-contacts`).

---

**After this rule:** Gina, 2026-12-23, on adding someone to an event's team: "yes let the organizer add a team member by email or phone number, and ignore capital letters in the email". And: "i thought we already have the bility to add by ph…

Where the code stood that day (kindra `develop` at `2906b4e7`, read not run): the code is wrong. Adding a community leader or event host (`LeaderInviteController`) already takes an email or a phone number and ignores capitals. Adding a person to ONE EVENT's team (`new_assistants_have_accounts/1` and `nested_params_ids/1` in the admin `event_controller.ex`) looks them up by exact email only, so someone who signed up with only a phone number can never be added and the organizer is told "No Kinlia account uses X". Do not ask her this again; plan the fix (backend, website and app Team screens together).

---

**After this rule:** Gina, 2026-12-23, asked "should the switch to Kinlia's Stripe account for hosts without Stripe also happen for events where every ticket is free?": "no to this". Do not ask her this again.…

Where the code stood that day (kindra, `WebsiteTicketing.ensure_stripe_connected/1`, read that day): the code is wrong. Opening the ticket page of any event in a community with no working Stripe, a free one included, emails the leaders and makes gina@kindra.life the community's creator; nothing checks whether the event has anything to pay for. Plan the fix (Work Board card `kindra:note:free-event-no-stripe-switch`). Not decided by owner: a free event that also offers a paid add-on (a paid membership, for example), where money does move.
