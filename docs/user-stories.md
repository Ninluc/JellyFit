# JellyFit User Stories

## Product overview

Jellyfin is a media server for movies, TV shows, and music. Its available players, including its web interface and Android app, can be complex and poorly suited to small mobile screens.

Music is especially useful while travelling on foot or running: it can make a walk more enjoyable and help a runner maintain a rhythm. Conventional music players may move abruptly from a fast track to a much slower one, disrupting that rhythm.

JellyFit addresses these needs with a simple, minimalist mobile player that caches music from a Jellyfin server and selects the next track based on the user's walking or running cadence. By matching a track's beats per minute (BPM) to the user's average steps per minute (SPM; also referred to as PPM), JellyFit aims to avoid jarring tempo changes and make playback quick to start while the user is moving.

## Navigation behavior

- The application has a Now Playing screen, a music library screen, and a settings screen.
- Pressing the system back button from the music library or settings returns to Now Playing with the same transition used by other in-app navigation.
- Pressing the system back button from Now Playing exits the application.

## Core user stories

### US.1 — Configure Jellyfin and cache settings

**As a user, I want to enter my Jellyfin server details and configure the application, so that it works with my server and preferences.**

The user can configure:

- The Jellyfin server's HTTP(S) URL.
- The Jellyfin API key.
- The Jellyfin user ID, which is required for some user-scoped API requests.
- The Jellyfin music library to use.
- The folder in which cached music tracks will be stored.
- The maximum number of tracks to keep in the cache.
- Whether cache synchronization is restricted to Wi-Fi, to avoid large downloads over mobile data.

**Acceptance criteria**

- Settings can be entered, validated, saved, and loaded again after the application restarts.
- The server URL must use HTTP or HTTPS and be usable to connect to the configured server.
- The selected library, cache folder, maximum track count, and Wi-Fi-only preference are retained.
- Credentials are handled as secrets and are not exposed in logs or ordinary settings storage.
- The user is informed when required settings are missing or invalid.

### US.2 — Synchronize and manage the offline music cache

**As a user, I want the application to cache music and its BPM metadata while I am online, so that I can play those tracks offline.**

The application synchronizes with the configured Jellyfin server when internet access is available. If Wi-Fi-only synchronization is enabled, synchronization and downloads must only occur over Wi-Fi. The application downloads tracks that are not already cached. If the cache exceeds the configured maximum, it removes the tracks that were downloaded longest ago first.

**Acceptance criteria**

- The application discovers tracks in the configured Jellyfin library and downloads tracks that are not already cached.
- Each cached track has the metadata required for offline playback and cadence-based selection, including its BPM when available.
- Existing cached tracks can be browsed and played without an internet connection.
- When Wi-Fi-only mode is enabled, the application does not start cache downloads over mobile data.
- Cache eviction removes the oldest-downloaded tracks first until the configured limit is met.
- A failed or interrupted download does not make an incomplete track appear playable as a completed cache entry.
- Synchronization reports or exposes its progress, deferred state, and errors without preventing playback of already-cached tracks.

### US.3 — Track steps and calculate cadence

**As a user, I want the application to measure my steps per minute while I walk or run, so that it can later select music that matches my cadence.**

The application captures and records steps, including when the phone is locked or in standby and carried in a pocket, and calculates an average steps-per-minute value for use in selecting the next track.

**Acceptance criteria**

- Step samples are collected through supported device sensor capabilities and used to calculate a rolling or otherwise defined current SPM/PPM average.
- Sensor collection and cadence calculation are independent of UI rendering.
- The application handles unavailable sensors and denied or revoked permissions without crashing or presenting fabricated cadence.
- Stale samples, counter resets, and lifecycle interruptions do not produce invalid cadence values.
- Background and locked-screen behavior is implemented using supported platform mechanisms; limitations and required permissions are communicated to the user.

### US.4 — Select tracks to match current cadence

**As a user, I want the next track selected to match my current average cadence, so that I can maintain my walking or running rhythm.**

The application selects a track using the user's current average SPM/PPM from US.3 and the BPM metadata available for cached tracks. It performs this selection when a track finishes and when the user presses Next in the player described in US.6.

**Acceptance criteria**

- Track selection uses the latest valid cadence average and eligible cached-track BPM metadata.
- A selection is made when the current track finishes and when the user presses Next.
- The selection favors tracks with a BPM close to the current cadence and avoids abrupt tempo mismatches where possible.
- Selection remains usable offline and does not select tracks that are not playable from the local cache.
- Missing cadence or BPM metadata is handled explicitly and does not crash playback.
- The matching rules are deterministic and covered by unit tests, including boundary and missing-data cases.

### US.5 — Start playback quickly

**As a user, I want to start music quickly, so that I can keep moving without navigating a complex interface.**

The application provides a minimalist, accessible way to start playback that works well on a small screen and while the user is moving. The opening track is selected using the algorithm from US.4.

**Acceptance criteria**

- A clear, easy-to-reach action starts playback from the main application experience.
- The first track is selected using the cadence-based selection rules from US.4.
- Playback can start from locally cached music when the device is offline.
- The start action and its state are accessible to assistive technologies and usable on small screens.
- Missing permissions, unavailable tracks, or other start failures are communicated clearly.

### US.6 — View and control the current track and cadence

**As a user, I want to see which track is playing, view my current cadence, and control playback, so that I can manage my music while moving.**

The now-playing interface displays the track title, album, artists, current cadence, and provides playback controls.

**Acceptance criteria**

- The now-playing screen displays the current track's title, album, and artists when available.
- The now-playing screen displays the current measured steps per minute (SPM/PPM) in the top center.
- The user can play or pause, skip to the next track, and return to the previous track.
- Pressing Next selects the next track using the cadence-based algorithm in US.4.
- A progress bar displays playback progress and lets the user seek within the current track.
- Playback controls and progress expose meaningful accessible labels and state.
- Playback uses cached audio when offline and handles interruptions or unavailable audio without crashing.

## Optional user stories

These stories are optional and should only be implemented when explicitly included in the agreed scope.

### US.7 — Cache album artwork

**As a user, I want album artwork to be saved when tracks are synchronized from Jellyfin, so that it is available offline.**

During synchronization in US.2, the application also downloads and caches album artwork for the downloaded tracks.

**Acceptance criteria**

- Artwork is downloaded and stored locally as part of cache synchronization when available.
- Artwork can be retrieved from the local cache without a network connection.
- Missing or failed artwork downloads do not prevent the associated audio track from being cached or played.

### US.8 — Show album artwork in Now Playing

**As a user, I want to see the current track's album artwork in the now-playing interface, so that I can identify the track or album at a glance.**

The US.6 now-playing interface displays the artwork cached through US.7 when it is available.

**Acceptance criteria**

- Cached artwork for the current track is displayed in the now-playing interface.
- The interface remains usable when artwork is missing or unavailable.
- Artwork is displayed from local storage when offline.

### US.9 — Start playback from a home-screen widget

**As a user, I want to start music from an Android or iOS home-screen widget, so that I can launch playback more easily while moving.**

The application provides a home-screen widget that launches the application and starts music playback when tapped.

**Acceptance criteria**

- Tapping the widget opens the application and requests playback using the quick-start behavior from US.5.
- The widget works with locally cached music when offline.
- The widget communicates with the application using supported platform capabilities and handles unavailable playback gracefully.
- Platform availability and any required setup are documented.
