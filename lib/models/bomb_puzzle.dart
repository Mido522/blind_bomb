import 'enums.dart';

/// A single cuttable wire.
class WireModel {
  final int index;
  final WireColor color;
  bool isCut;

  WireModel({required this.index, required this.color, this.isCut = false});
}

/// A holdable/tappable button.
class ButtonModel {
  final int index;
  final String label;
  final WireColor color;
  final bool requiresHold;
  final int holdSeconds;
  bool isResolved;

  ButtonModel({
    required this.index,
    required this.label,
    required this.color,
    required this.requiresHold,
    this.holdSeconds = 0,
    this.isResolved = false,
  });
}

/// A toggleable switch that must end in a specific position.
class SwitchModel {
  final int index;
  final String label;
  final bool targetUp;
  bool currentUp;

  SwitchModel({
    required this.index,
    required this.label,
    required this.targetUp,
    this.currentUp = false,
  });
}

/// A sequence the team must reproduce (memory or color-sequence levels).
class SequenceModel {
  final List<int> targetSequence;
  final List<int> playerInput;

  SequenceModel({required this.targetSequence, List<int>? playerInput})
      : playerInput = playerInput ?? [];

  bool get isComplete => playerInput.length == targetSequence.length;

  bool get isCorrectSoFar {
    for (var i = 0; i < playerInput.length; i++) {
      if (playerInput[i] != targetSequence[i]) return false;
    }
    return true;
  }
}

/// The fully generated, deterministic puzzle for one Level + Puzzle Code
/// combination. Every device builds an identical BombPuzzle object because
/// BombGenerator seeds its Random() from the same two inputs.
class BombPuzzle {
  final int level;
  final String puzzleCode;
  final LevelMechanic mechanic;
  final int timeLimitSeconds;

  final List<WireModel> wires;
  final List<ButtonModel> buttons;
  final List<SwitchModel> switches;
  final List<String> symbols;
  final SequenceModel? sequence;
  final String? password;
  final int? correctWireIndex; // wire to cut to defuse, if applicable
  final List<String> manualSteps;

  BombPuzzle({
    required this.level,
    required this.puzzleCode,
    required this.mechanic,
    required this.timeLimitSeconds,
    this.wires = const [],
    this.buttons = const [],
    this.switches = const [],
    this.symbols = const [],
    this.sequence,
    this.password,
    this.correctWireIndex,
    this.manualSteps = const [],
  });

  GameStatus evaluate() {
    switch (mechanic) {
      case LevelMechanic.twoWires:
      case LevelMechanic.threeWires:
        if (correctWireIndex == null) return GameStatus.inProgress;
        final correct = wires.firstWhere((w) => w.index == correctWireIndex);
        if (!correct.isCut) return GameStatus.inProgress;
        final anyWrongCut = wires.any((w) => w.isCut && w.index != correctWireIndex);
        return anyWrongCut ? GameStatus.exploded : GameStatus.defused;
      case LevelMechanic.buttons:
        final allResolved = buttons.every((b) => b.isResolved);
        return allResolved ? GameStatus.defused : GameStatus.inProgress;
      case LevelMechanic.switches:
        final allCorrect =
            switches.every((s) => s.currentUp == s.targetUp);
        return allCorrect && switches.isNotEmpty
            ? GameStatus.defused
            : GameStatus.inProgress;
      case LevelMechanic.memory:
      case LevelMechanic.colorSequence:
        if (sequence == null) return GameStatus.inProgress;
        if (!sequence!.isCorrectSoFar) return GameStatus.exploded;
        if (sequence!.isComplete) return GameStatus.defused;
        return GameStatus.inProgress;
      default:
        return GameStatus.inProgress;
    }
  }
}
