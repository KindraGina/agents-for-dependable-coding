# Why these rules exist: the full stories

Moved here word for word from `~/Sites/CLAUDE.md` on 2026-12-25 so that file stays small. Each block is text that stood under or inside a rule; the rule itself, with a short reason, is still in `~/Sites/CLAUDE.md`.

**Why (2026-10-01, KindraApp PR #435, "Forgot Password?" off-center):** the label had been centered until the 2026-07-13 library swap (`8931025c`) replaced `react-native-button` with a hand-written component that dropped the library's default `textAlign: 'center'`, `fontSize: 17`, `fontWeight: '500'`. One `git log` on the file would have found that in a minute. The plan instead reasoned from the current code alone, invented a prop-contract story that fit the symptom, and shipped a wrapper that moved zero pixels — and never asked the real question, which was that fourteen other screens had changed the same day. Tracing the origin is what turns one symptom into the actual defect.

---

**Why (2026-10-07, kinlia-web Leaders & hosts card):** the session told the owner "your screenshot caught the page before the data loaded" with no evidence, AND had already coded, committed, pushed and opened PR #214 on that guess before she pushed back. The real cause (leaders load only on page mount) took three minutes once she did. Full procedure: `~/.claude/skills/evidence/SKILL.md`.

---

**Why this is a written rule and not an automatic check (2026-12-24):** a script used to scan every message for wording such as "why is" or "missing" and hold code edits until the owner answered. It stalled three builds and questioned her about pasted reports and ordinary questions. Gina, 2026-12-24: "Please remove this bug checker. it is just wasting time and causing false alarms." Do not rebuild it.

---

Why (2026-10-10, kindra prospect-show-drop-app-accesses run): two auditors mounted a deliberately broken file with `$T:ro`, Docker mounted it at the wrong path, and both "broken" runs silently tested the unbroken file; the same trap mangled branch names in a plain `git` command.

---

Why (2026-11-28, kindra event-reminders and clear-purchase-errors cascades): a verification auditor's one-line mutant runner (a shell function with `rm -rf` of scratch copies) and an implementer's Python-heredoc append to a plan both stopped the cascade with "could not be checked" / "can't rule out a dangerous removal." Both were harmless, and each cost Gina a manual approval mid-run.

---

From the rule beginning '- **"Does it exist?" is a fact to check, not a judgment.**': (2026-11-19, kindra partial refunds: two refund cutoffs took about seven review rounds; one count showed zero such payments ever, and a "not built today" deferral was false.)

---

From the rule beginning '- **"Does it exist?" is a fact to check, not a judgment.**': (2026-11-28, kindra event time zones: a reviewer took the scraper's UTC-time reader as proof that UTC pages exist; the guard built for them mislabelled real Denver, Arizona and Hawaii imports, the owner knew of no such page, and removing it cost a full review cycle.)

---

From the rule beginning '- **"Does it exist?" is a fact to check, not a judgment.**': (2026-12-10, kinlia-web ticket checkout errors: a plan said kindra sends three membership refusals to the ticket page; the code existed, but only behind a `subscribe_memberships: true` request flag no website or app request sends. Seven finalize rounds and an owner decision rested on it before plan review checked the flag.)

---

From the rule beginning '- If it never worked, say "never worked"': (2026-11-23, kindra refund emails: passing the updated order put a bcrypt hash into the field two emails print as "Payment ID", for buyers and for leaders; it took two plan-review rounds to find both)

---

From the rule beginning '- If it never worked, say "never worked"': (2026-11-16, kindra manual-event Branch link: the plan revived a never-run `generate_from_url/1` call that mints a link the app cannot route and the website cannot open; three finalize rounds passed it, plan review caught it.)
