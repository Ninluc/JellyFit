# JellyFit

> JellyFit is a mobile-first Flutter music player that caches music from Jellyfin and chooses tracks whose BPM match the user's walking or running speed.

## Overview & Target Audience

Jellyfin provides a Jellyfin media server and a music library, but its available players can be complex or poorly suited to small mobile screens. JellyFit targets walkers and runners who want a simple way to keep playback at a comfortable rhythm while traveling on foot.

JellyFit compares the user's rolling steps-per-minute (SPM/PPM) cadence with BPM metadata from cached tracks. It favors closer matches when playback starts, a track ends, or the user presses Next, while keeping local playback available without network access.

## Key Features & User Stories

The canonical requirements are defined in [docs/user-stories.md](docs/user-stories.md).

- **US.1 - Server and cache configuration:** Configure Jellyfin, optional AudioMuse BPM fallback, credentials, music library, cache folder, cache limit, and Wi-Fi-only synchronization.
- **US.2 - Offline cache synchronization:** Download library tracks and BPM metadata, browse cached tracks offline, and evict the oldest-downloaded tracks first.
- **US.3 - Cadence tracking:** Collect supported Android step-counter samples and calculate a rolling cadence for track selection.
- **US.4 - Cadence-based selection:** Match cached-track BPM to the latest valid cadence with deterministic, testable rules.
- **US.5 - Quick start:** Start playback from a clear, accessible action, beginning with a cadence-compatible cached track.
- **US.6 - Now Playing controls:** Show track details, current cadence, and provide play/pause, previous, Next, and seek controls.

US.7-US.9 remain optional: album artwork caching, artwork in Now Playing, and a home-screen widget.

### Navigation

The app opens on the music library. System Back from the library or Settings returns to Now Playing using the same transition as other in-app navigation. System Back from Now Playing exits the app.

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
- `lib/features/cache/` — Jellyfin track discovery, optional AudioMuse BPM enrichment, Drift cache index, audio-file storage, eviction, and sync state.
- `lib/features/player/` — foreground playback of cached audio.
- `lib/l10n/` — English and French ARB localization resources.
- `test/` — navigation, widget, localization, settings, and cache behavior tests.

Riverpod owns app-wide state and dependency injection. Flutter's generated ARB localization provides English and French interfaces. Presentation, cadence/BPM matching, Jellyfin access, cache persistence, sensors, and playback remain separate responsibilities.

Implemented and planned infrastructure follows the project guidance in [.github/instructions/flutter-development.instructions.md](.github/instructions/flutter-development.instructions.md):

- Riverpod for state and composition.
- Drift/SQLite for catalogue metadata and cache indices, with audio stored as files.
- `shared_preferences` for ordinary preferences and secure storage for Jellyfin/AudioMuse credentials.
- Dio behind a typed Jellyfin data boundary.
- `just_audio` for foreground cached playback; `audio_service` is still planned for background playback and media controls.
- Android step-counter data behind a sensor interface.
- Workmanager is planned for best-effort scheduled cache synchronization; US.2 currently syncs on startup and by user request.

US.1 settings persist regular preferences with `shared_preferences` and Jellyfin/AudioMuse credentials with `flutter_secure_storage`. US.2 stores catalogue metadata and completion timestamps in Drift/SQLite and audio bytes in the selected folder. On Android, the folder picker requests a persisted read/write Storage Access Framework grant; document providers can still revoke access or lack create/rename support.

## Implemented Modules

- **US.1 settings:** persisted Jellyfin/cache configuration, secure API-key and optional AudioMuse credential storage, URL and required-field validation, library selection, and connection testing.
- **US.2 offline cache:** paginated discovery of audio in the selected Jellyfin library, mapping of duration and BPM metadata, optional AudioMuse BPM fallback, streamed audio downloads, completed-only cache entries, oldest-downloaded-first eviction, and English/French sync progress, deferred, partial, and error states.
- **Offline track playback:** selecting a cached track opens Now Playing and starts its local file or Android content URI through `just_audio`.
- **Offline library:** completed cache entries are read from the local database; browsing them does not require network access.
- **US.3-US.6:** step sensing, cadence matching, full playback controls, and background playback remain to be implemented. US.7-US.9 remain optional.

Cache sync runs on app startup and can be requested manually from the library. Wi-Fi-only mode checks the active network type before any Jellyfin request or download. Successful entries survive other track failures. Each download is staged as a temporary file and promoted only after its stream completes and its advertised content length matches. The local database row is inserted only after the audio file is complete.

### AudioMuse BPM fallback

AudioMuse-AI is optional. Configure its base URL and, when sign-in is enabled on that server, its username and password in Settings. Jellyfin BPM metadata and BPM tags remain authoritative; Jellyfin sync requests AudioMuse only for tracks without a Jellyfin BPM. AudioMuse `tempo` values are rounded to the nearest integer BPM. BPM metadata can be refreshed for already-cached tracks without downloading their audio again. If AudioMuse is unavailable, Jellyfin caching continues and the sync reports that fallback metadata was unavailable.

