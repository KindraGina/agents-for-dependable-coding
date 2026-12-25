# Mobile app (KindraApp) rules — full text

Moved here word for word from `~/Sites/CLAUDE.md` on 2026-12-25, so that backend and website
terminals stop loading phone-app rules. `~/Sites/CLAUDE.md` tells every session and agent to read
this file in full before any app build, deploy, build-config edit, package change or library swap.
The short form of most of these rules is also in `~/Sites/KindraApp/CLAUDE.md`.

---

## Mobile App — Not a Server

**This is a mobile app, not a web server.** Do not apply server-side best practices that don't apply to mobile:

- **Never gitignore `.env` or environment config files.** On a server, `.env` has database passwords and API secrets. On a mobile app, `EXPO_PUBLIC_` variables are baked into the client bundle and downloaded by every user — they are public by definition. Gitignoring `.env` breaks EAS builds for zero security benefit.
- **Never change `.env`, `.gitignore`, build config, or environment setup without asking first.** These are infrastructure decisions, not code fixes. Changing them unilaterally can break builds and deployments in ways that are hard to diagnose.
- **EAS builds run on remote servers.** They do NOT read `.env` files. All production environment variables must be in the `eas.json` build profile `env` block. If you add a new `EXPO_PUBLIC_` variable to `.env`, you must also add it to `eas.json`.

### What happened (.env incident, April 2026):
`.env` was added to `.gitignore` based on server-side convention. EAS production builds lost all `EXPO_PUBLIC_` config values (Cloudinary, Stripe, Zendesk, etc.). After login, the app crashed trying to render a profile image with `cloud_name = undefined`. This caused every App Store submission from April 10 onward to be rejected.

## Package Management — Expo Version Compatibility

### ALWAYS use `npx expo install` for Expo packages
- **NEVER** use `yarn add`, `npm install`, or `npx expo install --fix` for any Expo-related package.
- **ALWAYS** use `npx expo install <package>` — this installs the version compatible with the current Expo SDK.
- **Why this matters:** `yarn add` installs the latest version, which may be built for a newer SDK. The package will install without errors but can cause fatal runtime crashes because it expects different React Native internals than what the current SDK provides.

### What happened (expo-image incident, April 2026):
`yarn add expo-image` installed v3.0.11 (built for a newer SDK). At the time the app used SDK 53, which required ~2.4.1. (Corrected 2026-10-05: KindraApp has been on SDK 54 with `expo-image ~3.0.11` since `7476b455`, 2026-07-28 — these numbers are the incident's history, not today's target; `package.json` is the source of truth.) The version mismatch caused a FATAL `IncompatibleClassChangeError` crash on Android — the app died the moment it tried to display any image, affecting every Android user.

### Before every build, run compatibility check:
```bash
npx expo install --check
```
This shows any packages that are incompatible with the current SDK. Fix ALL incompatibilities before building.

## Dependency Health — Check the Foundation Before Building On It

### Rule 1 — Never add a new dependency without a health check
Before adding ANY new package (via `npx expo install` or otherwise), check and report in chat/plan:
- **Last release date** — if no release in ~18 months, it is presumed abandoned. Pick something else or escalate.
- **Maintenance signals** — recent commits, responsive maintainer, open-issue pileup.
- **React Native New Architecture support** — required for anything we add from now on.
- **Prefer, in order:** React Native built-ins → Expo-maintained modules (`expo-*`) → actively maintained community packages. A dead library is never acceptable just because a tutorial or old code uses it.

State the check results explicitly ("last release 3 months ago, New Arch supported") before installing. If the check was not done, the install does not happen.

### Rule 2 — Touching a feature means checking what it stands on
When fixing, rebuilding, or extending ANY feature, identify the third-party libraries its screens/components import and check them against the Legacy Library Refactor list in `docs/TODO.md` and against Rule 1's health criteria. If the feature sits on an unmaintained library:
- **Say so immediately and out loud** — first response, not buried mid-plan: "Heads up: this feature is built on react-native-X, which is unmaintained."
- **Default:** include the library swap in the work, since the feature is being rebuilt anyway.
- **If the swap would blow up scope:** deferring is allowed, but ONLY as an explicit user decision — present it, get a yes/no, and record the deferral in `docs/TODO.md`.
- Silently rebuilding a feature on top of a known-dead library is the same class of failure as shipping untested code.

