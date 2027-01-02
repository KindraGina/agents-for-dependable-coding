# Kinlia promo code and affiliate link rules: Gina's exact words

The short summary is in `~/Sites/CLAUDE.md`. Quote Gina from here. New decisions are added at the bottom, in her exact words with the date.

Gina, 2027-01-01, asked "what are the questions?" about the plan to fix the promo code and affiliate link bugs. Claude showed her six points, each as Claude's recommendation, and wrote: "If you agree with all of them, just reply "yes". Otherwise, tell me which one to change." Gina, 2027-01-01: "yes"

The six points as she saw them (Claude's wording, not hers; her word is "yes"):

1. Deleting a promo code or affiliate link that a buyer has already used: "I recommend that it disappears from the host's list and stops working for new buyers. Past orders would still show it, and refunds would still come out right."
2. Switching off an affiliate link: "I recommend that the link still opens the event page, but gives no discount and counts no clicks or sales."
3. What counts as a use, when a promo code has a maximum number of uses: "I recommend that a checkout someone starts but doesn't finish stops counting after 15 minutes, and that a refunded order gives its use back."
4. Discounts that make no sense: "I recommend refusing to save a promo code with a discount of 0 or less, or a percentage over 100%."
5. Two people editing promo codes on the same event: "Today one person's save can erase a code the other just added. I recommend that each code saves on its own. This also needs a website change, which needs its own plan, so the problem isn't fully fixed until both are live."
6. Capital letters in promo codes: "Today a host can save both "SAVE10" and "save10", and then a buyer who types either one gets an error at checkout. I recommend treating them as the same code, so the host sees "That code already exists on this event.""

(None of this was built on 2027-01-01. The server half is planned in kindra `docs/plans/2026-12-26-promo-code-fixes.md`; the website half had no plan yet. Her 2026-12-26 words on two people editing the same event's promo codes are in `kinlia-organizer-rules-owner-words.md`.)

Gina, 2027-01-01, pasted a note from another terminal about promo codes that stop working too early (in California a code set to end on a day is refused from about 4 PM that day; a code with no end date stops about 8 hours before the event ends; that note is pasted text, not her words) and asked: "does the plan fix this as well:". Claude said no, recommended adding it to the same plan, and wrote: "After the fix, a promo code would work until its end time on the event's own clock. A code with no end date would work until the event ends." Gina, 2027-01-01: "add it"

(Not built on 2027-01-01; it is item 11 of the same kindra plan.)
