import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Drives the per-game countdown. Started by RoleScreen when a puzzle
/// loads, stopped on defuse/explosion.
class CountdownNotifier extends StateNotifier<int> {
  Timer? _timer;
  final void Function()? onExpired;

  CountdownNotifier({this.onExpired}) : super(0);

  void start(int seconds) {
    _timer?.cancel();
    state = seconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (state <= 0) {
        t.cancel();
        onExpired?.call();
        return;
      }
      state = state - 1;
      if (state <= 0) {
        t.cancel();
        onExpired?.call();
      }
    });
  }

  void stop() {
    _timer?.cancel();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final countdownProvider = StateNotifierProvider.autoDispose<CountdownNotifier, int>((ref) {
  return CountdownNotifier();
});
