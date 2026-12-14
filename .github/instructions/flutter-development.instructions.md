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

## Agreed architecture and packages

- Organize by feature, with presentation/domain/data responsibilities kept distinct. Put domain concepts used across features (for example, `Song`) in a shared domain/core location and reuse the same type; do not duplicate entities to match screen folders. Map database rows and API DTOs to domain models at data boundaries.
- Use Riverpod for application state and dependency injection. Keep providers/composition separate from widgets where practical; avoid adding another app-wide state framework.
- Use Drift with SQLite for the local catalogue, cache index, and related structured metadata. Store audio bytes as files, never as database blobs. Add migrations for schema changes.
- Store ordinary preferences with `shared_preferences` and secrets (such as Jellyfin API credentials) with `flutter_secure_storage`; never put secrets in logs or plain preferences.
- Use Dio as the single HTTP client for Jellyfin API requests and file downloads. Keep it behind a Jellyfin remote data-source/repository boundary: feature/domain code calls typed app-facing operations, not Dio directly. Centralize authentication, URL construction, cancellation, and response/error mapping at that boundary.
- Use `just_audio` with `audio_service` for playback and background media controls. Verify current Android plugin configuration, foreground service behavior, and file-URI support before implementation; do not duplicate playback responsibilities.
- On Android, build step tracking around the platform step-counter capability behind a sensor interface; derive cadence from valid counter deltas/timestamps and handle resets, unavailable hardware, and permission/lifecycle changes. Do not add iOS sensor support unless requested. Verify the Android background/foreground-service requirements for the selected implementation before claiming locked-screen tracking works.
- Use Workmanager only for best-effort scheduled network synchronization, subject to OS scheduling and connectivity. It is not a continuous step-tracking or audio-playback mechanism; user-started sync should remain available.
- Use Flutter `gen_l10n` with ARB resources for English and French.
- Keep models plain and immutable initially. Add Freezed or serialization code generation only when concrete model/serialization needs justify the extra tooling.
- Android is the primary target. Treat iOS as a secondary/debug target unless scope changes; do not promise equivalent background sensor behavior on iOS.

## Shared songs and user-selected audio storage

- A song appearing in a library list and Now Playing is one shared domain entity, not two feature-specific song classes. Screens may have different view models, but map them from the shared song type.
- Keep the audio-file store behind an interface so library/cache/playback code does not depend on a particular path provider or Android storage API. Keep structured metadata and download timestamps in Drift; keep audio files in the user's selected folder.
- The user should be able to choose a folder on the device, including removable SD storage when Android and that storage provider support it. Prefer Android's Storage Access Framework (SAF) directory-tree access and persist the granted URI permission; do not assume a selected folder is a normal filesystem path or that arbitrary absolute-path access is available.
- Before choosing a Flutter plugin or writing a platform channel, verify that it supports SAF tree selection, persisted access, create/read/delete operations, removable storage where available, and playback of the resulting document/content URI with the chosen audio plugin. Document provider limitations and handle revoked permissions, removed media, and unavailable folders without breaking other cached playback.
- Provide a clear unavailable-folder/error state and a user-directed recovery path. Do not silently relocate large audio files. Keep any app-private fallback explicit and disclose that it will not satisfy the user's selected-folder preference.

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
