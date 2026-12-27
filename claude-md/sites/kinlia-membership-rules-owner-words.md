# Kinlia membership rules: Gina's exact words

Moved here word for word from `~/Sites/CLAUDE.md` on 2026-12-25 so that file stays small. The short summary is still there. Read all of this before any work in this area and quote Gina from here. New decisions are added at the bottom, in her exact words with the date.

The old section was:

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
- Gina, 2026-12-17, on who a membership is for: "Whensomeone buys a membership they need to say who the membership is for with email and phone. Someone can buy a membership for someone else. it has nothing to do with the ticket hodlers."
- Gina, 2026-12-17: "membership can only be cancelled not refunded. Yes the person who pays for a gift membership should be get an emai."
- A host cannot end a lifetime membership. (2026-12-15)
- Buyer-facing wording is "subscribe", never "join" ("join" means the community page in the app). (2026-12-17)
- At event checkout a buyer can buy add-ons, memberships included, with no ticket. (2026-12-17)
- Gina, 2026-12-27, asking for the plans `kindra docs/plans/2026-12-17-addons-without-ticket-at-event-checkout.md` and `kinlia-web docs/plans/2026-12-27-addons-without-ticket-website.md`: "Plan the server and website halves together, so a buyer on an event page can buy any add-on, memberships included, with no ticket. Also cover the Work Board card kindra:note:community-page-membership-for-someone-else: on a community page, buy several memberships at once or for someone else. Follow the membership rules in ~/Sites/CLAUDE.md."
- Gina, 2026-12-23, asked "Should I remove the purchase limit completely?" (the server's limit of 10 product or membership purchases a minute, shared by every buyer on Kinlia because the server sees them all at one address): "yes. let's do the purchase limit in a differen tplan so we can finalize and merge 2190". Never put a per-address limit on purchases again. (Built as kindra PR #2212, open on 2026-12-27.)

How to apply:
- A membership bought with a ticket and one bought on its own must behave the same. Any difference in the code is a bug to fix, never a design to keep, explain or ask about.
- Never plan, build or recommend a refusal or limit for: more than one membership in a purchase, a free membership, a lifetime membership, or a membership at ticket checkout. Never plan a membership refund.
- Do not ask Gina any of these points again. If the code does something else, say "the code breaks rule N" and plan the fix.
- A technical limit (for example, Stripe needs one payment per subscription) is yours to solve behind the scenes. It is not a reason to restrict what the buyer can buy.

**Why:** between 2026-12-11 and 2026-12-17 terminals in kindra and kinlia-web each treated a ticket-checkout membership as a different, lesser thing (a one-off refundable line; one membership per order; no lifetime; no free) and asked her the same questions again. Each repo's terminal has its own notes and could not see the others' answers.
