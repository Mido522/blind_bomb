/// The three asymmetric roles a player can take. Exactly one of each is
/// required for a valid 3-player game, enforced in PlaySetupScreen.
enum PlayerRole { blind, deaf, mute }

extension PlayerRoleX on PlayerRole {
  String get label => switch (this) {
        PlayerRole.blind => 'Blind',
        PlayerRole.deaf => 'Deaf',
        PlayerRole.mute => 'Mute',
      };

  String get description => switch (this) {
        PlayerRole.blind =>
          'You cannot see the bomb. Feel for vibration cues and listen '
              'carefully. Your teammates must talk you through it.',
        PlayerRole.deaf =>
          'You can see everything but hear nothing. Watch the visual '
              'indicators and describe what you see out loud.',
        PlayerRole.mute =>
          'You can hear and you hold the manual, but you cannot see the '
              'bomb itself. Read the instructions aloud to your team.',
      };
}

/// The mechanic family a level focuses on. Used by BombGenerator to decide
/// which puzzle data to procedurally build.
enum LevelMechanic {
  twoWires,
  threeWires,
  buttons,
  switches,
  symbols,
  memory,
  colorSequence,
  timedActions,
  combination,
  everything,
}

enum GameStatus { inProgress, defused, exploded }

enum WireColor { red, blue, yellow, green, white, black }

extension WireColorX on WireColor {
  String get label => switch (this) {
        WireColor.red => 'Red',
        WireColor.blue => 'Blue',
        WireColor.yellow => 'Yellow',
        WireColor.green => 'Green',
        WireColor.white => 'White',
        WireColor.black => 'Black',
      };
}
