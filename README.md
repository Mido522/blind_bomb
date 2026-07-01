# Blind Bomb 💣

A local, offline, 3-player asymmetric party game built with Flutter.  
No internet. No server. No Firebase. No data ever leaves a device.

---

## How the core mechanic works

Every phone runs the same **procedural generator** on the same two inputs:

```
seed = hash(level, puzzleCode)
Random(seed) → identical wire colors, buttons, switches, sequences
```

Because `dart:math`'s `Random(seed)` is deterministic and the draw order
in `BombGenerator` is fixed, three phones that enter the same Level number
and Puzzle Code will always build a byte-for-byte identical `BombPuzzle`
object — with zero data ever crossing devices.

---

## Build & Run

### Prerequisites
- Flutter 3.22+ with Dart 3.3+
- Android SDK (API 21+ min, 34 target)

### Steps

```bash
# Install dependencies
flutter pub get

# Generate localization code
flutter gen-l10n

# Debug on device
flutter run

# Release APK (unsigned, for sideloading)
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk

# Signed APK for Codemagic / Play Store
# Configure signing in android/app/build.gradle, then:
flutter build apk --release
```

---

## Audio Assets

The app ships with a **graceful no-op** in `SoundService`: if an audio file
is missing, the exception is caught silently and gameplay continues. Drop your
own `.mp3` files into `assets/audio/` with these exact filenames:

| File | Purpose |
|---|---|
| `bomb_tick.mp3` | Background ticking loop |
| `explosion.mp3` | Explosion result |
| `victory.mp3` | Defusal success |
| `wire_cut.mp3` | Wire snip SFX |
| `click.mp3` | Button / switch tap |
| `countdown.mp3` | Final 10-second warning |

Free royalty-free options: [Freesound.org](https://freesound.org),
[ZapSplat](https://www.zapsplat.com).

---

## Folder Structure

```
lib/
  main.dart                   # Entry point, ProviderScope, theme switching
  models/
    enums.dart                # PlayerRole, LevelMechanic, WireColor, GameStatus
    bomb_puzzle.dart          # All puzzle data models + evaluate() logic
  providers/
    app_providers.dart        # Riverpod: settings, game setup, active game
    countdown_provider.dart   # Countdown timer StateNotifier
  services/
    bomb_generator.dart       # ← The deterministic seeded generator
    settings_service.dart     # SharedPreferences wrapper
    sound_service.dart        # audioplayers + vibration (graceful fallback)
  screens/
    menu/
      main_menu_screen.dart
      how_to_play_screen.dart
      settings_screen.dart
      credits_screen.dart
    play/
      play_setup_screen.dart  # Role + Level + Puzzle Code entry
    roles/
      role_router_screen.dart # Watches status, routes to result screens
      blind_role_screen.dart  # Dark tactile grid
      deaf_role_screen.dart   # Full visual bomb panel
      mute_role_screen.dart   # Scrollable generated manual
    result/
      victory_screen.dart
      explosion_screen.dart
  widgets/
    bomb_shell.dart           # Pulsing border animation used by Deaf screen
  theme/
    app_theme.dart            # Material 3 dark/light themes + Google Fonts
  utils/
    constants.dart            # All tunables and asset paths
  l10n/
    app_en.arb               # English strings
    app_ar.arb               # Arabic strings
  generated/                 # flutter gen-l10n output (gitignored)
```

---

## Extending Levels

`BombGenerator.generate()` is a single `switch` on `LevelMechanic`. To add a
fully custom level mechanic (e.g. real symbol recognition for Level 5 or a
timed morse-code puzzle for Level 8):

1. Add your generator method `_generateSymbolLevel(...)` to `BombGenerator`.
2. Add the required data fields to `BombPuzzle` (or reuse `symbols`/`password`).
3. Plug the case into the `switch` in `generate()`.
4. Update `DeafRoleScreen._buildXxx()` to render the new data.
5. Update `MuteRoleScreen` — `manualSteps` from the generator is the only
   connection needed since the manual is already fully dynamic.
6. Update `BlindRoleScreen` to react to the new interaction type.
7. Update `BombPuzzle.evaluate()` to recognise the new win/lose condition.

No other files need touching. The routing, timer, sound, vibration, and
result screens are all mechanic-agnostic.

---

## Codemagic CI

To build a distributable APK automatically:

1. Push this repo to GitHub / GitLab / Bitbucket.
2. Connect to [codemagic.io](https://codemagic.io).
3. Choose **Flutter App** workflow.
4. Build command: `flutter build apk --release`
5. Artifact path: `build/app/outputs/flutter-apk/app-release.apk`
6. Share the APK download link with the 3 players — no Play Store needed.

---

## Architecture

- **State management**: Riverpod 2 (StateNotifier + Provider pattern)
- **Architecture**: MVVM — screens watch providers, providers delegate to services
- **Persistence**: SharedPreferences via SettingsService
- **Determinism guarantee**: `dart:math` `Random(seed)` with a fixed draw order
- **No network calls anywhere in the codebase** (no `http`, no `dio`, no Firebase)
