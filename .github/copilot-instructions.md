# JellyFit project guidelines

JellyFit is an offline-capable Flutter music player for Jellyfin. It chooses tracks whose BPM best matches the user's rolling walking/running cadence in steps per minute (SPM/PPM), helping avoid abrupt tempo changes.

## Product scope

- Treat [`docs/user-stories.md`](../docs/user-stories.md) as the canonical source for JellyFit user stories and acceptance criteria. **US.1–US.6** are core requirements; **US.7–US.9** are optional and should only be implemented when requested or explicitly included in the current scope.
- Implement requested work one user story at a time. Keep changes and tests focused on that story, include only necessary prerequisites, and do not silently expand into other core or optional stories. If a request spans stories, state the scope before proceeding.
- Use [`docs/frame-layout.png`](../docs/frame-layout.png) as the rough visual reference for the library/track list, now-playing screen, and Jellyfin settings. It is a starting point, not a pixel-perfect specification; preserve its simple mobile-first structure while meeting accessibility, responsiveness, and functional requirements.
- Preserve offline playback from cached audio and local metadata. Network access must not be required to browse or play already-cached tracks.
- Persist settings, cache metadata and download timestamps, cadence data, and playback state where needed to survive app restarts.
- Keep Jellyfin access, local cache, cadence/sensor input, track selection, audio playback, and presentation as separate responsibilities.
- On cache sync, honor the selected library, Wi-Fi-only setting, partial-download failures, and oldest-downloaded-first eviction limit.
- Select tracks using the current cadence when playback starts, a track ends, or the user chooses Next. Keep matching and eviction logic deterministic and unit-testable.

## Architecture and implementation

- Use Flutter and Dart. Follow the agreed infrastructure documented in `.github/instructions/flutter-development.instructions.md`; do not introduce competing state, database, HTTP, or localization frameworks without discussing the need.
- Organize code by feature while keeping genuinely shared domain concepts (such as `Song`) in a shared domain/core location. Features may have their own presentation and use cases, but must not define duplicate competing song models.
- Keep presentation, domain logic, and data/platform access separated. Use dependency injection and immutable models where appropriate. Reserve `setState` for state that is strictly local to a widget.
- Keep UI state out of sensor, sync, selection, and playback services. Surface permission, network, storage, and playback failures as actionable states; do not silently substitute success or discard errors.
- Handle credentials and secrets safely: never hard-code, log, or commit them. Following the project brief, do not commit generated files such as `pubspec.lock`, `.dart_tool/`, or `.idea/`, or machine-specific configuration.
- Implement mobile-specific behavior using supported Android/iOS APIs and their permission/lifecycle requirements. Do not assume a Dart timer or a scheduled job can guarantee continuous work while the app is suspended.

## Background and offline behavior

- Treat continuous step sensing, background audio playback, and opportunistic network synchronization as distinct workloads with different platform constraints.
- Design step tracking for supported background execution and locked-screen use; handle denied/revoked permissions, unavailable sensors, lifecycle changes, and stale samples without crashing or reporting fabricated cadence.
- Keep music playback alive in the background using the selected audio solution's platform-supported service/session behavior, including audio focus and interruptions.
- Schedule network sync as best-effort work subject to OS scheduling and connectivity constraints. Respect Wi-Fi-only mode, preserve cached playback when sync is unavailable, and report when work is deferred or fails.
- Document platform limitations and any required device/user settings in the README when implementing these capabilities.

## Quality and delivery

- Add unit tests for cadence averaging, BPM selection, cache eviction, and other changed business rules; add widget tests for important UI and interaction behavior. Add integration tests for critical native/background flows where practical.
- Run `flutter analyze` and `flutter test` after relevant changes, and fix new warnings and failures. See the scoped instructions in `.github/instructions/` for Flutter implementation, CI workflows, and GitHub delivery practices.
- Maintain English and French localization using Flutter's ARB-based localization support. Keep UI copy out of widgets and provide complete translations for both locales.
- Build an accessible, responsive, minimalist mobile UI: check contrast, semantics/labels for controls, screen-reader behavior, and usability with text scaling and small screens.
- Use purposeful, reusable transitions and animations. Preserve functionality with reduced motion and avoid motion that distracts or makes controls difficult to use while moving.
- Keep `README.md` useful to users and maintainers: explain product purpose, user stories, architecture and technical choices, CI/testing, localization/accessibility, setup/build/run steps, configuration/secrets, and attribution for reused assets or code.
