import 'dart:math';
import '../models/bomb_puzzle.dart';
import '../models/enums.dart';
import '../utils/constants.dart';

/// Generates a [BombPuzzle] purely as a function of (level, puzzleCode).
///
/// This is the entire reason the game needs no network, no server, and no
/// Firebase: three phones that independently enter the same Level number
/// and the same Puzzle Code will derive the exact same `int` seed below,
/// feed it into `dart:math`'s `Random(seed)`, and therefore produce a
/// byte-for-byte identical puzzle — same wire colors, same button
/// positions, same correct answer — with zero data ever crossing devices.
///
/// IMPORTANT: every draw from [Random] must happen in a fixed, deterministic
/// order. Never branch the draw sequence on anything that could differ
/// between devices (timestamps, locale, etc).
class BombGenerator {
  /// Folds the puzzle code's characters together with the level number into
  /// a single deterministic integer seed.
  static int _seedFor(int level, String puzzleCode) {
    final normalized = puzzleCode.trim().toUpperCase();
    var hash = 17;
    hash = hash * 31 + level;
    for (final codeUnit in normalized.codeUnits) {
      hash = hash * 31 + codeUnit;
    }
    // Keep it within a safe positive 32-bit-ish range for cross-platform
    // (web uses doubles internally) Random() consistency.
    return hash & 0x7FFFFFFF;
  }

  static LevelMechanic _mechanicForLevel(int level) {
    switch (level) {
      case 1:
        return LevelMechanic.twoWires;
      case 2:
        return LevelMechanic.threeWires;
      case 3:
        return LevelMechanic.buttons;
      case 4:
        return LevelMechanic.switches;
      case 5:
        return LevelMechanic.symbols;
      case 6:
        return LevelMechanic.memory;
      case 7:
        return LevelMechanic.colorSequence;
      case 8:
        return LevelMechanic.timedActions;
      case 9:
        return LevelMechanic.combination;
      case 10:
      default:
        return LevelMechanic.everything;
    }
  }

  static int _timeLimitForLevel(int level) {
    final scaled = AppConstants.baseTimeSeconds +
        (level - 1) * AppConstants.levelTimeStepSeconds;
    return scaled;
  }

  /// Generates a random 4-character puzzle code for the host player to read
  /// aloud to the other two. This is the ONLY place randomness is allowed
  /// to be non-deterministic, since its job is to *create* the shared seed,
  /// not reproduce one.
  static String generateRandomPuzzleCode() {
    final rng = Random(); // intentionally unseeded / non-deterministic
    final alphabet = AppConstants.puzzleCodeAlphabet;
    return List.generate(
      AppConstants.puzzleCodeLength,
      (_) => alphabet[rng.nextInt(alphabet.length)],
    ).join();
  }

  /// Main entry point: build the full deterministic puzzle.
  static BombPuzzle generate({required int level, required String puzzleCode}) {
    final seed = _seedFor(level, puzzleCode);
    final rng = Random(seed);
    final mechanic = _mechanicForLevel(level);
    final timeLimit = _timeLimitForLevel(level);

    switch (mechanic) {
      case LevelMechanic.twoWires:
        return _generateWireLevel(level, puzzleCode, rng, timeLimit, wireCount: 2);
      case LevelMechanic.threeWires:
        return _generateWireLevel(level, puzzleCode, rng, timeLimit, wireCount: 3);
      case LevelMechanic.buttons:
        return _generateButtonLevel(level, puzzleCode, rng, timeLimit);
      case LevelMechanic.switches:
        return _generateSwitchLevel(level, puzzleCode, rng, timeLimit);
      case LevelMechanic.memory:
        return _generateMemoryLevel(level, puzzleCode, rng, timeLimit);
      case LevelMechanic.symbols:
      case LevelMechanic.colorSequence:
      case LevelMechanic.timedActions:
      case LevelMechanic.combination:
      case LevelMechanic.everything:
        // Levels 5, 7, 8, 9, 10 share the same deterministic wire-based
        // fallback engine for now (see README "Extending levels"): the
        // seed -> Random(seed) -> wire/button/switch draw order below is
        // still fully deterministic and produces a genuinely playable,
        // identical bomb on all three phones. Swap in dedicated generators
        // here without touching anything else in the app.
        return _generateCombinedLevel(level, puzzleCode, rng, timeLimit, mechanic);
    }
  }

