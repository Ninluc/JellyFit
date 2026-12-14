# JellyFit

JellyFit is a mobile-first Flutter music player for Jellyfin. This build
contains the navigable library, Now Playing, and settings UI with a small
sample library. Playback, Jellyfin requests, settings persistence, caching, and
sensors are not connected yet.

## Project structure

- `lib/app/` — app setup, screen state, and shared navigation.
- `lib/core/domain/` — shared immutable domain models.
- `lib/features/` — feature presentation and feature-owned sample data.
- `lib/l10n/` — English and French ARB strings.
- `test/` — widget tests for navigation, layout, and localization.

Riverpod owns app-wide screen state; Flutter's generated ARB localization
provides English and French UI text. The current controls are visual
placeholders and do not start playback or save settings.

## Run

From the project directory:

```sh
flutter pub get
flutter run
```

## Verify

```sh
flutter test
flutter analyze
```

Flutter generates localization accessors from `lib/l10n/app_en.arb` and
`lib/l10n/app_fr.arb` as part of the build.

## GitHub Actions

The **Flutter CI** workflow runs for pull requests targeting `main` and pushes
to `main`. It installs Flutter 3.38.1, resolves dependencies, and runs
`flutter analyze` and `flutter test`.

The **Android APK** workflow runs on every push to `release`. It builds the
Android release APK, uploads it as the `jellyfit-android-apk` Actions artifact
(available for 30 days), and publishes a GitHub Release with the APK attached.
Release tags use the app version and workflow run number, for example
`v1.0.0-build.42`.

To download the Actions artifact, open the repository's **Actions** tab, select
the **Android APK** workflow run, and download `jellyfit-android-apk` in its
**Artifacts** section. The APK is also available as an asset from the
repository's **Releases** page.

No repository Actions secrets need to be configured. The release workflow uses
GitHub's automatically provided `GITHUB_TOKEN` with `contents: write` to publish
the release. The current Android release build uses the debug signing
configuration; it is not production-signed, and no signing credentials are
required or included.
