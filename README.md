# JellyFit

JellyFit is a mobile-first Flutter UI shell for a Jellyfin music player. The
current app is a visual prototype based on [`docs/frame-layout.png`](docs/frame-layout.png):

- A sample track list with a persistent mini-player.
- A Now Playing preview with placeholder artwork, progress, and controls.
- A Jellyfin and offline-cache settings screen with example values.

All content and settings are sample data. Navigation works, but playback,
settings persistence, Jellyfin networking, caching, and sensor behavior are not
implemented. Demo controls explain that they are not connected.

## Run the app

From the project directory, run:

```sh
flutter pub get
flutter run
```

## Run checks

```sh
flutter test
flutter analyze
```
