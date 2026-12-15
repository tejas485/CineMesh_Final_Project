// lib/services/kaggle_storage_service.dart
import 'package:shared_preferences/shared_preferences.dart';

class KaggleStorageService {
  static const String _keyUsername = "secure_kaggle_username";
  static const String _keyApiKey = "secure_kaggle_api_key";

  /// Persists configurations to device flash memory blocks permanently
  static Future<void> saveCredentials(String username, String apiKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUsername, username.trim());
    await prefs.setString(_keyApiKey, apiKey.trim());
  }

  /// Auto-fetches saved parameters behind the scenes for one-click launches
  static Future<Map<String, String?>> getCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      "username": prefs.getString(_keyUsername),
      "apiKey": prefs.getString(_keyApiKey),
    };
  }

  /// Checks if the setup phase is complete
  static Future<bool> hasCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final user = prefs.getString(_keyUsername);
    final key = prefs.getString(_keyApiKey);
    return user != null && key != null && user.isNotEmpty && key.isNotEmpty;
  }
}
