# Kinlia "host has no Stripe" rules: Gina's exact words

Moved here word for word from `~/Sites/CLAUDE.md` on 2026-12-25 so that file stays small. The short summary is still there. Read all of this before any work in this area and quote Gina from here. New decisions are added at the bottom, in her exact words with the date.

The old section was:

## Kinlia "host has no Stripe" rules (owner's words, 2026-12-14 to 2026-12-23) — read before any Stripe-account or "switch to Kinlia" work, in any repo

Gina, 2026-12-14: "If the host has no stripe, it defaults to kinlia, liek with tickets". 2026-12-17, asked whether products, services and community-page memberships should also move to Kinlia's Stripe account when a host's account is broken: "yes agree with this" (not built yet; Work Board card `kindra:note:products-switch-to-kinlia-stripe`).

Gina, 2026-12-23, on when that fallback applies: "fall back to kinlia stripe is when they ahve already set up stripe and there is problem. It is not at teh begining.. jsut a fall back later." This is the newer, more exact rule: read the 2026-12-14 sentence through it. (Claude's reading, not her words: a host who has never set up Stripe is rightly told "Connect to Stripe before activating offerings." when switching on a PAID offering, so never report that sentence as a bug, as "not built yet" or as a limit she did not ask for. A FREE offering needs no Stripe; that is separate.) Do not ask her this again.

Gina, 2026-12-23, asked "should the switch to Kinlia's Stripe account for hosts without Stripe also happen for events where every ticket is free?": "no to this". Do not ask her this again. (Work Board card `kindra:note:free-event-no-stripe-switch`.)

Gina, 2026-12-17: "If something happens to the stripe account it reverts to kinlia . pelase confirm" (typed in a kindra terminal while a ticket-plus-membership fix was being built; it had been quoted in code and plans but was missing from this file until 2026-12-25).

Gina, 2026-12-25, asking for the plan of Work Board card `kindra:note:products-switch-to-kinlia-stripe` (products, services and community-page memberships): "It applies only to hosts who had Stripe set up and now have a problem with it."
