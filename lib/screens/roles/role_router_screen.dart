import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/enums.dart';
import '../../providers/app_providers.dart';
import '../../providers/countdown_provider.dart';
import '../../utils/constants.dart';
import '../result/explosion_screen.dart';
import '../result/victory_screen.dart';
import 'blind_role_screen.dart';
import 'deaf_role_screen.dart';
import 'mute_role_screen.dart';

/// Watches the active puzzle's evaluated [GameStatus] and the shared
/// countdown, then routes to the correct role UI or to a result screen.
/// This is the single place that decides "game over", so every role
/// screen can stay focused purely on its own interaction surface.
class RoleRouterScreen extends ConsumerStatefulWidget {
  final PlayerRole role;
  const RoleRouterScreen({super.key, required this.role});

  @override
  ConsumerState<RoleRouterScreen> createState() => _RoleRouterScreenState();
}

class _RoleRouterScreenState extends ConsumerState<RoleRouterScreen> {
  bool _started = false;
  bool _navigatedAway = false;

  @override
  Widget build(BuildContext context) {
    final puzzle = ref.watch(activeGameProvider);
    final secondsLeft = ref.watch(countdownProvider);

    if (puzzle == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!_started) {
      _started = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(countdownProvider.notifier).start(puzzle.timeLimitSeconds);
      });
    }

    final status = puzzle.evaluate();

    if (status != GameStatus.inProgress && !_navigatedAway) {
      _navigatedAway = true;
      ref.read(countdownProvider.notifier).stop();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => status == GameStatus.defused
                ? const VictoryScreen()
                : const ExplosionScreen(),
          ),
        );
      });
    }

    if (secondsLeft <= 0 && !_navigatedAway) {
      _navigatedAway = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const ExplosionScreen()),
        );
      });
    }

    final critical = secondsLeft <= AppConstants.criticalThresholdSeconds;

    switch (widget.role) {
      case PlayerRole.blind:
        return BlindRoleScreen(puzzle: puzzle, secondsLeft: secondsLeft, critical: critical);
      case PlayerRole.deaf:
        return DeafRoleScreen(puzzle: puzzle, secondsLeft: secondsLeft, critical: critical);
      case PlayerRole.mute:
        return MuteRoleScreen(puzzle: puzzle, secondsLeft: secondsLeft, critical: critical);
    }
  }
}
