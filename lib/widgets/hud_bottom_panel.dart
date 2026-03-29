// lib/widgets/hud_bottom_panel.dart
// Geliştirici: Mustafa Karaosman (mkmusti@gmail.com)
// Özellik: HUD Alt Kontrol Paneli ve Hatasız Navigasyon

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../screens/settings_screen.dart';
import '../screens/unit_converter_screen.dart';
import '../viewmodels/measurement_viewmodel.dart';
import '../models/measurement_mode.dart';
import '../services/translation_service.dart'; // ✅ Eklendi
import '../utils/app_constants.dart';

class HudBottomPanel extends StatelessWidget {
  final String lang; // ✅ EKLENDİ

  const HudBottomPanel({
    super.key,
    required this.lang, // ✅ EKLENDİ
  });

  String t(String key) => AppTranslations.t(key, lang);

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MeasurementViewModel>();

    return Container(
      height: 95,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.9),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // 1. 3D MODU
          _navItem(
            icon: Icons.view_in_ar_rounded,
            label: "3D",
            onTap: () {
              // MeasureScreen üzerindeki tetikleyici buraya bağlanabilir
            },
          ),

          // 2. AÇI ÖLÇÜMÜ
          _navItem(
            icon: Icons.architecture,
            label: t('menu_angle'),
            isActive: vm.activeMode == MeasurementMode.angle,
            onTap: () => vm.setMode(MeasurementMode.angle),
          ),

          // 3. GPS ÖLÇÜMÜ
          _navItem(
            icon: Icons.location_on_rounded,
            label: "GPS",
            isActive: vm.activeMode == MeasurementMode.gps,
            onTap: () => vm.setMode(MeasurementMode.gps),
          ),

          // 4. BİRİM ÇEVİRİCİ (Parametre hatası düzeltildi)
          _navItem(
            icon: Icons.published_with_changes_rounded,
            label: "Unit",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => UnitConverterScreen(lang: lang)),
              );
            },
          ),

          // 5. AYARLAR (Parametre hatası düzeltildi)
          _navItem(
            icon: Icons.settings_rounded,
            label: t('menu_settings'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SettingsScreen(
                    height: vm.userHeight,
                    isDarkMode: true,
                    language: lang,
                    onThemeChanged: (bool val) => debugPrint("Tema: $val"),
                    onLanguageChanged: (String l) => debugPrint("Dil: $l"),
                    onHeightChanged: (double h) => vm.updateHeight(h),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _navItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive ? AppConstants.tealAccent : Colors.white54,
              size: 26,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isActive ? AppConstants.tealAccent : Colors.white38,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}