import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/bomb_puzzle.dart';
import '../models/enums.dart';
import '../services/bomb_generator.dart';
import '../services/settings_service.dart';
import '../services/sound_service.dart';

/// Holds the SettingsService once it's loaded at app start (see main.dart).
final settingsServiceProvider = Provider<SettingsService>((ref) {
  throw UnimplementedError('settingsServiceProvider must be overridden in main()');
});

final soundServiceProvider = Provider<SoundService>((ref) {
  final settings = ref.watch(settingsServiceProvider);
  final service = SoundService(
    soundVolume: settings.soundVolume,
    musicVolume: settings.musicVolume,
    vibrationEnabled: settings.vibrationEnabled,
  );
  ref.onDispose(service.dispose);
  return service;
});

/// Reactive settings notifier so Settings screen updates rebuild instantly.
class SettingsState {
  final double musicVolume;
  final double soundVolume;
  final bool vibrationEnabled;
  final bool darkMode;
  final String languageCode;

  const SettingsState({
    required this.musicVolume,
    required this.soundVolume,
    required this.vibrationEnabled,
    required this.darkMode,
    required this.languageCode,
  });

  SettingsState copyWith({
    double? musicVolume,
    double? soundVolume,
    bool? vibrationEnabled,
    bool? darkMode,
    String? languageCode,
  }) =>
      SettingsState(
        musicVolume: musicVolume ?? this.musicVolume,
        soundVolume: soundVolume ?? this.soundVolume,
        vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
        darkMode: darkMode ?? this.darkMode,
        languageCode: languageCode ?? this.languageCode,
      );
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  final SettingsService _service;
  SettingsNotifier(this._service)
      : super(SettingsState(
          musicVolume: _service.musicVolume,
          soundVolume: _service.soundVolume,
          vibrationEnabled: _service.vibrationEnabled,
          darkMode: _service.darkMode,
          languageCode: _service.languageCode,
        ));

  Future<void> setMusicVolume(double v) async {
    state = state.copyWith(musicVolume: v);
    await _service.setMusicVolume(v);
  }

  Future<void> setSoundVolume(double v) async {
    state = state.copyWith(soundVolume: v);
    await _service.setSoundVolume(v);
  }

  Future<void> setVibrationEnabled(bool v) async {
    state = state.copyWith(vibrationEnabled: v);
    await _service.setVibrationEnabled(v);
  }

  Future<void> setDarkMode(bool v) async {
    state = state.copyWith(darkMode: v);
    await _service.setDarkMode(v);
  }

  Future<void> setLanguageCode(String v) async {
    state = state.copyWith(languageCode: v);
    await _service.setLanguageCode(v);
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier(ref.watch(settingsServiceProvider));
});

/// Setup choices made on the Play screen, before a puzzle is generated.
class GameSetup {
  final PlayerRole? role;
  final int level;
  final String puzzleCode;

  const GameSetup({this.role, this.level = 1, this.puzzleCode = ''});

  GameSetup copyWith({PlayerRole? role, int? level, String? puzzleCode}) => GameSetup(
        role: role ?? this.role,
        level: level ?? this.level,
        puzzleCode: puzzleCode ?? this.puzzleCode,
      );

  bool get isValid => role != null && puzzleCode.trim().length >= 4;
}

class GameSetupNotifier extends StateNotifier<GameSetup> {
  GameSetupNotifier() : super(const GameSetup());

  void setRole(PlayerRole role) => state = state.copyWith(role: role);
  void setLevel(int level) => state = state.copyWith(level: level);
  void setPuzzleCode(String code) => state = state.copyWith(puzzleCode: code.toUpperCase());
}

final gameSetupProvider = StateNotifierProvider<GameSetupNotifier, GameSetup>((ref) {
  return GameSetupNotifier();
});

/// The active bomb puzzle + live game status, derived deterministically
/// once the player confirms Level + Puzzle Code on the Play screen.
class ActiveGameNotifier extends StateNotifier<BombPuzzle?> {
  ActiveGameNotifier() : super(null);

  void startGame({required int level, required String puzzleCode}) {
    state = BombGenerator.generate(level: level, puzzleCode: puzzleCode);
  }

  void cutWire(int wireIndex) {
    final puzzle = state;
    if (puzzle == null) return;
    final wire = puzzle.wires.firstWhere((w) => w.index == wireIndex);
    wire.isCut = true;
    state = puzzle; // trigger rebuild (mutable model, same reference)
    _refresh();
  }

  void resolveButton(int buttonIndex) {
    final puzzle = state;
    if (puzzle == null) return;
    final button = puzzle.buttons.firstWhere((b) => b.index == buttonIndex);
    button.isResolved = true;
    _refresh();
  }

  void toggleSwitch(int switchIndex) {
    final puzzle = state;
    if (puzzle == null) return;
    final sw = puzzle.switches.firstWhere((s) => s.index == switchIndex);
    sw.currentUp = !sw.currentUp;
    _refresh();
  }

  void pressSequencePad(int padIndex) {
    final puzzle = state;
    if (puzzle == null || puzzle.sequence == null) return;
    puzzle.sequence!.playerInput.add(padIndex);
    _refresh();
  }

  void _refresh() {
    // Force a new reference so watchers relying on Riverpod's identity
    // check rebuild even though BombPuzzle's children are mutated in place.
    final current = state;
    state = null;
    state = current;
  }

  void reset() => state = null;

  GameStatus get status => state?.evaluate() ?? GameStatus.inProgress;
}

final activeGameProvider = StateNotifierProvider<ActiveGameNotifier, BombPuzzle?>((ref) {
  return ActiveGameNotifier();
});
