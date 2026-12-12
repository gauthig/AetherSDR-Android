# AetherSDR-Android: rules for Claude

Proof of concept: a reduced-feature Android app derived from AetherSDR v26.12.2, FlexRadio only, voice only. Owner: Garrett (WB0Z), FLEX-8600, Samsung Galaxy Z Fold8 (not Ultra), Android 17.

Upstream's AGENTS.md, CONSTITUTION.md and skills are in `docs/upstream/` for reference only. They do not govern this project.

## Start of every session
1. Run `scripts/preflight.ps1`. Also run it before branch switches, merges, rebases and large edits. If it reports a problem, or sync can't be confirmed, stop and ask Garrett to check the OneDrive icon or pause syncing.
2. Read `docs/STATUS.md` (done, in progress, next, open questions). Keep it current.

## Transmit safety (hard rule)
- Never cause the radio to transmit: no MOX, PTT, VOX, TUNE, ATU tune, CW, CWX or digital TX. This includes commands like `xmit 1` and `transmit tune`.
- Automated tests run only against the mock FlexRadio, never the real radio.
- Ask before connecting to the real radio, even for receive only.
- The app's TX lockout is on by default, re-arms on every app start, and only Garrett turns it off (typing his callsign).
- The app must unkey on connection loss, going to the background, losing the mic (call or other app), any fold/unfold/rotation/window change, and TX time-out.
- TX tests are written as numbered steps with expected results and what to record. Garrett runs them.
- PRs that change TX behavior need Garrett's approval to merge.

## OneDrive
- The repo stays in OneDrive. Build output, Gradle/CMake caches, SDKs, emulator images and git worktrees go under `C:\dev\AetherSDR-Android-build\` (android-sdk, Qt, gradle, avd, build, worktrees, logs).
- Never delete a `.git` lock file while a git process runs. Don't stop or reconfigure OneDrive without asking.

## Secrets and privacy
- Never commit or log passwords, tokens, keystores, signing properties, radio serial numbers, IP addresses or SmartLink details.
- SmartLink: try the browser sign-in first; fallback is a form that sends the password once, never stored. Tokens live only in the Android Keystore. TLS certificate checks stay on.
- Never ask Garrett to paste a password or token into chat. Use `gh auth status` and tell him what to run.

## Scope and size
- Keep only Flex LAN/SmartLink, RX audio, tuning, panadapter/waterfall and SSB voice TX. Remove other backends and desktop features so they don't compile in.
- Ask Garrett before removing any user-visible feature. Record each removal in `docs/REMOVED_FEATURES.md` (reason, how to restore). No large commented-out blocks.
- Track APK size in every PR and release.
- If a feature makes "voice only" in the README untrue, tell Garrett.

## Process
- Follow `docs/PROCESS.md`: one issue, one branch, one PR ("Closes #n"), no direct commits to main.
- Each PR updates docs, tests and `CHANGELOG.md`. Test plans live in `docs/testing/`.
- Merge your own PR only when checks pass and it doesn't remove a feature, change TX behavior or touch signing.
- After every PR: review for lessons (build quirks, protocol behavior, mistakes) and update memory and this file if needed, briefly. No secrets.
- At natural breakpoints (after a merged PR), update `docs/STATUS.md` and tell Garrett it's a good time to `/compact`.

## Writing
- No "Co-Authored-By: Claude" or any Claude attribution in commits, PRs or releases.
- Write plainly, as Garrett would. No em dashes.
- Ask short, plain questions whenever something is unclear, and say clearly what Garrett should do next.

## Toolchain
- Qt 6.12 for Android (arm64-v8a phone, x86_64 emulator) with a new Qt Quick UI over the reused C++ core.
- Android SDK at `C:\dev\AetherSDR-Android-build\android-sdk`: platform android-37.0, build-tools 37.0.0, NDK 30.0.16248370, emulator, image `system-images;android-37.0;google_apis_ps16k;x86_64`.
- JDK 21: `C:\Program Files\Android\openjdk\jdk-21.0.8` (set JAVA_HOME per build; not on PATH).
- The emulator can't receive LAN discovery broadcasts. Point it at the mock radio on the host as 10.0.2.2.
