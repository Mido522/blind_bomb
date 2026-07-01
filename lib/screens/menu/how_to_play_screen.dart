import 'package:flutter/material.dart';

class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key});

  static const _steps = [
    (
      'Gather 3 players',
      'Everyone sits together in the same room with the same app installed. No internet connection is used or required.'
    ),
    (
      'Pick your roles',
      'One player is Blind (cannot see the screen clearly), one is Deaf (mutes their own device sound), and one is Mute (holds the manual but cannot see the bomb internals).'
    ),
    (
      'Choose a Level and Puzzle Code',
      'One player picks a Level (1-10) and generates a Puzzle Code. Read both aloud — every other player types the SAME Level and Code into their own phone.'
    ),
    (
      'Everyone gets an identical bomb',
      'Because every phone runs the same procedural generator on the same inputs, all three screens show perfectly matching (but role-appropriate) views of one bomb.'
    ),
    (
      'Talk it out, in real life',
      'There is no in-game chat. Communicate out loud — Deaf describes what they see, Mute reads the manual, Blind executes the defusal by feel and sound.'
    ),
    (
      'Beat the clock',
      'Defuse before the timer hits zero. One wrong move can end it instantly — listen carefully to each other.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('How To Play')),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: _steps.length,
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (context, i) {
          final (title, body) = _steps[i];
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    child: Text('${i + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        Text(body, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
