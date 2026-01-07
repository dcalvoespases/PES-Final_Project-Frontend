import 'package:shared_preferences/shared_preferences.dart';

class ChatSettings {
  static const String _keySound = 'chat_sound_enabled';
  static const String _keyVibration = 'chat_vibration_enabled';
  static const String _keyNotifications = 'chat_notifications_enabled';

  static bool soundEnabled = true;
  static bool vibrationEnabled = true;
  static bool notificationsEnabled = true;

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    soundEnabled = prefs.getBool(_keySound) ?? true;
    vibrationEnabled = prefs.getBool(_keyVibration) ?? true;
    notificationsEnabled = prefs.getBool(_keyNotifications) ?? true;
  }

  static Future<void> setSound(bool enabled) async {
    soundEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keySound, enabled);
  }

  static Future<void> setVibration(bool enabled) async {
    vibrationEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyVibration, enabled);
  }

  static Future<void> setNotifications(bool enabled) async {
    notificationsEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyNotifications, enabled);
  }
}
