import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _crisisTextKey = 'crisis_text';
  static const String _shakeSensitivityKey = 'shake_sensitivity';
  static const String _vibrationEnabledKey = 'vibration_enabled';
  static const String _emergencyPhoneKey = 'emergency_phone';
  static const String _breathingPatternKey = 'breathing_pattern';
  static const String _animatedBackgroundKey = 'animated_background';

  static const String defaultCrisisText =
      "Şu an panik atak geçiriyorum. Lütfen sakin kalmama yardımcı olun. Kalabalık olmayan bir yere geçmemi sağlayın.";

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  String get crisisText => _prefs.getString(_crisisTextKey) ?? defaultCrisisText;
  Future<void> setCrisisText(String value) => _prefs.setString(_crisisTextKey, value);

  double get shakeSensitivity => _prefs.getDouble(_shakeSensitivityKey) ?? 15.0;
  Future<void> setShakeSensitivity(double value) => _prefs.setDouble(_shakeSensitivityKey, value);

  bool get vibrationEnabled => _prefs.getBool(_vibrationEnabledKey) ?? true;
  Future<void> setVibrationEnabled(bool value) => _prefs.setBool(_vibrationEnabledKey, value);

  String get emergencyPhone => _prefs.getString(_emergencyPhoneKey) ?? "";
  Future<void> setEmergencyPhone(String value) => _prefs.setString(_emergencyPhoneKey, value);

  String get breathingPattern => _prefs.getString(_breathingPatternKey) ?? "p478";
  Future<void> setBreathingPattern(String value) => _prefs.setString(_breathingPatternKey, value);

  bool get animatedBackground => _prefs.getBool(_animatedBackgroundKey) ?? true;
  Future<void> setAnimatedBackground(bool value) => _prefs.setBool(_animatedBackgroundKey, value);
}