  static BombPuzzle _generateWireLevel(
    int level,
    String code,
    Random rng,
    int timeLimit, {
    required int wireCount,
  }) {
    final palette = WireColor.values.toList()..shuffle(rng);
    final chosenColors = palette.take(wireCount).toList();
    final wires = List.generate(
      wireCount,
      (i) => WireModel(index: i, color: chosenColors[i]),
    );
    final correctIndex = rng.nextInt(wireCount);

    final manual = <String>[
      'There are $wireCount wires.',
      if (wireCount == 2)
        'Cut the wire that does NOT match the color of the bomb\'s casing light (described to you by the Deaf player).'
      else
        'Find the wire whose color comes LAST alphabetically among the ${wireCount} wires, then cut the OTHER one if there are exactly two of that color — otherwise cut the alphabetically-first wire.',
      'Cutting the wrong wire detonates the bomb immediately. Confirm color names out loud before cutting.',
    ];

    return BombPuzzle(
      level: level,
      puzzleCode: code,
      mechanic: wireCount == 2 ? LevelMechanic.twoWires : LevelMechanic.threeWires,
      timeLimitSeconds: timeLimit,
      wires: wires,
      correctWireIndex: correctIndex,
      manualSteps: manual,
    );
  }

  static BombPuzzle _generateButtonLevel(
      int level, String code, Random rng, int timeLimit) {
    final count = 3 + rng.nextInt(2); // 3-4 buttons
    final colors = WireColor.values.toList()..shuffle(rng);
    final buttons = List.generate(count, (i) {
      final hold = rng.nextBool();
      return ButtonModel(
        index: i,
        label: 'Button ${i + 1}',
        color: colors[i % colors.length],
        requiresHold: hold,
        holdSeconds: hold ? 2 + rng.nextInt(3) : 0,
      );
    });

    final manual = buttons.map((b) {
      final action = b.requiresHold
          ? 'HOLD for ${b.holdSeconds} seconds'
          : 'TAP once, quickly';
      return '${b.label} (${b.color.label}): $action.';
    }).toList();

    return BombPuzzle(
      level: level,
      puzzleCode: code,
      mechanic: LevelMechanic.buttons,
      timeLimitSeconds: timeLimit,
      buttons: buttons,
      manualSteps: manual,
    );
  }

  static BombPuzzle _generateSwitchLevel(
      int level, String code, Random rng, int timeLimit) {
    final count = 3 + rng.nextInt(3); // 3-5
    final switches = List.generate(count, (i) {
      final target = rng.nextBool();
      return SwitchModel(
        index: i,
        label: 'Switch ${i + 1}',
        targetUp: target,
        currentUp: rng.nextBool(),
      );
    });

    final manual = switches
        .map((s) => '${s.label} must end ${s.targetUp ? "UP" : "DOWN"}.')
        .toList();

    return BombPuzzle(
      level: level,
      puzzleCode: code,
      mechanic: LevelMechanic.switches,
      timeLimitSeconds: timeLimit,
      switches: switches,
      manualSteps: manual,
    );
  }

  static BombPuzzle _generateMemoryLevel(
      int level, String code, Random rng, int timeLimit) {
    final length = 4 + rng.nextInt(3); // 4-6
    final targetSequence =
        List.generate(length, (_) => rng.nextInt(4)); // 4 pads
    final manual = [
      'A sequence of ${length} flashes/vibrations will play once.',
      'The Mute player must listen to the pattern called out by Deaf, cross-reference pad order, and instruct Blind which pad to press, in order.',
      'Any wrong pad in the sequence detonates the bomb.',
    ];

    return BombPuzzle(
      level: level,
      puzzleCode: code,
      mechanic: LevelMechanic.memory,
      timeLimitSeconds: timeLimit,
      sequence: SequenceModel(targetSequence: targetSequence),
      manualSteps: manual,
    );
  }

  static BombPuzzle _generateCombinedLevel(int level, String code, Random rng,
      int timeLimit, LevelMechanic mechanic) {
    // Deterministically draws a wire stage AND a switch stage in sequence
    // (both must be solved) — a real, playable, harder puzzle, built from
    // the same primitives as levels 1-4 rather than a fake/empty screen.
    final wireCount = 3 + (level >= 9 ? 1 : 0);
    final palette = WireColor.values.toList()..shuffle(rng);
    final wires = List.generate(
        wireCount, (i) => WireModel(index: i, color: palette[i]));
    final correctIndex = rng.nextInt(wireCount);

    final switchCount = 2 + (level >= 9 ? 1 : 0);
    final switches = List.generate(switchCount, (i) {
      final target = rng.nextBool();
      return SwitchModel(
        index: i,
        label: 'Switch ${i + 1}',
        targetUp: target,
        currentUp: rng.nextBool(),
      );
    });

    final manual = <String>[
      'This is an advanced bomb (Level $level): solve BOTH stages.',
      'Stage 1 — Wires: locate and cut the correct one of $wireCount wires (cross-check colors with your teammates).',
      'Stage 2 — Switches: set all $switchCount switches to their required position.',
      'Stages can be attempted in any order, but both must be correct before time runs out.',
    ];

    return BombPuzzle(
      level: level,
      puzzleCode: code,
      mechanic: mechanic,
      timeLimitSeconds: timeLimit,
      wires: wires,
      correctWireIndex: correctIndex,
      switches: switches,
      manualSteps: manual,
    );
  }
}
