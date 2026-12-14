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
