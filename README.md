# JellyFit

> JellyFit is a mobile-first Flutter music player that caches music from Jellyfin and chooses tracks whose BPM match the user's walking or running speed.

## Overview & Target Audience

Jellyfin provides a Jellyfin media server and a music library, but its available players can be complex or poorly suited to small mobile screens. JellyFit targets walkers and runners who want a simple way to keep playback at a comfortable rhythm while traveling on foot.

JellyFit compares the user's rolling steps-per-minute (SPM/PPM) cadence with BPM metadata from cached tracks. It favors closer matches when playback starts, a track ends, or the user presses Next, while keeping local playback available without network access.

## Key Features & User Stories

The canonical requirements are defined in [docs/user-stories.md](docs/user-stories.md).

- **US.1 - Jellyfin and cache configuration:** Configure the server, API key, user ID, music library, cache folder, cache limit, and Wi-Fi-only synchronization.
- **US.2 - Offline cache synchronization:** Download library tracks and BPM metadata, browse cached tracks offline, and evict the oldest-downloaded tracks first.
- **US.3 - Cadence tracking:** Collect supported Android step-counter samples and calculate a rolling cadence for track selection.
- **US.4 - Cadence-based selection:** Match cached-track BPM to the latest valid cadence with deterministic, testable rules.
- **US.5 - Quick start:** Start playback from a clear, accessible action, beginning with a cadence-compatible cached track.
- **US.6 - Now Playing controls:** Show track details and provide play/pause, previous, Next, and seek controls.

US.7-US.9 remain optional: album artwork caching, artwork in Now Playing, and a home-screen widget.

The rough mobile layout is based on [docs/frame-layout.png](docs/frame-layout.png), adapted for small screens and accessibility rather than copied pixel-for-pixel.

## Existing Solutions & Positioning

- **BeatSteps** is centered on exercise, but requires the user to adapt to a fixed or externally chosen BPM; it does not make the music selection adapt to the user's cadence.
- **BuddyBeat** adapts playback speed instead of selecting a track from a BPM-aware library.
- General music and fitness apps rarely combine Jellyfin playback with offline caching and cadence-based track selection. Many that offer cadence features alter the music rather than choosing a better next track.

JellyFit's distinct approach is to keep the original audio unchanged and select the closest matching track already available in the user's Jellyfin cache. It is designed for offline playback and a minimalist moving-use experience.

## Architecture & Technical Choices

JellyFit follows feature-oriented organization:

- `lib/app/` — app setup, shell navigation, and app-wide providers.
- `lib/core/domain/` — shared immutable domain models such as `Song`.
- `lib/features/` — feature presentation and feature-owned data/use-case boundaries.
- `lib/l10n/` — English and French ARB localization resources.
- `test/` — navigation, widget, localization, and future behavior tests.

Riverpod owns app-wide state and dependency injection. Flutter's generated ARB localization provides English and French interfaces. Presentation, cadence/BPM matching, Jellyfin access, cache persistence, sensors, and playback remain separate responsibilities.

Planned implementation infrastructure follows the project guidance in [.github/instructions/flutter-development.instructions.md](.github/instructions/flutter-development.instructions.md):

- Riverpod for state and composition.
- Drift/SQLite for catalogue metadata and cache indices, with audio stored as files.
- `shared_preferences` for ordinary preferences and secure storage for Jellyfin credentials.
- Dio behind a typed Jellyfin data boundary.
- `just_audio` with `audio_service` for playback and background controls.
- Android step-counter data behind a sensor interface.
- Workmanager for best-effort cache synchronization only.

The Android storage folder is planned to support SAF directory selection and persisted access, including removable storage where supported. Platform limitations should be disclosed wherever playback, caching, or sensor access depends on device capabilities.

## Validated Elective Modules

The elective modules still need to be validated against the final implementation. The current repository already has:

- Navigation and UI composition across the library, Now Playing, and settings screens.
- English and French ARB localization.
- Widget testing and static-analysis setup.

Additional modules, including persistence, sensors, playback, network access, caching, and background work, should be documented here with code locations once they are implemented and verified.

## Quality, Testing & CI/CD

Code quality is maintained with Flutter lints and `flutter analyze`.

Tests cover the navigation shell and should expand to cover:

- Rolling cadence calculation and invalid/stale sensor samples.
- Deterministic BPM selection, missing cadence/BPM, and tie cases.
- Oldest-downloaded-first cache eviction and interrupted downloads.
- Loading, offline, error, and empty states.
- Playback controls, localization, semantics, and text scaling.

The Flutter CI workflow runs for pull requests targeting `main` and pushes to `main`. It installs Flutter 3.38.1 and runs `flutter analyze` and `flutter test`.

The Android APK workflow runs on pushes to `release`, builds a release APK, uploads `jellyfit-android-apk` for 30 days, and publishes a GitHub Release asset. Release tags use the app version and workflow run number, for example `v1.0.0-build.42`.

Download workflow artifacts from the repository's **Actions** tab. Open **Android APK**, select the run, and download `jellyfit-android-apk`; the APK is also attached to the corresponding **Releases** entry.

No repository Actions secrets need to be configured. The release workflow uses the automatically provided `GITHUB_TOKEN` with `contents: write`. The current Android release build uses the debug signing configuration and does not include production signing credentials.

## Internationalization (i18n) & Accessibility (a11y)

JellyFit maintains English and French text in `lib/l10n/app_en.arb` and `lib/l10n/app_fr.arb`. Generated localization accessors are produced as part of the Flutter build.

UI work targets:

- Meaningful localized labels for icon-only controls.
- Practical touch targets and narrow-screen layouts.
- Contrast, text scaling, screen-reader state, and progress announcements.
- Reduced-motion-friendly transitions.
- Accessible communication of missing permissions, network, storage, track, and playback failures.

## Backend & Security

JellyFit connects directly to a user-configured Jellyfin server. No custom application backend is required.

Jellyfin server URL, API key, user ID, library selection, and cache preferences will be handled as application settings. API credentials use secure storage.

Cached audio and metadata remain local for offline use. Network synchronization must honor Wi-Fi-only mode and partial-download failures.

## Getting Started & Build Instructions

### Prerequisites

- Flutter 3.38.1 or a compatible environment.
- Android tooling for the primary Android target.

### Run

From the project directory:

```sh
flutter pub get
flutter run
```

Flutter generates localization accessors from the ARB resources during the build.

### Verify

```sh
flutter analyze
flutter test
```

## Project Status, Challenges & Roadmap

The current build contains a navigable library, Now Playing shell, settings UI, sample track data, and English/French localization. Playback, Jellyfin requests, settings persistence, the offline cache, sensor collection, cadence matching, and background behavior are not connected yet.

The main implementation challenges are:

- Keeping cached playback usable while Jellyfin, network, and sync operations fail.
- Selecting tracks deterministically from BPM metadata and a valid rolling cadence.
- Supporting Android background sensor and audio behavior within platform permission and lifecycle constraints.
- Persisting selected SAF folders and handling revoked or unavailable storage.
- Evicting only completed cache entries while preserving partial-download safety.

Implementation proceeds from US.1-US.6; US.7-US.9 are not in the default scope.

## Team & Attribution

Matthias Guillitte : specifications, frame layout, project architecture/structure, technical choices.
