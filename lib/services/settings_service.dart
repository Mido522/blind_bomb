import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

/// Thin wrapper around SharedPreferences for all user settings.
/// Repository pattern: providers depend on this, never on
/// SharedPreferences directly.
class SettingsService {
  final SharedPreferences _prefs;
  SettingsService(this._prefs);

  static Future<SettingsService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return SettingsService(prefs);
  }

  double get musicVolume => _prefs.getDouble(AppConstants.prefMusicVolume) ?? 0.6;
  Future<void> setMusicVolume(double v) => _prefs.setDouble(AppConstants.prefMusicVolume, v);

  double get soundVolume => _prefs.getDouble(AppConstants.prefSoundVolume) ?? 0.8;
  Future<void> setSoundVolume(double v) => _prefs.setDouble(AppConstants.prefSoundVolume, v);

  bool get vibrationEnabled => _prefs.getBool(AppConstants.prefVibration) ?? true;
  Future<void> setVibrationEnabled(bool v) => _prefs.setBool(AppConstants.prefVibration, v);

  bool get darkMode => _prefs.getBool(AppConstants.prefDarkMode) ?? true;
  Future<void> setDarkMode(bool v) => _prefs.setBool(AppConstants.prefDarkMode, v);

  String get languageCode => _prefs.getString(AppConstants.prefLanguage) ?? 'en';
  Future<void> setLanguageCode(String v) => _prefs.setString(AppConstants.prefLanguage, v);
}
