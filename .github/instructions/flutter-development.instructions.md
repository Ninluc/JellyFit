---
description: "Use when creating or changing JellyFit Flutter/Dart code, tests, localization resources, UI, sensors, playback, or background behavior."
name: "JellyFit Flutter Development"
applyTo:
  - "lib/**/*.dart"
  - "test/**/*.dart"
  - "lib/l10n/**/*.arb"
  - "l10n/**/*.arb"
---

# Flutter implementation guidance

## UI reference

- Use [`docs/frame-layout.png`](../docs/frame-layout.png) as the rough layout reference for the track list, now-playing controls, and Jellyfin settings. Keep the interface simple and thumb-friendly, but adapt it for small screens, accessibility, and real content rather than copying the sketch literally.
- Treat any sample values shown in the mockup as illustrative only. Do not hard-code credentials or server details; implement the settings required by the user story.

## Layers and state

- Keep widgets focused on rendering and user interaction. Put cadence calculations, BPM matching, cache policy, and sync/playback decisions in independently testable domain/services code.
- Isolate platform, persistence, and Jellyfin access behind data/service boundaries. Inject dependencies at composition points and depend on abstractions where it improves testability.
- Use the state-management approach already established by the app. Use `setState` only for short-lived, widget-local state; do not put business rules or long-running work in `build`.
- Represent loading, empty, success, permission-denied, offline, and error states explicitly. Cancel/dispose subscriptions, controllers, and timers with their owning lifecycle.

## Localization

- Use Flutter's generated localization APIs and ARB resources for all user-visible text. Maintain equivalent English and French keys whenever strings change.
- Do not hard-code UI text in widgets, controls, dialogs, validation, or accessibility labels. Keep diagnostic logs separate from localized user-facing messages.
- Format dates, numbers, durations, and units with locale-aware APIs. Do not concatenate translated sentence fragments.

## Accessibility and motion

- Give icon-only and custom interactive controls meaningful localized semantic labels; ensure progress, cadence, and playback state are available to assistive technology.
- Preserve adequate color contrast and practical touch targets. Check layouts with text scaling, screen readers, and narrow screens; do not encode meaning in color alone.
- Prefer simple, purposeful transitions. Keep essential information and controls usable without animation, and honor the platform's reduced-motion preference (for example, `MediaQuery.disableAnimationsOf(context)`).
- Add widget tests for key semantics, localized labels, and interaction behavior when changing those surfaces.

## Sensors, playback, and background work

- Keep sensor collection and cadence aggregation independent from widget rendering. Use real timestamps, reject invalid/stale readings, and handle permission denial, sensor unavailability, and lifecycle changes explicitly.
- Do not treat periodic background scheduling as continuous step tracking. Use platform-supported background sensor capabilities and permissions where available, and document platform-specific limits.
- Keep background audio/session behavior separate from scheduled network synchronization. Handle audio focus, interruptions, and service lifecycle through the chosen platform-supported audio solution.
- Run Jellyfin synchronization only when network and configured Wi-Fi constraints allow it. Make retries/resumption safe, preserve completed cache entries after partial failure, and keep cached playback usable offline.
- Avoid heavy parsing or file work on the UI isolate; use an isolate only when measured work warrants it.

## Tests

- Cover cadence averages, BPM selection (including no/invalid cadence and ties), and oldest-first eviction with deterministic unit tests.
- Test async loading/error/empty states, playback controls, localization, and semantics at the widget boundary.
- Mock sensor, Jellyfin, storage, and audio interfaces in unit/widget tests; reserve device-dependent integration tests for platform behavior that cannot be represented by those fakes.