**Rule 2 addendum — a replaced library takes its DEFAULT behavior with it, at every call site.** A library's behavior is what it does with the props you pass AND what it does on its own: default styles, default props, platform tweaks. A home-grown replacement that forwards the same props faithfully still deletes the second half, and nothing at the call sites will say so because they never asked for it. Before writing any replacement: read the old library's source top to bottom including its stylesheet and `defaultProps`, list every value it applied unasked as a "behavior to preserve" with an explicit keep/change decision for the owner, and compare the affected screens on a device before and after — Jest cannot see a label that moved. The reverse also bites: grep every prop and style key callers still pass and confirm the replacement reads each one — an ignored key fails silently, and a test that inspects the style object instead of the render keeps "passing" over it (KindraApp PR #472, 2026-11-23: Theme Inspiration's bullet styles). **Incident (KindraApp, July–Oct 2026, commit `8931025c` / PR #435):** `react-native-button` was swapped for `src/Components/Button/Button.tsx` with the prop contract matched exactly, but the library's built-in `fontSize: 17`, `fontWeight: '500'`, `textAlign: 'center'` had no counterpart in the replacement. Every text-only button in the app quietly changed; three months later "Forgot Password?" was mis-diagnosed as a prop bug and the fix PR moved zero pixels. The July plan had traced the defaults for a sibling library in the same batch and skipped them for this one.

### Rule 3 — No suppressions. The exclude list stays empty.
The `expo.doctor.reactNativeDirectoryCheck.exclude` list in `package.json` stays EMPTY (owner decision 2026-07-14, PR #342 — "stop all suppression"), and the same applies to lint ignores or any other warning-suppression mechanism for dependency-health signals. Any exception requires (a) the user's explicit approval of that specific single-package suppression, given in response to a plainly-worded ask — "this hides the Unmaintained warning for X permanently; approve?" — never bundled with other changes, and (b) a corresponding entry in `docs/TODO.md` naming why the flag is wrong or accepted and what the plan is. A suppression without a tracked plan is deleting the smoke alarm instead of putting out the fire. Additionally: any suppression ask justified by "it's an upstream/third-party bug" MUST arrive with proof the bug reproduces in a guaranteed-clean environment (fresh worktree, dependencies installed from scratch — pasted output, not a summary). Reproductions that all ran inside one installed environment are one piece of evidence, not several. (Sept 2026 ESLint incident: four "independent confirmations" of an unfixable upstream crash all shared the same corrupted `node_modules`; a clean reinstall fixed it, and three of the four workarounds offered would have permanently hidden code from linting.)

### Why this exists (April 2026, snap-carousel incident):
During the April 2026 Expo upgrade, roughly a week was spent rebuilding the swiping between theme responses in the profile pop-up (`ProfileCollagePopUp.js`) — on top of `react-native-snap-carousel`, a dependency dating to 2017 whose import there dates to 2022, and which was already abandoned. Across that entire week, no session ever mentioned the library was dead. Meanwhile, commit `831a7bfc` ("suppress doctor noise for legacy libs") had silenced the expo-doctor warnings for 15 legacy packages during a build-pipeline firefight. That commit did document the debt (it created docs/TODO.md's "Legacy Library Refactor" section in the same change), but the decision to keep carrying 15 abandoned libraries was never surfaced for explicit user approval — and once suppressed, no tool ever mentioned them again. The rebuild work now has to be partially redone when the library is replaced. The moment the feature was being rebuilt was the cheapest possible moment to swap the library — and it was missed because nothing required anyone to look down.

### Why this exists, part 2 (March–April 2026, video-player incident):
Worse than the carousel: ~3 weeks (builds 80–123, per `docs/plans/2026-04-03-build-chart.md`) were spent debugging black-screen video playback caused by `react-native-video-player` (a dependency since 2017) silently ignoring its own renamed `video={{` → `source={{` prop in v0.16 — the signature failure mode of an unmaintained wrapper. The plan doc wrote "deprecated prop" at least five times across those weeks, but every session treated it as "fix the prop at 11 call sites" and no one ever escalated to "the library itself is dead — should we still be on it?" A 13-file workaround (`disableAudioSessionManagement`) was then bolted onto the dying wrapper; all of it was redone three months later when the library was finally replaced (PR #340). Lesson: when a bug's ROOT CAUSE is a library behaving like abandonware (silent API changes, no errors, no docs), that is Rule 2's trigger — question the dependency, not just the symptom.

### Inheritance:
Applies to the main session, all subagents, pipeline agents (plan-creator must include the dependency check in plans; plan reviewers must reject plans that build on TODO-listed libraries without an explicit deferral decision), and Ralph stories.

---

## Deployment

### NEVER DEPLOY FROM AN UN-MERGED FEATURE BRANCH

**Non-negotiable.** Before invoking ANY deploy command (`yarn build:*`, `eas-cli build`, GHA trigger), the feature branch MUST be merged into the deploy branch (`testflight` for staging, `master` for production). Then `git checkout <deploy-branch>`, `git pull`, and deploy from there.

Why this rule exists (May 16, 2026): EAS build `33966b53` was shipped to TestFlight directly from a feature branch without merging back to `testflight`. The build worked (EAS builds from working tree), but `testflight` was left out of sync — the next person to deploy from it would have shipped a regressed build. **The PR+merge is not "one more step" — it is the deploy.**

Branch-deploy divergence IS broken state, even if the binary works — the next person to deploy will ship the wrong thing. Re-read "THERE IS NEVER ANY PRESSURE" before any deploy.

The correct sequence, every time, with no exceptions:
1. Commit all changes on the feature branch.
2. Push the feature branch to origin.
3. Run the Pre-Flight Merge Check (below) against the deploy target.
4. Open a PR from feature → deploy branch.
5. Merge the PR.
6. `git checkout <deploy-branch>`, `git pull`.
7. THEN run `yarn build:testflight` or `yarn build:production`.

If the merge has conflicts or the PR is blocked, the deploy is also blocked. Do not invent a workaround by building from the feature branch directly.

---

### EAS Build & Deploy — HOW IT WORKS

#### TL;DR — use the yarn scripts

Two one-line commands, defined in `package.json` since 2026-05-16. **These are the canonical way to build. Do not paste the raw EAS commands into a terminal — zsh line-wrap can drop flags (e.g. `--auto-submit`).**

```bash
yarn build:testflight    # dev bundle → TestFlight (life.kinlia.dev → ASC 6748651413)
yarn build:production    # prod bundle → App Store (life.kindra.Kindra → ASC 1292021975)
```

Each script wraps three steps that MUST happen together:
1. `EAS_BUILD_PROFILE=<profile> npx expo prebuild --clean` — regenerates `ios/` so the native dir's bundle ID matches `app.config.ts` (otherwise EAS uses the stale value from the last build's profile, since EAS reads bundle ID from `ios/<App>/Info.plist` when the dir exists).
2. `EAS_BUILD_PROFILE=<profile> npx eas-cli build --platform ios --profile <profile> --non-interactive --no-wait --auto-submit` — uploads, builds in EAS cloud (~10–20 min), auto-submits to the correct ASC app on completion.
3. The env var must be set for BOTH commands so `devMode` resolves correctly in `app.config.ts`. The yarn scripts handle this.

#### TestFlight build (staging — dev bundle)

`yarn build:testflight`

- **Profile semantics (since 2026-05-16):** TestFlight is the staging channel for the dev app, **not** a pre-release of production. Different bundle, different ASC entry. `devMode = true`.
- **Project:** `@kiniliaapp/kinliadev` (dev)
- **Bundle ID:** `life.kinlia.dev`
- **ASC App ID:** `6748651413` (dev/staging TestFlight)
- **Credentials:** Distribution cert `F5D51AB76A35B61C24CBCCF4E072529` (shared), provisioning profile `GWDS4A6QGA` (kinliadev-scoped)

Note: from 2026-04-18 to 2026-05-16, testflight was bundled with production (`devMode = false`, used production bundle/project). This was reverted because TestFlight should be testable as the dev app, not as the production app pre-release.

#### Production build (App Store — production bundle)

`yarn build:production`

- **Project:** `@kiniliaapp/kinlia` (production)
- **Bundle ID:** `life.kindra.Kindra`
- **ASC App ID:** `1292021975` (production Kinlia App Store entry)
- **Credentials:** Distribution cert `F5D51AB76A35B61C24CBCCF4E072529` (shared), provisioning profile `HFR7AS66D2` (kinlia-scoped)
- Version is set in `app.config.ts` → `version` field
- Build number auto-increments via `appVersionSource: "remote"` in `eas.json`

#### Android — no yarn script yet

Only iOS scripts exist in `package.json` as of 2026-05-16. For Android production:

```bash
EAS_BUILD_PROFILE=production npx eas-cli build --platform android --profile production --non-interactive --no-wait
```

- **Package:** `life.kindra`
- **Build type:** AAB (app-bundle) for Play Store
- Must use the correct Play Store upload keystore (not the EAS dev keystore)
- No auto-submit configured for Android — Play Store upload is manual

#### GitHub Actions workflow — manual-dispatch only since 2026-05-20

The `TestFlightDeploy.yaml` workflow is configured to trigger ONLY on `workflow_dispatch` (manual). Merging to `testflight` does NOT fire an EAS build. This is intentional — see incident below.

To run the cloud build manually: `gh workflow run "TestFlight Deploy" --ref testflight` or use the Actions tab. To run locally (canonical path): `yarn build:testflight`.

⚠️ **Do NOT re-enable `on: push: branches: [testflight]` without reading this.** On 2026-05-20, push-trigger + local build ran in parallel for the same commit — two EAS credits burned. Manual-dispatch eliminates this. Also: the workflow doesn't set `EAS_BUILD_PROFILE` before `eas build` (2026-04-22 issue), so even with push-trigger it would fail with a project-ID mismatch. Fix that too before re-enabling.

#### Key Configuration Files
- `app.config.ts` — `devMode = (EAS_BUILD_PROFILE !== 'production')`. Controls bundle ID, slug, project ID. **TestFlight uses devMode=true (dev bundle).**
- `eas.json` — Build profiles and submit profiles. Submit `ascAppId`: `1292021975` for production, `6748651413` for testflight.
- `package.json` — `build:testflight` and `build:production` scripts.

#### Important Notes
- **EAS builds from the working directory**, not just committed code. Always `git stash` uncommitted changes before building if you only want committed code.
- `appVersionSource: "remote"` means build numbers auto-increment on EAS servers. The `buildNumber`/`versionCode` in `app.config.ts` is ignored for actual builds.
- Two EAS projects exist: `kinliadev` (dev, project ID `d6399725...`) and `kinlia` (production, project ID `b45916c5...`). The `devMode` flag in `app.config.ts` switches between them.
- **Never paste the raw `eas-cli build` command into a terminal manually.** zsh line-wrap can drop `--auto-submit` (the line-break gets interpreted as a separate command), and then you have to run submit by hand. The yarn scripts pass the whole command as a single string from `package.json` and avoid this.

#### EAS Secrets are Scoped to a Project — Always Force the Right Project When Inspecting

**The rule:** EAS environment variables (Secrets) are scoped to a specific EAS project. The Kindra app has TWO EAS projects (`@kiniliaapp/kinliadev` for dev/testflight, `@kiniliaapp/kinlia` for production). A secret stored on the wrong project is **invisible** to the build. When inspecting or creating production secrets, ALWAYS prefix the command with `EAS_BUILD_PROFILE=production` so the CLI resolves the correct project.

**Why (April 28, 2026 incident):** Two production builds (iOS `3240a10b...`, Android `a7f101ea...`) failed at the Sentry source-map upload step with `Auth token is required for this request`. The `SENTRY_AUTH_TOKEN` had been created on `kinliadev` (where dev/testflight builds saw it) but not on `kinlia` (the production project). A pre-flight auditor was supposed to catch this but ran `eas env:list` without forcing the profile, so it resolved to the dev project and reported the token as "Present". Two build credits were burned at 100%+ usage (overage charges).

**How to apply:**
- To inspect production secrets: `EAS_BUILD_PROFILE=production npx eas-cli env:list --environment production`. Confirm the resolved project slug/ID matches `@kiniliaapp/kinlia` / `b45916c5...` before trusting the result.
- To create a production secret: `EAS_BUILD_PROFILE=production npx eas-cli env:create --name <NAME> --type secret --environment production --value <value>`.
- When verifying a token, do a live API ping (e.g., `curl -H "Authorization: Bearer $TOKEN" https://sentry.io/api/0/`) — "Present" is not the same as "valid".

#### Apple Pay / Capability Changes Require Provisioning Profile Regeneration

**The rule:** Whenever you add, remove, or rename a Bundle ID capability or its associated identifiers (Apple Pay Merchant IDs, Push environment, App Groups, associated domains, iCloud containers, etc.) — whether the change is in `app.config.ts` Expo plugin blocks, in the entitlements file, or in the Apple Developer Portal — the EAS-cached provisioning profile becomes stale. You MUST regenerate the profile via `EAS_BUILD_PROFILE=<profile> npx eas-cli credentials -p ios` → "Set up a new provisioning profile" before the next build. Otherwise the build will fail at Xcode's `GatherProvisioningInputs` step with `Provisioning profile "..." doesn't include the <X> capability` or `doesn't match the entitlements file's value for the <Y> entitlement`.

**Why (May 1, 2026 incident, build `88a27522...`):** Changing `merchantIdentifier` from `merchant.kinlia` to `merchant.com.Kinlia` made the EAS-cached provisioning profile stale (created before Apple Pay was enabled on that Bundle ID). Build failed at code-signing. Cost: 1 build credit. No pre-flight auditor catches this yet — see `~/.claude/skills/build-app/patterns.md` FASTLANE-004.

**How to apply:**
- Before any build that follows a change to `app.config.ts` Expo plugin blocks (Stripe, Branch, expo-notifications, expo-apple-authentication, etc.) or to entitlements: ask "did this change the requested capabilities or any named identifier?" If yes, ASK FIRST — do not auto-build.
- Two valid responses: (A) update Apple Developer Portal (enable the capability, associate the Merchant ID / App Group / etc.), then `eas-cli credentials` regenerate the profile; OR (B) conditionalize the change so dev/testflight builds skip the capability they cannot satisfy (flag the resulting coverage gap).
- For Apple Pay specifically: the Merchant ID name MUST match exactly across `app.config.ts`, the entitlements file, the Apple Developer Portal Merchant IDs list, and the Bundle ID's Apple Pay capability associations. `merchant.com.Kinlia` and `merchant.kinlia` are not the same.

#### Native dirs are gitignored — always prebuild after `app.config.ts` edits

**The rule:** `android/` and `ios/` are fully gitignored in this repo (zero tracked files under either). When `app.config.ts` is edited — especially `version`, `ios.bundleIdentifier`, `android.package`, or any Expo plugin block — the local native dirs do NOT update automatically. EAS uploads the working tree as-is and uses the LOCAL `android/app/build.gradle` `versionName` and `ios/<App>/Info.plist` `CFBundleShortVersionString`, NOT the values declared in `app.config.ts`. After every `app.config.ts` edit that touches one of those fields, run `npx expo prebuild --clean` to regenerate the native dirs from `app.config.ts` BEFORE building.

**Why (May 2, 2026 incident, Android build `5678bffe...`):** `app.config.ts` version was bumped to `1.80.11` but no one ran `expo prebuild`. The Android build stamped the AAB with the old `versionName "1.80.06"` from `android/app/build.gradle`. Cost: 1 EAS credit, could not upload to Play Console. EAS's warning about ignoring `android.package` applies to `version`/`versionName` the same way.

**How to apply:**
- After any `app.config.ts` edit, before building: run `npx expo prebuild --clean` from repo root. The `--clean` flag is required — without it, prebuild merges instead of regenerating, and stale values can still survive.
- Hand-editing `android/app/build.gradle` or `ios/<App>/Info.plist` as a workaround is fragile because (a) `git status` shows clean (the dirs are gitignored, so auditors cannot see the drift) and (b) any future `expo prebuild` run wipes the hand-edit. Treat hand-edits as time-sensitive emergencies only, and note them in the commit message so they are not forgotten.
- The `build-prereq-auditor` should compare `app.config.ts` `version` against `android/app/build.gradle` `versionName` (Android builds) or `ios/<App>/Info.plist` `CFBundleShortVersionString` (iOS builds), scoped per-platform — see `~/.claude/skills/build-app/patterns.md` VERSION-001 for the full auditor spec.

#### `.easignore` REPLACES `.gitignore` for EAS uploads — "gitignored" does NOT mean "not shipped"

**The rule:** When a `.easignore` exists at repo root (it does, in KindraApp), EAS uses it *instead of* `.gitignore` to build the upload archive — replacement, not addition. So a gitignored secret file (e.g. `.env.sentry-build-plugin`) is still uploaded to the remote EAS builder unless `.easignore` also excludes it. For secret-bearing files, **absent-from-disk is the safe state at build time**; secrets belong in EAS environment variables, not on disk.

**Why (Aug 5, 2026, build `a0a56da9...`):** Verified during the post-mortem for iOS testflight build 172 — `.gitignore` was found to have zero influence on the archive contents because `.easignore` supersedes it. No incident yet; documented before one happens.

**How to apply:** Before any build, confirm no secret file is sitting on disk; if a file must exist locally but never upload, add it to `.easignore` explicitly and verify — adding it to `.gitignore` accomplishes nothing. See `~/.claude/skills/build-app/patterns.md` DECISION-009 and DECISION-006.

#### More than one KindraApp checkout exists — verify the directory before every fix

**The rule:** KindraApp has at least two working copies: `~/Sites/KindraApp` (day-to-day, feature branches) and `~/Sites/kindraapp-tf-build` (the testflight build worktree, on `testflight`). Any dependency install, config edit, or pre-flight remediation must `cd` to the ABSOLUTE path of the checkout that will actually be built, print `pwd` + `git rev-parse --abbrev-ref HEAD`, and re-run the failing check in that same directory to prove the fix landed.

**Why (Aug 25, 2026, builds `91651c8e` iOS 176 / `cf885a62` Android vc19):** an expo-doctor version-drift fix was run in `~/Sites/KindraApp` while the build uploaded from `~/Sites/kindraapp-tf-build`. `npx expo install` reported success against the wrong tree; the build tree was still drifted. Caught pre-flight, no credit lost. Agent bash calls reset cwd between invocations, so cwd drift is the default, not the exception.

**How to apply:** Never trust a "fix applied" or an auditor PASS that does not name the absolute path it ran in. See `~/.claude/skills/build-app/patterns.md` SKILL-006, DOCTOR-006, DOCTOR-007.

#### A missing config block is not proof it was never wanted — read the file's history

**The rule:** Before concluding that an absent config key (`eas.json` env block, a plugin entry, a script) is a deliberate omission, run `git log -S'<key>' -- <file>` or `git log -p --follow -- <file>`. If the key once existed and disappeared inside a revert, a merge-reapply, or a commit about something else, that is accidental LOSS, not design — say so and cite the removing SHA.

**Why (Aug 25, 2026):** the `build.testflight.env` block added at `bc137882` (2026-05-01) was silently dropped by the `d94e42df` revert/reapply (2026-05-15) and fully removed at `a55116fb` (2026-08-05). A July post-mortem had recorded the absence as an intentional design decision because builds still worked — they work only because git-tracked `.env` rides along in the EAS archive. "It works" never establishes "it was designed this way."

**How to apply:** `eas.json` is ASK-FIRST — report the loss and propose restoration; do not auto-edit. See `~/.claude/skills/build-app/patterns.md` META-006 and `KindraApp/docs/plans/2026-08-25-restore-testflight-env-block.md`.

**Status update (Sept 18, 2026) — this specific block is RESTORED; the rule stands:** `1f25cafb` (PR #409, 2026-08-27) put all 5 `EXPO_PUBLIC_*` vars back into `build.testflight.env`, verified at build commit `8f188d09` via `git show 8f188d09:eas.json`. Do not re-report it as lost, and treat the restoration plan doc as closed.

#### A documented config claim expires — re-verify before restating it

**The rule:** Before restating any "still missing / still broken / still unresolved" config claim from CLAUDE.md, a patterns.md entry, or a prior post-mortem, re-run the one command that proves it at the current commit and cite the output. An inherited claim is a hypothesis, not evidence — the same standard as Plan Verification Rule 1.

**Why (Sept 18, 2026):** the note above sat stale for three weeks, and a build post-mortem (patterns.md DECISION-014, 2026-09-16) copied "the testflight env block is still unrestored" forward from an earlier entry without running `git show <commit>:eas.json`. It had been restored since Aug 27. Documentation that repeats itself unchecked propagates errors faster than chat does, because the next reader treats it as settled.

**How to apply:** when you cannot re-verify, write "not re-verified this run" instead of asserting continuity; when you do correct a stale claim, append a dated correction rather than rewriting history. See `~/.claude/skills/build-app/patterns.md` META-010.
