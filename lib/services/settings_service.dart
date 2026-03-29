import 'package:shared_preferences/shared_preferences.dart';

// Geliştirici: Mustafa Karaosman (mkmusti@gmail.com)
// Paket: com.karaosman.geometri_olcer

class SettingsService {
  static const String _keyHeight = 'user_height';
  static const String _keyDarkMode = 'is_dark_mode';
  static const String _keyLanguage = 'app_language';

  // Yüksekliği Kaydet
  static Future<void> saveHeight(double height) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyHeight, height);
  }

  // Yüksekliği Oku
  static Future<double> getHeight() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_keyHeight) ?? 1.70; // Varsayılan 1.70m
  }

  // Tema Tercihini Kaydet
  static Future<void> saveTheme(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDarkMode, isDark);
  }

  // Tema Tercihini Oku
  static Future<bool> getTheme() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyDarkMode) ?? true; // Varsayılan Dark
  }

  // Dil Tercihini Kaydet
  static Future<void> saveLanguage(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLanguage, lang);
  }

  // Dil Tercihini Oku
  static Future<String> getLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLanguage) ?? 'tr'; // Varsayılan Türkçe
  }
}