import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/bomb_puzzle.dart';
import '../../models/enums.dart';
import '../../widgets/bomb_shell.dart';

/// The Deaf player's screen: full visual fidelity of the bomb (wire colors,
/// button states, switch positions) but no manual text and the device's
/// own SFX should be muted by the player. They are the team's "eyes" and
/// must describe everything out loud.
class DeafRoleScreen extends ConsumerWidget {
  final BombPuzzle puzzle;
  final int secondsLeft;
  final bool critical;

  const DeafRoleScreen({
    super.key,
    required this.puzzle,
    required this.secondsLeft,
    required this.critical,
  });

  static const _colorMap = {
    WireColor.red: Colors.redAccent,
    WireColor.blue: Colors.blueAccent,
    WireColor.yellow: Colors.amber,
    WireColor.green: Colors.greenAccent,
    WireColor.white: Colors.white,
    WireColor.black: Colors.black87,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text('DEAF  •  Level ${puzzle.level}'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '$secondsLeft s',
                style: TextStyle(
                  color: critical ? Colors.redAccent : null,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: BombShell(
            secondsLeft: secondsLeft,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (puzzle.wires.isNotEmpty) _buildWires(context),
                    if (puzzle.buttons.isNotEmpty) _buildButtons(context),
                    if (puzzle.switches.isNotEmpty) _buildSwitches(context),
                    if (puzzle.sequence != null) _buildSequence(context),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWires(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Header('Wires'),
        ...puzzle.wires.map((w) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Text('${w.index + 1}.', style: const TextStyle(color: Colors.white60)),
                  const SizedBox(width: 10),
                  Container(
                    width: 60,
                    height: 14,
                    decoration: BoxDecoration(
                      color: _colorMap[w.color],
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.white24),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(w.color.label),
                  const Spacer(),
                  if (w.isCut)
                    const Icon(Icons.content_cut, color: Colors.white38, size: 18),
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildButtons(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Header('Buttons'),
        ...puzzle.buttons.map((b) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  CircleAvatar(radius: 9, backgroundColor: _colorMap[b.color]),
                  const SizedBox(width: 10),
                  Text(b.label),
                  const Spacer(),
                  Icon(
                    b.isResolved ? Icons.check_circle : Icons.radio_button_unchecked,
                    color: b.isResolved ? Colors.greenAccent : Colors.white24,
                  ),
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildSwitches(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Header('Switches'),
        ...puzzle.switches.map((s) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Icon(s.currentUp ? Icons.toggle_on : Icons.toggle_off,
                      color: s.currentUp ? Colors.greenAccent : Colors.white38, size: 32),
                  const SizedBox(width: 10),
                  Text(s.label),
                  const Spacer(),
                  Text(
                    s.currentUp == s.targetUp ? 'OK' : '—',
                    style: TextStyle(color: s.currentUp == s.targetUp ? Colors.greenAccent : Colors.white24),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildSequence(BuildContext context) {
    final seq = puzzle.sequence!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Header('Memory Sequence (full pattern)'),
        Wrap(
          spacing: 8,
          children: seq.targetSequence
              .map((pad) => CircleAvatar(child: Text('$pad')))
              .toList(),
        ),
        const SizedBox(height: 10),
        Text('Entered so far: ${seq.playerInput.join(", ")}',
            style: const TextStyle(color: Colors.white60)),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  final String text;
  const _Header(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Text(text,
          style: const TextStyle(
              color: Colors.white70, fontWeight: FontWeight.bold, letterSpacing: 1)),
    );
  }
}
