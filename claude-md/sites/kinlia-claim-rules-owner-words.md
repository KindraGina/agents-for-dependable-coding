# Kinlia community claim rules: Gina's exact words

Moved here word for word from `~/Sites/CLAUDE.md` on 2026-12-25 so that file stays small. The short summary is still there. Read all of this before any work in this area and quote Gina from here. New decisions are added at the bottom, in her exact words with the date.

The old section was:

## Kinlia community claim rules (owner's words, 2026-12-22 and 2026-12-23) — read before any claim or "who leads this community" work, in any repo

Gina, 2026-12-22: "Tehre is a difference between someone claiming a community that we set up... so has as a placeholder ginarlevy@gmail.com or bravokim888@gmail.com as the leader.. those are placeholders.. and this is correct. Is someone other than me or her is listed, then that means there already is a leader adn so the response should be different. We can still ask, is this your community? If yes, then say, “This community already has a leader. Are you also part of the leadership team? The leader is _____ . Please ask them to invite you as another leader.”"

Gina, 2026-12-23, asked "Is gina@kindra.life also a placeholder, the same as ginarlevy@gmail.com?": "yes gina@kindra.life is also a placeholder."

Gina, 2026-12-23: "all leaders have names". And: "a community must have a leader". Do not build or ask about a leader with no name or a community with no leader.

Gina, 2026-12-23: "treat jon@kinlia.com and gina@kinlia.com and gina@kindra.life as not real hosts". The same day she named twelve outside accounts as "stand in people (not real leaders/hosts)" and "yes all these people are not real hosts." (their emails are only in the kindra list named below). And: "yes. jon@kinlia.com is NOT a real host."

Gina, 2026-12-24, on what happens when a claim is approved: "for every placeholder/stand-in, when a new person claims it , they should repalce the stand-in and the stand-in should be removed." Do not ask her this again. (Built in kindra pull request 2184, not merged on 2026-12-24.)

What this means (Claude's reading, not her words): a community led only by placeholder (stand-in) accounts can be claimed. One a real person leads cannot; the host is told who leads it and to ask for an invite. The list lives in kindra `CommunityClaim` (`@placeholder_leader_emails`); never write a second list. gina@kindra.life is also the account that stands in as creator while a real leader's Stripe is broken (the real leader is then in `original_creator_id`); that community has a real leader.

Gina, 2026-12-25, after being told that a stand-in can stay on as co-leader when a real person already leads the community and someone else's claim is approved: "we shuld remove the stand-in once a real person is added. that can be done manually or automatically." (Not built for that case on 2026-12-25.)

Gina, 2026-12-27, asking a KindraApp terminal for a plan: "let a host claim a community in the app the same way as on the website." (Not built on 2026-12-27; plan: KindraApp `docs/plans/2026-12-27-claim-community-in-app.md`.)

Her earlier words about how claiming works, copied on 2026-12-27 from kinlia-web pull request 327, its plan `docs/plans/2026-12-17-community-claim-fixes.md` and the Work Board card `KindraApp:note:community-claim-in-app`, because they were not in this file:
- 2026-12-17, about the app and the website: "They might be working differently and i want to make sure they work the same."
- 2026-12-22: "the form should require them to answer what their role is"
- 2026-12-22: "please add a back link on the claim form."
- 2026-12-22, about someone whose claim is waiting: "she should be able to start another community."
- 2026-12-22: "yes when a leader clicks add a community they should also get is this your community."

Gina, 2026-12-27, told that the "Message the host" button also showed on events from communities nobody has claimed (she says she has said this many times; do not raise it or ask her again):
- "I DON'T CARE ABOUT COMMUNITIES THAT HAVE NO REAL PERSON LEADING THEM. ANY EVENTS THAT DO NOT HAVE REAL PEOPLE LEADING THEM DO NOT SELL TICKETS, DO NOT SELL PRODUCTS AND SERVICES AND THERE IS NO ONE TO MESSAGE. so if there are events shared that are being scrapped .. they should not have a way to reach a host. any questions about this? unclaimed communities should not have a way to reach a host."
- "unclaimed communities should not show up as a community page in kinlia. And fi there is an event from an unclaimed community.. we do not have message the host button."
(Claude's notes, not her words, checked that day: the event itself still shows. On staging an unclaimed community's page already answers "not found" (kindra pull request 2184); on the live site it still opened that day, because that work was not released there. The button is hidden in kinlia-web pull request 391.)

Gina, 2026-12-28, asked whether events@kinlia.com is a stand-in account, like gina@kinlia.com: "events@kinlia.com is a stand-in leader." Do not ask her this again. (Claude's note, not her words: on that day it was not yet in the kindra `@placeholder_leader_emails` list, so the server still counted it as a real leader.)
