# Process

How work gets planned, built, tested and released in AetherSDR-Android.

## Issues and milestones

- Every piece of work has a GitHub issue, labeled `bug`, `enhancement` or `task`, under a milestone.
- Extra labels: `tx` (touches transmit behavior), `removal` (removes code or a feature), `signing`, `needs-device` (needs the real phone), `needs-radio` (needs the real radio, ask first), `high-priority`.
- Milestones:
  - **M0 Foundations**: repo, toolchain, CI, mock FlexRadio.
  - **M1 LAN receive**: Flex-only core building for Android, connect on the LAN, RX audio, tuning, cover layout.
  - **M2 Panadapter and waterfall**: renderer, touch tuning, inner layout, fold switching.
  - **M3 SmartLink**: sign-in, Keystore tokens, Opus audio, cellular test.
  - **M4 SSB transmit**: TX lockout, hold to talk, all unkey triggers, TX test plan.
  - **M5 Proof-of-concept wrap**: device results, fixes, size review.
- Features outside the first beta (CW, digital modes, DAX, multiple slices and so on) are filed as `enhancement` issues under a `Later` milestone.

## Branches and pull requests

- `main` is protected. After the initial import, nothing is committed to `main` directly.
- One branch and one PR per issue. Branch name: `<type>/<issue>-<short-name>`, for example `task/3-mock-radio`.
- PR body includes `Closes #n`, what changed, how it was tested (with results), the APK size change, and any removals recorded in `docs/REMOVED_FEATURES.md`.
- Each PR updates `CHANGELOG.md` (under "Unreleased"), affected docs, `docs/STATUS.md` and tests.
- Run `scripts/preflight.ps1` before switching branches, merging or rebasing.
- Parallel work uses git worktrees under `C:\dev\AetherSDR-Android-build\worktrees\`. Two tasks never edit the same files.

## Merging

Claude may merge its own PR when all required checks pass and the PR does **not**:
- remove a feature or user-visible behavior,
- change transmit behavior (anything labeled `tx`),
- touch signing or release keys.

Those need Garrett's approval. Merges are squash merges.

## CI (GitHub Actions, every PR and push to main)

Required checks:
1. **Build**: Android APK (arm64-v8a and x86_64) with Qt 6.12 for Android, plus the desktop/host build of the core library for tests.
2. **Unit tests**: core library tests (ctest).
3. **Mock radio tests**: the app core against the mock FlexRadio, including the TX watchdog test that fails if anything keys without a test-simulated operator action.
4. **Lint**: clang-format check on changed C++ files, qmllint on QML, Android lint.
5. **Secret scan**: gitleaks on the PR diff and full history.
6. **APK size report**: posts the APK size and change versus `main` as a PR comment and job summary.

Secrets used by CI (release signing) are stored as GitHub Actions secrets that Garrett sets up. They are only available to release jobs on tags, never to PR builds.

## Versions

- Semantic versions starting at `v0.1.0-beta.1`. Each later beta increments the beta number (`-beta.2`, `-beta.3`).
- Minor versions add features, patch versions fix bugs. The first stable release is `v1.0.0`.

## Releases

- **Beta**: cut when a milestone's issues are all closed, or after 8 merged PRs since the last release, whichever comes first. Marked as pre-release.
- **Stable**: when the milestone is complete, CI is green, no `high-priority` bugs are open, and Garrett's device and TX test results are recorded in `docs/testing/`.
- Claude runs the release: tag, signed APK, SHA-256 checksum file, and release notes that list every PR and issue since the last release, plus the APK size.
- The signing keystore never enters the repo. Garrett keeps the keystore and its backup; CI gets it through GitHub secrets.

## After every PR

A short follow-up review of the work for lessons worth keeping (build quirks, decisions, protocol behavior, mistakes to avoid). Update memory and `CLAUDE.md` only if needed, keeping both short. No secrets. Report what was added, or that nothing was needed.

## Testing

Test plans live in `docs/testing/`, split into:
- `automated.md`: unit and mock radio tests (Claude runs, CI runs).
- `emulator.md`: emulator tests (Claude runs).
- `device-receive.md`: real phone with the real radio, receive only (ask Garrett first).
- `tx.md`: transmit tests (Garrett runs, dummy load where possible).

Every feature PR adds or updates tests and records the results.