The client logs in with AudioMuse `POST /auth`, keeps the returned session cookie in memory for the sync, and reads only track metadata from `/api/sync` with embeddings disabled. Credentials remain in secure storage and cookies are not persisted or logged. Prefer HTTPS for both services because plain HTTP does not protect credentials or session cookies in transit.

## Quality, Testing & CI/CD

Tests cover cache database metadata persistence, oldest-first eviction, Wi-Fi-only deferral, interrupted downloads, partial sync success, BPM/duration mapping, cached/empty library UI, sync interaction, and local playback dispatch. Code quality is maintained with Flutter lints and `flutter analyze`.

The Flutter CI workflow runs for pull requests targeting `main` and pushes to `main`. It installs Flutter 3.38.1 and runs `flutter analyze` and `flutter test`. The default test suite uses fakes/local HTTP and requires no private server credentials.

The Android APK workflow runs on pushes to `release`, builds a release APK, uploads `jellyfit-android-apk` for 30 days, and publishes a GitHub Release asset. Release tags use the app version and workflow run number, for example `v1.0.0-build.42`.

Download workflow artifacts from the repository's **Actions** tab. Open **Android APK**, select the run, and download `jellyfit-android-apk`; the APK is also attached to the corresponding **Releases** entry.

The release workflow uses the automatically provided `GITHUB_TOKEN` with `contents: write`. The current Android release build uses the debug signing configuration and does not include production signing credentials.

#### Optional live metadata smoke test

The read-only live smoke test can verify Jellyfin metadata lookup, AudioMuse login/cookie handling, and BPM resolution against configured instances. It does not download media or modify either server.

For local use, create `.secrets/jellyfit-live-test.json` (already ignored by Git) with this shape, replacing all placeholders locally:

```json
{
  "jellyfin": {
    "server_url": "https://jellyfin.example.com",
    "api_key": "LOCAL_READ_ONLY_API_KEY",
    "user_id": "LOCAL_USER_ID",
    "music_library_id": "LOCAL_MUSIC_LIBRARY_ID"
  },
  "audiomuse": {
    "server_url": "https://audiomuse.example.com",
    "username": "LOCAL_USERNAME",
    "password": "LOCAL_PASSWORD"
  },
  "track_ids": ["LOCAL_JELLYFIN_ITEM_ID"]
}
```

Choose at least one track ID from the configured Jellyfin library that exists in AudioMuse, and restrict the file to your OS user (for example, `chmod 600 .secrets/jellyfit-live-test.json`). Run `flutter test test/audiomuse_live_smoke_test.dart --reporter compact`. The test reads the ignored file only at runtime; it suppresses failure details that could expose credentials. An agent can run this test without opening the file or putting values in a prompt. Do not paste credentials into chat or commit this file.

To opt into the same smoke test in GitHub Actions, add a repository Actions secret named `JELLYFIT_LIVE_TEST_CONFIG` whose value is the complete JSON configuration above. Then manually run **Live metadata smoke test** on the trusted `main` branch. This workflow has read-only repository permissions, is never part of ordinary pull-request CI, and removes its temporary config after the run. The CI job receives these credentials only if you explicitly configure that secret.

GitHub-hosted runners must be able to reach both configured servers. Do not expose a private Jellyfin or AudioMuse instance to the public internet just for this test; use the local smoke test or a trusted self-hosted runner on the private network instead.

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

Jellyfin server URL, API key, user ID, library selection, and cache preferences are application settings. API credentials use secure storage and are not logged. The Android app requests Internet access for Jellyfin synchronization.

Cached audio and metadata remain local for offline use. Android folder selection relies on a persisted SAF tree grant and a provider that supports file creation, writing, renaming, and deletion. Revoked grants, removed storage, or unsupported provider operations are surfaced as sync errors; the app does not silently move files to another folder.

Jellyfin URLs may use HTTP or HTTPS. Android cleartext traffic is enabled to support user-configured HTTP servers, but HTTP does not protect API credentials or audio in transit. HTTPS is strongly recommended, especially outside a trusted local network.

Network availability is determined from the operating system's connectivity type; it does not guarantee that the Jellyfin server is reachable. The app reports network/server failures and preserves completed cache entries. Sync is user-started or attempted at app startup; there is no scheduled background sync. Cached audio plays in the foreground through `just_audio`; background audio-session/service behavior is not yet implemented.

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

The current build includes US.1 settings and US.2 Jellyfin synchronization, offline cache browsing, and foreground playback of cached tracks. The library is empty until a user configures Jellyfin and synchronizes tracks. Step collection, cadence matching, full Now Playing controls, background audio, and scheduled background synchronization remain outstanding.

The main implementation challenges are:

- Keeping cached playback usable while Jellyfin, network, and sync operations fail.
- Selecting tracks deterministically from BPM metadata and a valid rolling cadence.
- Supporting Android background sensor and audio behavior within platform permission and lifecycle constraints.
- Handling revoked SAF folder access and provider-specific storage limitations.
- Evicting only completed cache entries while preserving partial-download safety.

Implementation proceeds from US.1-US.6; US.7-US.9 are not in the default scope.

## Team & Attribution

Matthias Guillitte : specifications, frame layout, project architecture/structure, technical choices.
