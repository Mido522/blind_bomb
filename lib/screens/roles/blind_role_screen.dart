import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/bomb_puzzle.dart';
import '../../models/enums.dart';
import '../../providers/app_providers.dart';
import '../../services/sound_service.dart';
import '../../utils/constants.dart';

/// The Blind player's screen: almost entirely black, with large unlabeled
/// touch zones. They cannot read color names or instructions — only feel
/// vibration pulses and hear short cues — so they must rely on the Deaf
/// and Mute players talking them through each action out loud.
class BlindRoleScreen extends ConsumerWidget {
  final BombPuzzle puzzle;
  final int secondsLeft;
  final bool critical;

  const BlindRoleScreen({
    super.key,
    required this.puzzle,
    required this.secondsLeft,
    required this.critical,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sound = ref.read(soundServiceProvider);
    final activeNotifier = ref.read(activeGameProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'BLIND  •  $secondsLeft s',
                style: TextStyle(
                  color: critical ? Colors.redAccent : Colors.white24,
                  fontSize: 14,
                  letterSpacing: 2,
                ),
              ),
            ),
            Expanded(
              child: _buildInteraction(context, sound, activeNotifier),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInteraction(
      BuildContext context, SoundService sound, ActiveGameNotifier notifier) {
    // Wires / buttons / switches all map onto the same "blind grid" of
    // large unlabeled zones; the player presses whichever position their
    // sighted teammates call out (e.g. "second from the left").
    final int zoneCount = puzzle.wires.isNotEmpty
        ? puzzle.wires.length
        : puzzle.buttons.isNotEmpty
            ? puzzle.buttons.length
            : puzzle.switches.isNotEmpty
                ? puzzle.switches.length
                : 4;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        itemCount: zoneCount,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemBuilder: (context, i) {
          return _BlindZone(
            label: '${i + 1}',
            onTap: () async {
              await sound.vibrateShort();
              if (puzzle.wires.isNotEmpty) {
                await sound.playWireCut(AppConstants.sfxWireCut);
                notifier.cutWire(i);
              } else if (puzzle.buttons.isNotEmpty) {
                await sound.playClick(AppConstants.sfxClick);
                notifier.resolveButton(i);
              } else if (puzzle.switches.isNotEmpty) {
                await sound.playClick(AppConstants.sfxClick);
                notifier.toggleSwitch(i);
              } else if (puzzle.sequence != null) {
                await sound.playClick(AppConstants.sfxClick);
                notifier.pressSequencePad(i);
              }
            },
          );
        },
      ),
    );
  }
}

class _BlindZone extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _BlindZone({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF050505),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white10, width: 1),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: const TextStyle(color: Colors.white12, fontSize: 22),
          ),
        ),
      ),
    );
  }
}
