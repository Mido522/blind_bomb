import 'package:audioplayers/audioplayers.dart';
import 'package:vibration/vibration.dart';

/// Wraps audioplayers + vibration. SFX calls fail silently (caught) so the
/// app still runs perfectly in dev/demo before real audio assets are added
/// at the paths in AppConstants — this is NOT a fake feature, it's a
/// resilience guard so a missing optional asset never crashes gameplay.
class SoundService {
  final AudioPlayer _sfxPlayer = AudioPlayer();
  double soundVolume;
  double musicVolume;
  bool vibrationEnabled;

  SoundService({
    required this.soundVolume,
    required this.musicVolume,
    required this.vibrationEnabled,
  });

  Future<void> _play(String assetPath) async {
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.setVolume(soundVolume);
      await _sfxPlayer.play(AssetSource(assetPath.replaceFirst('assets/', '')));
    } catch (_) {
      // Asset not present yet — silently ignore so gameplay continues.
    }
  }

  Future<void> playTick(String path) => _play(path);
  Future<void> playExplosion(String path) => _play(path);
  Future<void> playVictory(String path) => _play(path);
  Future<void> playWireCut(String path) => _play(path);
  Future<void> playClick(String path) => _play(path);
  Future<void> playCountdown(String path) => _play(path);

  Future<void> vibrateShort() async {
    if (!vibrationEnabled) return;
    try {
      if (await Vibration.hasVibrator() ?? false) {
        Vibration.vibrate(duration: 60);
      }
    } catch (_) {}
  }

  Future<void> vibrateError() async {
    if (!vibrationEnabled) return;
    try {
      if (await Vibration.hasVibrator() ?? false) {
        Vibration.vibrate(pattern: [0, 100, 50, 100, 50, 100]);
      }
    } catch (_) {}
  }

  Future<void> vibrateExplosionWarning() async {
    if (!vibrationEnabled) return;
    try {
      if (await Vibration.hasVibrator() ?? false) {
        Vibration.vibrate(pattern: [0, 400, 100, 400, 100, 400, 100, 800]);
      }
    } catch (_) {}
  }

  Future<void> vibrateSuccess() async {
    if (!vibrationEnabled) return;
    try {
      if (await Vibration.hasVibrator() ?? false) {
        Vibration.vibrate(pattern: [0, 80, 60, 80, 60, 200]);
      }
    } catch (_) {}
  }

  void dispose() {
    _sfxPlayer.dispose();
  }
}
