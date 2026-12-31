# Kinlia event extras (parking, tent rental) rules: Gina's exact words

The short summary is in `~/Sites/CLAUDE.md`. Quote Gina from here. New decisions are added at the bottom, in her exact words with the date.

Gina, 2026-12-27, after Claude explained that the old admin panel's "Add Add-On" button makes an extra for one event and that Claude found no such button in the organizer portal: "but there is another issue... does the current portal allow add-ons like parking or tent rental on events? It should have the same functional as the old admin panel. Please advise."

(Claude's reading, not her words: a person setting up an event's tickets in the organizer portal should be able to add an extra that belongs to that one event, as "Add Add-On" does in the old panel. How it looks and what it is called were not decided by owner on that day.)

Where the code stood on 2026-12-27 (kinlia-web `origin/staging` 54476cd, kindra `origin/develop` 1a2c97fb3): not possible in the portal. `TicketTypeEditor.tsx` never sends `is_addon`. The server accepts it (`ticket_type.ex` casts `:is_addon`). The portal's products have only a community, not an event (`marketplace/product.ex`), so one ticked "As an add-on at event checkout" is offered at every event of the community.

Gina, 2026-12-27, after Claude proposed a button called "Add an extra" on the event's tickets section, for an extra that belongs to that one event, does not use up the event's capacity, and can be added by anyone who can change the event: "yes shoudl be add an extra becus it is part of an event, and isn't a separate product. pelase write a plan for "Add an extra" button."

(Claude's reading, not her words: this settles the name, left open above. The plans, not built on that day: kinlia-web `docs/plans/2026-12-27-add-an-extra-to-an-event.md` and kindra `docs/plans/2026-12-27-extras-do-not-sell-out-the-event.md`.)

Gina, 2026-12-27, after Claude suggested telling hosts in the "Add an extra" window that an extra does not use up the event's capacity: "it would be assume that an extra doesn't impact the ticket capacity. not sure you need to say it."

(Claude's reading, not her words: extras never count towards the event's capacity, and the window does not need a sentence about it.)

Gina, 2026-12-30, after Claude asked whether the phone app should stop asking for contact details for every parking spot: "if someoen buys parking, they are alrady giving their contact info when they make the purchase . is that what you are asking about? I'm confused. i don't want people being asked for contact info that we alraedy have. so yes, use the buyer's details for parking"

(Claude's reading, not her words: an extra never gets its own name, email or phone boxes; it uses the buyer's. The website already does this. The phone app did not on that day. Plan, not built on that day: KindraApp `docs/plans/2026-12-30-extras-use-buyers-details.md`.)

Gina, 2026-12-31, after Claude asked whether the phone app should say tickets are sold out while parking is still for sale: "when tickets are sold out , then it says tickets are sold out but add-one (ie parking) is still available."

(Claude's reading, not her words: when every ticket is gone and an extra can still be bought, the ticket screen says so in words. The question was about the phone app. The website's ticket page had no such words on that day either; whether she wants it there too was not asked. Plan, not built on that day: KindraApp `docs/plans/2026-12-31-say-tickets-sold-out-extras-available.md`.)

Gina, 2026-12-31, after Claude said the website's ticket page never says "sold out" either and asked whether she wants the same sentence there: "yes but tell me what the plan says."

(Claude's reading, not her words: the website's ticket page says it too. Plan, not built on that day: kinlia-web `docs/plans/2026-12-31-ticket-page-says-sold-out.md`.)
