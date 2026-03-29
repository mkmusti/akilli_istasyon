// lib/widgets/hud_top_bar.dart
// Geliştirici: Mustafa Karaosman (mkmusti@gmail.com)
// Özellik: Sensör Verileri ve Crosshair Mesafe Göstergesi (HUD)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/measurement_mode.dart';
import '../viewmodels/measurement_viewmodel.dart';
import '../utils/app_constants.dart';
import '../services/translation_service.dart'; // ✅ Eklendi

class HudTopBar extends StatelessWidget {
  final double pitch;
  final double roll;
  final double heading;
  final double distance;
  final String lang; // ✅ Eklendi: Hata çözüm parametresi

  const HudTopBar({
    super.key,
    required this.pitch,
    required this.roll,
    required this.heading,
    required this.distance,
    required this.lang, // ✅ Eklendi
  });

  // Çeviri yardımcısı
  String t(String key) => AppTranslations.t(key, lang);

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MeasurementViewModel>();
    final isCrosshairActive = vm.isCrosshairActive;
    final crosshairDistance = vm.crosshairDistance;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        // withOpacity -> withValues modernizasyonu
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        border: Border.all(
            color: isCrosshairActive
                ? AppConstants.tealAccent.withValues(alpha: 0.6)
                : AppConstants.tealAccent.withValues(alpha: 0.3)
        ),
        boxShadow: [
          if (isCrosshairActive)
            BoxShadow(
              color: AppConstants.tealAccent.withValues(alpha: 0.2),
              blurRadius: 20,
              spreadRadius: 2,
            ),
        ],
      ),
      child: Column(
        children: [
          // Üst satır: Crosshair durumu ve mesafe
          if (isCrosshairActive)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppConstants.tealAccent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
                border: Border.all(color: AppConstants.tealAccent),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.my_location, color: AppConstants.tealAccent, size: 14),
                  const SizedBox(width: 8),
                  Text(
                    '${lang == 'tr' ? "HEDEF MESAFE" : "TARGET DIST"}: ${AppConstants.formatDistance(crosshairDistance)}',
                    style: const TextStyle(
                      color: AppConstants.tealAccent,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),

          // Sensör verileri satırı
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _sensor("Pitch", pitch),
              _sensor("Roll", roll),
              _sensor("Heading", heading),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    lang == 'tr' ? "Mesafe" : "Dist",
                    style: TextStyle(
                      color: isCrosshairActive ? AppConstants.tealAccent : Colors.white70,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isCrosshairActive && crosshairDistance > 0
                        ? AppConstants.formatDistance(crosshairDistance)
                        : (distance.isFinite && distance > 0
                        ? AppConstants.formatDistance(distance)
                        : "---"),
                    style: const TextStyle(
                      color: AppConstants.tealAccent,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ],
          ),

          const Divider(color: Colors.white24, height: 20),

          // Alt satır: Mod ve nokta sayısı
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    if (isCrosshairActive)
                      const Icon(Icons.my_location, color: AppConstants.tealAccent, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      vm.activeMode.displayName.toUpperCase(),
                      style: const TextStyle(
                        color: AppConstants.tealAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isCrosshairActive
                      ? AppConstants.tealAccent.withValues(alpha: 0.2)
                      : AppConstants.tealAccent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppConstants.tealAccent),
                ),
                child: Text(
                  "${vm.capturedPoints.length}/${vm.activeMode.requiredPoints}",
                  style: const TextStyle(
                    color: AppConstants.tealAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sensor(String label, double val) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10)),
      const SizedBox(height: 2),
      Text(
        val.isNaN ? "---" : val.toStringAsFixed(1),
        style: const TextStyle(color: AppConstants.tealAccent, fontSize: 13, fontWeight: FontWeight.bold),
      ),
    ],
  );
}