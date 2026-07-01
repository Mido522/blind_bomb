import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/bomb_puzzle.dart';

/// The Mute player's screen: a scrollable manual whose content is
/// deterministically generated from the same seed as the bomb.  They can
/// hear the ticking sound on their device and read the steps aloud — but
/// they cannot see the bomb panel (no wire/button/switch graphics) and there
/// is no in-game text input.  All communication is real-life voice.
class MuteRoleScreen extends ConsumerWidget {
  final BombPuzzle puzzle;
  final int secondsLeft;
  final bool critical;

  const MuteRoleScreen({
    super.key,
    required this.puzzle,
    required this.secondsLeft,
    required this.critical,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D1117),
        title: Text('MANUAL  •  Level ${puzzle.level}'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                style: TextStyle(
                  color: critical ? Colors.redAccent : Colors.white54,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
                child: Text('$secondsLeft s'),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (critical)
              Container(
                width: double.infinity,
                color: Colors.redAccent.withValues(alpha: 0.15),
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: const Text(
                  '⚠  CRITICAL — HURRY',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
              ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _ManualHeader('BOMB DEFUSAL MANUAL'),
                  const SizedBox(height: 4),
                  Text(
                    'Puzzle Code: ${puzzle.puzzleCode}  •  Level ${puzzle.level}',
                    style: const TextStyle(
                      color: Colors.white38,
                      fontSize: 13,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _ManualHeader('MECHANIC — ${puzzle.mechanic.name.toUpperCase()}'),
                  const SizedBox(height: 16),
                  ...puzzle.manualSteps.asMap().entries.map((entry) {
                    return _ManualStep(
                      stepNumber: entry.key + 1,
                      text: entry.value,
                    );
                  }),
                  const SizedBox(height: 32),
                  const Divider(color: Colors.white12),
                  const SizedBox(height: 16),
                  _ManualHeader('GENERAL RULES'),
                  const SizedBox(height: 12),
                  const _ManualRuleItem(
                    'Describe steps to the Deaf player, who will describe the '
                    'bomb back to you so you can cross-reference with this manual.',
                  ),
                  const _ManualRuleItem(
                    'Tell the Blind player which numbered zone to press. '
                    'Zones are numbered left-to-right, top-to-bottom.',
                  ),
                  const _ManualRuleItem(
                    'Never say "yes" or "no" unless your teammate asks a direct '
                    'closed question — stray words waste precious seconds.',
                  ),
                  const _ManualRuleItem(
                    'If the Deaf player reports a color you do not expect from '
                    'this page, re-read the Puzzle Code aloud to confirm all '
                    'devices share the same seed.',
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ManualHeader extends StatelessWidget {
  final String text;
  const _ManualHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.amberAccent,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.4,
        fontSize: 13,
      ),
    );
  }
}

class _ManualStep extends StatelessWidget {
  final int stepNumber;
  final String text;
  const _ManualStep({required this.stepNumber, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.amberAccent),
              shape: BoxShape.circle,
            ),
            child: Text(
              '$stepNumber',
              style: const TextStyle(
                  color: Colors.amberAccent,
                  fontSize: 13,
                  fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                height: 1.55,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ManualRuleItem extends StatelessWidget {
  final String text;
  const _ManualRuleItem(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('›  ', style: TextStyle(color: Colors.white38, fontSize: 16)),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white54,
                height: 1.5,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
