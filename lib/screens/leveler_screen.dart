// lib/ui/leveler_screen.dart
// Geliştirici: Mustafa Karaosman (mkmusti@gmail.com)
// Özellik: 2D Hassas Su Terazisi (Bubble Level) - Tam Yerelleştirme

import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../utils/app_constants.dart';
import '../services/translation_service.dart'; // ✅ EKLENDİ

class LevelerScreen extends StatefulWidget {
  final String lang; // ✅ EKLENDİ

  const LevelerScreen({super.key, required this.lang});

  @override
  State<LevelerScreen> createState() => _LevelerScreenState();
}

class _LevelerScreenState extends State<LevelerScreen> {
  double xAngle = 0; // Roll
  double yAngle = 0; // Pitch

  StreamSubscription? _accelSub;

  // Çeviri yardımcısı
  String t(String key) => AppTranslations.t(key, widget.lang);

  @override
  void initState() {
    super.initState();
    _startListening();
  }

  void _startListening() {
    _accelSub = accelerometerEvents.listen((AccelerometerEvent event) {
      if (!mounted) return;
      setState(() {
        // Radyanları dereceye çeviriyoruz
        // X ekseni (Roll)
        xAngle = atan2(event.x, sqrt(event.y * event.y + event.z * event.z)) * 180 / pi;
        // Y ekseni (Pitch)
        yAngle = atan2(event.y, sqrt(event.x * event.x + event.z * event.z)) * 180 / pi;
      });
    });
  }

  @override
  void dispose() {
    _accelSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ✅ AppConstants'tan açı toleransı kullanıldı
    bool isLevel = xAngle.abs() < AppConstants.minAngleThreshold &&
        yAngle.abs() < AppConstants.minAngleThreshold;

    return Scaffold(
      backgroundColor: AppConstants.darkBackground,
      appBar: AppBar(
        title: Text(t('menu_leveler')), // ✅ GÜNCELLENDİ
        backgroundColor: AppConstants.darkBackground,
        centerTitle: true,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Sayısal Veriler
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _infoData(widget.lang == 'tr' ? "X (Yanal)" : "X (Lateral)", xAngle),
              _infoData(widget.lang == 'tr' ? "Y (Dikey)" : "Y (Vertical)", yAngle),
            ],
          ),
          const SizedBox(height: 50),

          // Görsel Kabarcık Paneli
          Center(
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: isLevel
                        ? AppConstants.successColor
                        : Colors.white24,
                    width: 4
                ),
              ),
              child: Stack(
                children: [
                  // Hedef Çizgileri (Crosshair)
                  Center(child: Container(width: 2, height: 300, color: Colors.white10)),
                  Center(child: Container(width: 300, height: 2, color: Colors.white10)),
                  Center(child: Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white24)
                      )
                  )),

                  // HAREKETLİ KABARCIK (BUBBLE)
                  AnimatedAlign(
                    duration: const Duration(milliseconds: 50),
                    alignment: Alignment(
                        (xAngle / 15).clamp(-1.0, 1.0),
                        (yAngle / 15).clamp(-1.0, 1.0)
                    ),
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isLevel
                            ? AppConstants.successColor.withOpacity(0.8)
                            : AppConstants.tealAccent.withOpacity(0.5),
                        boxShadow: [
                          BoxShadow(
                            color: isLevel
                                ? AppConstants.successColor
                                : AppConstants.tealAccent,
                            blurRadius: 15,
                          )
                        ],
                      ),
                      child: const Center(
                        child: Icon(Icons.blur_on, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 50),
          Text(
            isLevel ? t('lvl_flat') : t('lvl_aligning'), // ✅ GÜNCELLENDİ
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isLevel
                    ? AppConstants.successColor
                    : Colors.white38
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoData(String label, double value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
        Text(
          AppConstants.formatAngle(value),
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ],
    );
  }
}