// lib/widgets/app_navigation_bar.dart
// Geliştirici: Mustafa Karaosman (mkmusti@gmail.com)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/measurement_viewmodel.dart';
import '../screens/angle_measure_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/unit_converter_screen.dart';
import '../screens/metal_detector_screen.dart';
import '../screens/tachometer_screen.dart';
import '../screens/biometric_screen.dart';
import '../screens/environmental_screen.dart';
import '../screens/physics_screen.dart';
import '../screens/calibration_screen.dart';
import '../screens/history_screen.dart';
import '../services/camera_service.dart';
import '../services/translation_service.dart'; // ✅ Eklendi
import '../utils/app_constants.dart';

class AppNavigationBar extends StatelessWidget {
  final String lang; // ✅ Eklendi
  final bool isDarkMode; // ✅ Eklendi
  final Function(bool) onThemeChanged; // ✅ Eklendi
  final Function(String) onLanguageChanged; // ✅ Eklendi

  const AppNavigationBar({
    super.key,
    required this.lang,
    required this.isDarkMode,
    required this.onThemeChanged,
    required this.onLanguageChanged,
  });

  // Çeviri yardımcısı
  String t(String key) => AppTranslations.t(key, lang);

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MeasurementViewModel>();
    final cameraService = CameraService();

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        // withOpacity yerine withValues kullanıldı
        color: Colors.black.withValues(alpha: 0.92),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(35)),
        border: Border.all(color: Colors.white10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 20,
            spreadRadius: 5,
          )
        ],
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              const SizedBox(width: 15),

              _NavItem(
                icon: Icons.history_rounded,
                label: t('his_title'),
                onTap: () => Navigator.push(context, MaterialPageRoute(
                    builder: (c) => HistoryScreen(lang: lang) // ✅ lang eklendi
                )),
              ),

              _NavItem(
                icon: Icons.vibration_rounded,
                label: t('cal_title'),
                onTap: () => Navigator.push(context, MaterialPageRoute(
                    builder: (c) => CalibrationScreen(lang: lang) // ✅ lang eklendi
                )),
              ),

              _NavItem(
                icon: Icons.architecture_rounded,
                label: t('menu_angle'),
                onTap: () => Navigator.push(context, MaterialPageRoute(
                    builder: (c) => AngleMeasureScreen(lang: lang) // ✅ lang eklendi
                )),
              ),

              _NavItem(
                icon: Icons.speed_rounded,
                label: t('menu_rpm'),
                onTap: () {
                  final cam = cameraService.selectedCamera;
                  if (cam != null) {
                    Navigator.push(context, MaterialPageRoute(
                        builder: (c) => TachometerScreen(camera: cam, lang: lang) // ✅ lang eklendi
                    ));
                  } else {
                    _showError(context, lang == 'tr' ? "Kamera bulunamadı!" : "Camera not found!");
                  }
                },
              ),

              _NavItem(
                icon: Icons.favorite_rounded,
                label: t('menu_heart'),
                onTap: () {
                  final cam = cameraService.selectedCamera;
                  if (cam != null) {
                    Navigator.push(context, MaterialPageRoute(
                        builder: (c) => BiometricScreen(camera: cam, lang: lang) // ✅ lang eklendi
                    ));
                  } else {
                    _showError(context, lang == 'tr' ? "Kamera bulunamadı!" : "Camera not found!");
                  }
                },
              ),

              _NavItem(
                icon: Icons.radar_rounded,
                label: t('menu_metal'),
                onTap: () => Navigator.push(context, MaterialPageRoute(
                    builder: (c) => MetalDetectorScreen(lang: lang) // ✅ lang eklendi
                )),
              ),

              _NavItem(
                icon: Icons.graphic_eq_rounded,
                label: t('menu_audio'),
                onTap: () => Navigator.push(context, MaterialPageRoute(
                    builder: (c) => EnvironmentalScreen(lang: lang) // ✅ lang eklendi
                )),
              ),

              _NavItem(
                icon: Icons.vibration_rounded,
                label: t('menu_vibration'),
                onTap: () => Navigator.push(context, MaterialPageRoute(
                    builder: (c) => PhysicsScreen(lang: lang) // ✅ lang eklendi
                )),
              ),

              _NavItem(
                icon: Icons.sync_alt_rounded,
                label: t('menu_settings'), // Çevirici başlığı translations dosyasında kontrol edilmeli
                onTap: () => Navigator.push(context, MaterialPageRoute(
                    builder: (c) => UnitConverterScreen(lang: lang) // ✅ lang eklendi
                )),
              ),

              _NavItem(
                icon: Icons.settings_suggest_rounded,
                label: t('menu_settings'),
                onTap: () => Navigator.push(context, MaterialPageRoute(
                  builder: (c) => SettingsScreen(
                    height: vm.userHeight,
                    isDarkMode: isDarkMode,
                    language: lang,
                    onThemeChanged: onThemeChanged,
                    onLanguageChanged: onLanguageChanged,
                    onHeightChanged: (h) => vm.updateHeight(h),
                  ),
                )),
              ),
              const SizedBox(width: 15),
            ],
          ),
        ),
      ),
    );
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isActive;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 75,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive ? AppConstants.tealAccent : Colors.white54,
              size: 24,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isActive ? AppConstants.tealAccent : Colors.white38,
                fontSize: 10,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}