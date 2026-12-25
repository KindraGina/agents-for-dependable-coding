# Waiting lessons for kinlia-web — not yet in its CLAUDE.md; offered on the next kinlia-web run.

### 2026-12-24 — from a kinlia-web run — When a form saves by itself, a half-typed answer can already be stored and public, so refusing the finished answer must also undo the stored half.
- **Why it is waiting:** the run's branch (`feat/event-visibility-section`) did not contain the section this extends; `origin/staging` did (`844bc915`). Apply it only on a branch that has the section. Never create a second copy of the section. `settledLinksRef` is that branch's code: check it is in `EventManagePage.tsx` on the branch you apply to.
- **Destination:** kinlia-web `CLAUDE.md`, section "Organizer forms save by themselves — a save's reply can arrive after every typing pause", appended after its last line (the one beginning "Why (2026-12-24, PR #342)").
- **Final text (Claude's wording, from the evaluation):**
  > The timer also stores half-typed text, which may already be public. If a box refuses a value, do not just leave its key out of
  > the save: send the box's last settled value (what was loaded, or what was usable when the host left the box; empty as soon as
  > the box is emptied), as `settledLinksRef` does in `EventManagePage.tsx`. Test it: type a usable start, wait past the timer,
  > finish it into something refused, and expect the next save to undo it.
  > Why (2026-12-24, event visibility section): "jane", a pause, then "jane rivera" would have left a stranger's Instagram linked; 2,096 green tests missed it.
- **Proposal:** `/Users/ginalevy/Sites/kinlia-web-worktrees/feat/event-visibility-section/docs/plans/2026-12-23-event-visibility-section-lessons.md` (evaluation: same folder, `2026-12-23-event-visibility-section-lessons-evaluation.md`)
