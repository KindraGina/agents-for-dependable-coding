# Kinlia "host has no Stripe" rules: Gina's exact words

Moved here word for word from `~/Sites/CLAUDE.md` on 2026-12-25 so that file stays small. The short summary is still there. Read all of this before any work in this area and quote Gina from here. New decisions are added at the bottom, in her exact words with the date.

The old section was:

## Kinlia "host has no Stripe" rules (owner's words, 2026-12-14 to 2026-12-23) — read before any Stripe-account or "switch to Kinlia" work, in any repo

Gina, 2026-12-14: "If the host has no stripe, it defaults to kinlia, liek with tickets". 2026-12-17, asked whether products, services and community-page memberships should also move to Kinlia's Stripe account when a host's account is broken: "yes agree with this" (not built yet; Work Board card `kindra:note:products-switch-to-kinlia-stripe`).

Gina, 2026-12-23, on when that fallback applies: "fall back to kinlia stripe is when they ahve already set up stripe and there is problem. It is not at teh begining.. jsut a fall back later." This is the newer, more exact rule: read the 2026-12-14 sentence through it. (Claude's reading, not her words: a host who has never set up Stripe is rightly told "Connect to Stripe before activating offerings." when switching on a PAID offering, so never report that sentence as a bug, as "not built yet" or as a limit she did not ask for. A FREE offering needs no Stripe; that is separate.) Do not ask her this again.

Gina, 2026-12-23, asked "should the switch to Kinlia's Stripe account for hosts without Stripe also happen for events where every ticket is free?": "no to this". Do not ask her this again. (Work Board card `kindra:note:free-event-no-stripe-switch`.)

Gina, 2026-12-17: "If something happens to the stripe account it reverts to kinlia . pelase confirm" (typed in a kindra terminal while a ticket-plus-membership fix was being built; it had been quoted in code and plans but was missing from this file until 2026-12-25).

Gina, 2026-12-25, asking for the plan of Work Board card `kindra:note:products-switch-to-kinlia-stripe` (products, services and community-page memberships): "It applies only to hosts who had Stripe set up and now have a problem with it."

Gina, 2026-12-27, typed by voice in the kindra planning terminal for the add-ons-without-a-ticket plans, after being told that the daily Stripe check hands a community back to the host's broken Stripe every day: "Let me explain this, Kinlia stripe is only used when a community has already set up their own tribe and has been selling tickets and then suddenly something goes wrong and then Kinlia will be there so their ticket sales don't stop but when somebody creates a community and creates an event it should definitely not default to Kinlia stripe. They need to set up their own stripe to pay for their to get money for their own events can these drive is only a fallback if they already have a stripe that is receiving money and there's some problem." (Claude's reading, not her words: "own tribe" is most likely "own Stripe", and "can these drive" is most likely "Kinlia Stripe". The code was wrong on 2026-12-27 in two ways: the switch happens for a community that never set up Stripe, and a daily check hands the community back to the broken account. Work Board card `kindra:note:stripe-fallback-daily-restore-flip-flop`.) Same message: "so we need to fix this".

Gina, 2026-12-27, same conversation, on communities Kinlia runs with stand-in leaders: "when kinlia is running a community with stand-ins.. there are no paid offerings for sale.. no tickets, no products, no services, so this is irrelevant". Do not plan or ask about selling paid offerings on a stand-in community, or in the gap after it is claimed.

Gina, 2026-12-28, shown Claude's example of a buyer trying to buy a T-shirt from a host who never finished setting up payments, as a reason to put a "Message the host" button in purchase errors: "this should NEVER happend. nothing can be sold without stripe set up". (Claude's reading, not her words: the button idea is dropped. Do not raise it again.)
