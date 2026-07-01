import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_providers.dart';
import '../../services/sound_service.dart';
import '../../utils/constants.dart';

class ExplosionScreen extends ConsumerStatefulWidget {
  const ExplosionScreen({super.key});

  @override
  ConsumerState<ExplosionScreen> createState() => _ExplosionScreenState();
}

class _ExplosionScreenState extends ConsumerState<ExplosionScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
    _pulse = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final sound = ref.read(soundServiceProvider);
      sound.vibrateExplosionWarning();
      sound.playExplosion(AppConstants.sfxExplosion);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: Color.lerp(
              const Color(0xFF1A0000), const Color(0xFF5A0000), _pulse.value),
          body: child,
        );
      },
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.4, end: 1.0),
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.elasticOut,
                  builder: (ctx, v, child) => Transform.scale(scale: v, child: child),
                  child: const Icon(Icons.local_fire_department_rounded,
                      color: Colors.orangeAccent, size: 110),
                ),
                const SizedBox(height: 24),
                const Text(
                  'BOOM',
                  style: TextStyle(
                    color: Colors.orangeAccent,
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 8,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'The bomb exploded.\nBetter luck next time.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, height: 1.5),
                ),
                const SizedBox(height: 48),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ElevatedButton.icon(
                      icon: const Icon(Icons.replay_rounded),
                      label: const Text('Try Again'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orangeAccent,
                        foregroundColor: Colors.black,
                      ),
                      onPressed: () {
                        ref.read(activeGameProvider.notifier).reset();
                        Navigator.of(context).popUntil((route) => route.isFirst);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
