# Status

Last updated: 2026-12-12

## Done
- Phase 0 discovery (report: https://claude.ai/artifact/Uv8cHttHn3DqNa1fLj7gWS). Approach: Qt 6.12 for Android with a new Qt Quick UI over the reused C++ core.
- Imported AetherSDR v26.12.2 (050aaea37d7e8269951abdb27f19a997c6f3c06b) as the first commit.
- Upstream governance moved to `docs/upstream/`. Our CLAUDE.md, README, PROCESS, preflight script added.
- Android SDK installed under `C:\dev\AetherSDR-Android-build\android-sdk` (platform 37.0, build-tools 37.0.0, NDK 30.0.16248370, emulator, Android 17 x86_64 16 KB page image).

## In progress (M0 Foundations)
- Qt 6.12 install (Garrett, through the Qt installer).
- Public GitHub repo creation and first push.

## Next
- Reboot for Windows Hypervisor Platform, then create Z Fold8 cover and inner emulator profiles from `adb` readings.
- File M0 to M5 milestones and issues, set branch protection.
- CI skeleton, mock FlexRadio v1, gitleaks in CI.
- SmartLink: test whether FlexRadio's sign-in works in a browser tab (option A) before building the fallback.

## Open questions
- Exact Z Fold8 screen sizes and density (need the phone on USB with debugging on).
