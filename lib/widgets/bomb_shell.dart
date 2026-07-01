import 'package:flutter/material.dart';

/// A reusable frame that pulses red faster as [secondsLeft] drops below
/// [criticalThreshold], giving every role screen the same "ticking bomb"
/// visual identity without duplicating animation code.
class BombShell extends StatefulWidget {
  final Widget child;
  final int secondsLeft;
  final int criticalThreshold;

  const BombShell({
    super.key,
    required this.child,
    required this.secondsLeft,
    this.criticalThreshold = 15,
  });

  @override
  State<BombShell> createState() => _BombShellState();
}

class _BombShellState extends State<BombShell> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant BombShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    final critical = widget.secondsLeft <= widget.criticalThreshold;
    _controller.duration = Duration(milliseconds: critical ? 280 : 900);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final critical = widget.secondsLeft <= widget.criticalThreshold;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final glow = critical ? _controller.value : _controller.value * 0.3;
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Color.lerp(Colors.redAccent.withValues(alpha: 0.2),
                  Colors.redAccent, glow)!,
              width: critical ? 4 : 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.redAccent.withValues(alpha: glow * 0.5),
                blurRadius: 24,
                spreadRadius: critical ? 4 : 1,
              ),
            ],
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
