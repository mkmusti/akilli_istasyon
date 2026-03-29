// lib/screens/settings_screen.dart
// Sürüm: 1.0.9 - Tüm Parametre Hataları Giderildi ve Modernize Edildi

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'help_screen.dart';
import 'about_screen.dart';
import 'feedback_screen.dart';
import 'calibration_screen.dart';
import 'history_screen.dart';
import '../services/translation_service.dart';

class SettingsScreen extends StatefulWidget {
  final double height;
  final bool isDarkMode;
  final String language;
  final Function(bool) onThemeChanged;
  final Function(String) onLanguageChanged;
  final Function(double) onHeightChanged;

  const SettingsScreen({
    super.key,
    required this.height,
    required this.isDarkMode,
    required this.language,
    required this.onThemeChanged,
    required this.onLanguageChanged,
    required this.onHeightChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late double _currentHeight;

  // Çeviri yardımcısı
  String t(String key) => AppTranslations.t(key, widget.language);

  @override
  void initState() {
    super.initState();
    _currentHeight = widget.height;
  }

  // ✅ VERİ KAYDETME FONKSİYONLARI
  Future<void> _saveHeight(double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('user_height', value);
  }

  Future<void> _saveTheme(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_dark_mode', isDark);
  }

  Future<void> _saveLanguage(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_language', lang);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(t('menu_settings').toUpperCase(), style: const TextStyle(letterSpacing: 1.5, fontSize: 16)),
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 1. FİZİKSEL PARAMETRELER
          _buildSectionHeader(t('st_phys_params')),
          Card(
            color: Colors.white.withValues(alpha: 0.05), // ✅ withOpacity -> withValues
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(t('st_height'), style: const TextStyle(color: Colors.white70)),
                      Text(
                        "${_currentHeight.toStringAsFixed(2)} m",
                        style: const TextStyle(color: Colors.tealAccent, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  Slider(
                    value: _currentHeight,
                    min: 0.1,
                    max: 2.5,
                    divisions: 24,
                    activeColor: Colors.tealAccent,
                    onChanged: (value) {
                      setState(() => _currentHeight = value);
                      widget.onHeightChanged(value);
                    },
                    onChangeEnd: (value) async {
                      await _saveHeight(value);
                    },
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // ✅ SİSTEM VE ARAÇLAR (Hataların çözüldüğü bölüm)
          _buildSectionHeader(t('st_support_info')),
          _buildSettingsTile(
            title: t('cal_title'),
            subtitle: widget.language == 'tr' ? "Hassasiyet ve sapma ayarlarını sıfırla" : "Reset sensitivity and offset settings",
            trailing: const Icon(Icons.vibration_rounded, color: Colors.tealAccent),
            onTap: () => Navigator.push(context, MaterialPageRoute(
              builder: (context) => CalibrationScreen(lang: widget.language), // ✅ HATA 125 ÇÖZÜLDÜ
            )),
          ),
          _buildSettingsTile(
            title: t('his_title'),
            subtitle: widget.language == 'tr' ? "Kaydedilen verileri incele ve yönet" : "Review and manage saved data",
            trailing: const Icon(Icons.history_rounded, color: Colors.tealAccent),
            onTap: () => Navigator.push(context, MaterialPageRoute(
              builder: (context) => HistoryScreen(lang: widget.language), // ✅ HATA 133 ÇÖZÜLDÜ
            )),
          ),

          const SizedBox(height: 20),
          _buildSectionHeader(t('st_view_lang')),

          _buildSettingsTile(
            title: t('dr_theme'),
            trailing: Switch(
              value: widget.isDarkMode,
              activeColor: Colors.tealAccent,
              onChanged: (value) async {
                widget.onThemeChanged(value);
                await _saveTheme(value);
              },
            ),
          ),

          _buildSettingsTile(
            title: t('st_lang_title'),
            subtitle: widget.language == 'tr' ? "Türkçe" : "English",
            trailing: const Icon(Icons.language, color: Colors.white38),
            onTap: () async {
              String newLang = widget.language == 'tr' ? 'en' : 'tr';
              widget.onLanguageChanged(newLang);
              await _saveLanguage(newLang);
            },
          ),

          const SizedBox(height: 20),
          _buildSectionHeader(t('st_support_info')),

          _buildSettingsTile(
            title: t('hlp_title'),
            subtitle: t('hlp_intro'),
            trailing: const Icon(Icons.help_outline, color: Colors.tealAccent),
            onTap: () => Navigator.push(context, MaterialPageRoute(
              builder: (context) => HelpScreen(lang: widget.language),
            )),
          ),

          _buildSettingsTile(
            title: t('dr_feedback'),
            subtitle: t('fb_hint'),
            trailing: const Icon(Icons.feedback_outlined, color: Colors.tealAccent),
            onTap: () => Navigator.push(context, MaterialPageRoute(
              builder: (context) => FeedbackScreen(lang: widget.language),
            )),
          ),

          _buildSettingsTile(
            title: t('dr_about'),
            subtitle: "${t('ab_ver')}: 1.0.9",
            trailing: const Icon(Icons.info_outline, color: Colors.tealAccent),
            onTap: () => Navigator.push(context, MaterialPageRoute(
              builder: (context) => AboutScreen(lang: widget.language),
            )),
          ),

          const SizedBox(height: 30),
          Center(
            child: Text(
              "${t('app_title')} v1.0.9\ncom.karaosman.geometri_olcer",
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white12, fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(title, style: const TextStyle(color: Colors.tealAccent, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildSettingsTile({required String title, String? subtitle, required Widget trailing, VoidCallback? onTap}) {
    return Card(
      color: Colors.white.withValues(alpha: 0.05), // ✅ withValues modernizasyonu
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 14)),
        subtitle: subtitle != null ? Text(subtitle, style: const TextStyle(color: Colors.white38, fontSize: 12)) : null,
        trailing: trailing,
        onTap: onTap,
      ),
    );
  }
}