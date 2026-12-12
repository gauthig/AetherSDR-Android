# AetherSDR-Android

Proof of concept: a reduced-feature Android version of AetherSDR focused on FlexRadio.

This is a reduced-feature version of AetherSDR that does voice only. For a fully functional Android SDR for your Flex radio, check out [PocketSDR](https://play.google.com/store/apps/details?id=com.hamshackventures.apps.pocketsdr).

## Thank you, AetherSDR

This project is built on [AetherSDR](https://github.com/aethersdr/AetherSDR), the native amateur radio workstation for FlexRadio by the AetherSDR project and its community. All the hard work on the FlexRadio protocol, audio and display code is theirs, and I'm very grateful for it.

This is an **unofficial derivative**. It is not made, endorsed or supported by the AetherSDR project or by FlexRadio. Please don't report problems with this app to them.

The starting point is an unmodified snapshot of AetherSDR release `v26.12.2` (upstream commit `050aaea37d7e8269951abdb27f19a997c6f3c06b`), imported as the first commit of this repo. Upstream's own README, changelog and project documents are kept in [`docs/upstream/`](docs/upstream/).

## Status

Early proof of concept, not usable yet. Current progress is in [`docs/STATUS.md`](docs/STATUS.md).

First beta (`v0.1.0-beta.1` and following) targets:

- Receive audio and tuning
- Panadapter and waterfall
- SSB voice transmit, with a transmit lockout that is on by default
- Connection on the home LAN and remotely through SmartLink

First device: Samsung Galaxy Z Fold8, with separate layouts for the cover and inner screens. Tablets come later.

Not planned for the first beta: CW, digital modes, DAX and the many other AetherSDR features. Removed features are listed in [`docs/REMOVED_FEATURES.md`](docs/REMOVED_FEATURES.md).

## Safety

This app can key a transmitter. Transmit is locked out by default. The app unkeys if the connection drops, the app goes to the background, another app or a call takes the microphone, or the transmit time-out expires. You are responsible for operating within your license.

## How work is done here

See [`docs/PROCESS.md`](docs/PROCESS.md) for issues, branches, CI, versions and releases.

## License

GPL-3.0, the same as AetherSDR. See [`LICENSE`](LICENSE). Upstream copyright notices are kept, and third-party components and their licenses are listed in [`THIRD_PARTY_LICENSES`](THIRD_PARTY_LICENSES).

FlexRadio, SmartSDR and SmartLink are trademarks of FlexRadio Systems. This project is not affiliated with FlexRadio Systems.
