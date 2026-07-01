/// App-wide constant values: asset paths, timing, and tunables.
/// Centralised here so designers/QA can tweak numbers without hunting
/// through screen code.
class AppConstants {
  AppConstants._();

  static const String appName = 'Blind Bomb';

  // --- Audio asset paths (relative to assets/audio/) ---
  static const String sfxTick = 'assets/audio/bomb_tick.mp3';
  static const String sfxExplosion = 'assets/audio/explosion.mp3';
  static const String sfxVictory = 'assets/audio/victory.mp3';
  static const String sfxWireCut = 'assets/audio/wire_cut.mp3';
  static const String sfxClick = 'assets/audio/click.mp3';
  static const String sfxCountdown = 'assets/audio/countdown.mp3';

  // --- Gameplay tunables ---
  /// Base time (seconds) given at Level 1. Each subsequent level adds
  /// [levelTimeStepSeconds] on top, capped by difficulty modifiers inside
  /// BombGenerator.
  static const int baseTimeSeconds = 180;
  static const int levelTimeStepSeconds = 12;

  /// Below this many seconds remaining, UI switches to "critical" styling
  /// and the heavy pre-explosion vibration pattern begins.
  static const int criticalThresholdSeconds = 15;

  static const int minLevel = 1;
  static const int maxLevel = 10;

  /// Puzzle codes are 4 characters, drawn from this alphabet (no ambiguous
  /// glyphs like 0/O or 1/I to avoid players mis-keying them aloud).
  static const String puzzleCodeAlphabet = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';
  static const int puzzleCodeLength = 4;

  // --- Shared preference keys ---
  static const String prefMusicVolume = 'pref_music_volume';
  static const String prefSoundVolume = 'pref_sound_volume';
  static const String prefVibration = 'pref_vibration_enabled';
  static const String prefDarkMode = 'pref_dark_mode';
  static const String prefLanguage = 'pref_language_code';
}
