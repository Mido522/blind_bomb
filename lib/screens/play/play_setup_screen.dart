import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/enums.dart';
import '../../providers/app_providers.dart';
import '../../services/bomb_generator.dart';
import '../../utils/constants.dart';
import '../roles/role_router_screen.dart';

class PlaySetupScreen extends ConsumerStatefulWidget {
  const PlaySetupScreen({super.key});

  @override
  ConsumerState<PlaySetupScreen> createState() => _PlaySetupScreenState();
}

class _PlaySetupScreenState extends ConsumerState<PlaySetupScreen> {
  late final TextEditingController _codeController;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController(text: ref.read(gameSetupProvider).puzzleCode);
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final setup = ref.watch(gameSetupProvider);
    final notifier = ref.read(gameSetupProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Play')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Your Role', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            Row(
              children: PlayerRole.values.map((role) {
                final selected = setup.role == role;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(role.label),
                      selected: selected,
                      onSelected: (_) => notifier.setRole(role),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                );
              }).toList(),
            ),
            if (setup.role != null) ...[
              const SizedBox(height: 8),
              Text(
                setup.role!.description,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white60),
              ),
            ],
            const SizedBox(height: 28),
            Text('Level', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(AppConstants.maxLevel, (i) {
                final level = i + 1;
                final selected = setup.level == level;
                return ChoiceChip(
                  label: Text('$level'),
                  selected: selected,
                  onSelected: (_) => notifier.setLevel(level),
                );
              }),
            ),
            const SizedBox(height: 28),
            Text('Puzzle Code', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              'One player generates a code and reads it aloud. Everyone enters the exact same Level + Code.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white60),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _codeController,
                    textCapitalization: TextCapitalization.characters,
                    maxLength: AppConstants.puzzleCodeLength,
                    decoration: const InputDecoration(
                      hintText: 'e.g. A7F2',
                      counterText: '',
                    ),
                    style: const TextStyle(letterSpacing: 4, fontWeight: FontWeight.bold),
                    onChanged: notifier.setPuzzleCode,
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.filledTonal(
                  tooltip: 'Generate random code (host only)',
                  onPressed: () {
                    final code = BombGenerator.generateRandomPuzzleCode();
                    _codeController.text = code;
                    notifier.setPuzzleCode(code);
                  },
                  icon: const Icon(Icons.casino_rounded),
                ),
              ],
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: setup.isValid
                  ? () {
                      ref.read(activeGameProvider.notifier).startGame(
                            level: setup.level,
                            puzzleCode: setup.puzzleCode,
                          );
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => RoleRouterScreen(role: setup.role!),
                        ),
                      );
                    }
                  : null,
              child: const Text('START GAME'),
            ),
          ],
        ),
      ),
    );
  }
}
