import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const _pinEnabledKey = "pin_enabled";
  static const _pinKey = "pin_code";
  static const _remindersEnabledKey = "reminders_enabled";

  Future<void> setPinEnabled(bool enabled) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setBool(_pinEnabledKey, enabled);
  }

  Future<bool> isPinEnabled() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getBool(_pinEnabledKey) ?? false;
  }

  Future<void> setPin(String pin) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_pinKey, pin);
  }

  Future<String?> getPin() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(_pinKey);
  }

  // Reminders
  Future<void> setRemindersEnabled(bool enabled) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setBool(_remindersEnabledKey, enabled);
  }

  Future<bool> isRemindersEnabled() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getBool(_remindersEnabledKey) ?? true; // Default to true
  }

  Future<void> clearAll() async {
    final sp = await SharedPreferences.getInstance();
    await sp.clear();
  }
}
