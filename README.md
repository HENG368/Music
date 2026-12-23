# Listen Your Self (Music App)

**Listen Your Self** (`listen_your_self`) is an offline-first music player built with Flutter and Material 3. It supports importing local audio files, managing playlists and queues, customizing themes and equalizer presets, and playing audio with a persistent mini-player.

## Features

- **Onboarding & Audio Permissions**
  - 4-page welcome flow with optional listener name personalization (replayable from Settings).
  - Runtime audio storage permission handling (`READ_MEDIA_AUDIO` on Android 13+, `READ_EXTERNAL_STORAGE` on Android 12 and below).
- **Home & Discovery**
  - Personalized greeting, Recently Played tracks, and Recommended Mixes.
  - Quick navigation to Search, Library, and Settings.
- **Music Library & Local File Import**
  - Import local audio files from device storage using `file_picker`.
  - Filter tracks by genre (`All`, `Pop`, `Rock`, `Chill`) and search across titles, artists, and genres.
- **Playback & Queue Management**
  - Full-screen player and persistent bottom mini-player across tabs.
  - Play/pause, next/previous track, seek bar, volume slider, shuffle, repeat modes, and track liking powered by `just_audio`.
  - Dedicated Up Next queue screen.
- **Playlists**
  - Manage Liked Songs and custom playlists (create, rename, delete, and add/remove songs).
- **Settings, Themes & Equalizer**
  - Three built-in themes: **Dark**, **Midnight**, and **Light**.
  - 5-band Equalizer (`60Hz`, `230Hz`, `910Hz`, `3.6kHz`, `14kHz`) with presets (**Balanced**, **Bass Boost**, **Vocal**, **Late Night**, and **Custom**).
  - Playback preferences (gapless playback, resume playback, crossfade), indexed folders list, and searchable settings persisted with `shared_preferences`.

## Tech Stack

| Package | Purpose |
| --- | --- |
| `just_audio` | Audio playback engine |
| `file_picker` | Picking local audio files from storage |
| `permission_handler` | Runtime audio and storage permissions |
| `shared_preferences` | Local persistence for settings and imported tracks |
| `cupertino_icons` | Icon set |
| `flutter_launcher_icons` | Android app icon generation from `assets/logomusic.png` |
| `flutter_lints` | Static analysis and Dart lint rules |

## Project Structure

```text
Music/
├── android/                           # Android platform project (Gradle Kotlin DSL)
├── assets/
│   ├── logomusic.png                  # App launcher icon
│   └── logomusic-removebg.png         # Transparent app logo
├── lib/
│   ├── main.dart                      # App entrypoint and MusicScope/theme wiring
│   ├── features/                      # Pure helper logic (formatting, library, permissions, playlists, queue, settings)
│   ├── model/                         # Data models (Song, Playlist, RecommendedMix, AppSettings)
│   ├── screen/
│   │   ├── welcome/                   # Welcome walkthrough & audio permission screens
│   │   ├── app_shell.dart             # Bottom navigation shell (Home, Library, Playlists) + MiniPlayer
│   │   ├── home_screen.dart           # Home dashboard (recent tracks & recommended mixes)
│   │   ├── library_screen.dart        # Full song library, genre filters, and local import
│   │   ├── player_screen.dart         # Full-screen music player
│   │   ├── playlist_screen.dart       # Playlists overview
│   │   ├── playlist_detail_screen.dart# Individual playlist/mix view
│   │   ├── queue_screen.dart          # Up Next playback queue
│   │   ├── search_screen.dart         # Song search
│   │   └── setting_screen.dart        # Settings, themes, and equalizer sheet
│   ├── service/
│   │   ├── audio_permission_service.dart
│   │   └── music_controller.dart      # ChangeNotifier state & playback controller
│   ├── theme/
│   │   └── app_theme.dart             # Dark, Midnight, and Light themes
│   └── widgets/                       # Reusable UI widgets (MiniPlayer, SongTile, ArtworkTile, sheets/dialogs)
├── test/
│   ├── features/                      # Unit tests for pure feature functions
│   ├── screen/                        # Widget tests for screens
│   ├── service/                       # Tests for MusicController
│   └── widget_test.dart               # End-to-end app widget tests
├── web/                               # Web platform files
├── windows/                           # Windows platform files
└── pubspec.yaml                       # Dependencies, assets, and launcher icon config
```

## Requirements

- **Flutter SDK** (with Dart SDK `^3.13.5`)
- **Android SDK** (`compileSdk = 37`, Java 17) for Android builds

## Getting Started

1. **Install dependencies**

   ```bash
   flutter pub get
   ```

2. **Run the app**

   ```bash
   flutter run
   ```

3. **Run tests and static analysis**

   ```bash
   flutter test
   flutter analyze
   ```

4. **Build a test Android APK**

   ```bash
   flutter build apk --release
   ```

   The generated APK is output to `build/app/outputs/flutter-apk/app-release.apk` (currently signed with debug keys in `android/app/build.gradle.kts` for local device testing). Install it on a connected device with:

   ```bash
   adb install -r build/app/outputs/flutter-apk/app-release.apk
   ```

5. **Regenerate Android launcher icons** (optional)

   ```bash
   dart run flutter_launcher_icons
   ```
