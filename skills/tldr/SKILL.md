---
description: One-sentence, plain-English summary of where things stand right now. Run /tldr whenever the conversation has become too long or technical to follow. No jargon, no code, no lists — just the situation in one sentence.
---

# TL;DR — One Sentence, Plain English

The user is non-technical and the conversation has gotten too dense to parse. Give them the situation in ONE sentence a smart friend with no coding background would understand.

## CHECK THE REAL THING — READ FIRST (owner rule, 2026-12-24)

Gina, 2026-12-24: "Every skill the agents need to check the actual site and check the actual code. None of this laziness of working from memory."

1. **Read the real code, in the version that matters.** What staging or production does comes from a freshly fetched `origin/<staging or production branch>`, not from whatever is checked out on this Mac. A search that errors or finds nothing is not an answer: find out why (wrong folder, wrong branch, wrong name) before going on.
2. **Open the real page and use it.** For anything a person sees or presses, open it in Chrome, follow every new or changed button and link to where it ends, and write down what appeared. "200", "it answered" or "it loaded" is never proof: the website answers 200 for addresses that do not exist, so read what the page shows and compare it with a made-up address. Work not on staging yet: open a local copy, then follow its links to the real sites. Mobile app: look in the simulator.
3. **Staging and production are separate checks.** If the change points at, or depends on, something on both, check both. On production only look: never sign in, submit, buy, send or change anything there.
4. **Report exactly what was checked:** which page or file, on which site or branch, and what it showed. Everything else is written as "I did not check this: [what, and why]". Never word a check as stronger than it was.
5. **Check it yourself.** Another agent's or terminal's word, a plan's claim or an earlier report is a hint about where to look. If you review work, a claim about a page or button that nobody opened is a must-fix, not a note.

No Chrome tools, a sign-in is needed, or Chrome is already signed in and skips the page (a login page, for example)? Never sign out or in as someone else; to see what a signed-out person sees, open the page in a separate throwaway headless Chrome profile and take a screenshot. Otherwise do the checks you can (code, and the page's own content), and report the rest under rule 4. Never pass it silently. Chrome is shared by every agent and terminal: open your own tab, close it when done, never use someone else's. A skill that only coordinates agents has an agent do the looking, then reads that agent's list of what it opened; no list means it was not checked. Work with no page or product code in it (a build log, a board card) still follows rules 1, 4 and 5. The rule covers the claims you make; it does not add a site visit to a run that makes none. Full rule and the incident: "Check the real thing" in `~/CLAUDE.md`.

## What to write

Exactly one sentence, under 30 words, that answers: **what is the state of things right now, and what (if anything) is needed from the user?**

If the user passed an argument (e.g. `/tldr the build failure`), summarize that topic specifically. Otherwise summarize the most recent work or problem in this conversation.

## Rules

- **One sentence. Full stop.** Not two. Not a sentence plus a bullet. If you cannot fit it, you have not found the point yet.
- **Plain English.** No file names, function names, commands, branch names, error text, acronyms, or version numbers. Say "the login page" not `LoginScreen.tsx`. Say "the app's database" not "RDS prod PG16".
- **State, not story.** Where things are now, not how we got here.
- **Say what is needed from the user, if anything.** "...and I need you to say yes before I change it." If nothing is needed, say what happens next.
- **If something is broken or unverified, say so.** Do not smooth it over. "The fix is written but I have not been able to confirm it works" is a valid sentence.
- **No preamble, no headers, no bold, no emoji, no closing offer.** The reply IS the sentence.

## Examples

Good:
- "The password-reset bug is fixed and tested, and I'm waiting for your okay to open the pull request."
- "The app build failed because one setting was in the wrong place; I know the fix but have not applied it yet."
- "I found three places the error could be coming from and have not yet confirmed which one it is."

Bad:
- "I've updated `eas.json` to restore the `build.testflight.env` block and re-ran `expo doctor`..." (jargon, file names)
- "Great question! Here's a quick summary: ..." (preamble)
- Anything with a second sentence.

## After /tldr

Stay in this register for the rest of the turn only. The user can run `/tldr` again any time the conversation gets dense.
