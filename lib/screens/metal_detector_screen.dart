// lib/ui/metal_detector_screen.dart
// Geliştirici: Mustafa Karaosman (mkmusti@gmail.com)
// Özellik: Manyetometre Tabanlı Metal Dedektörü - Tam Yerelleştirme

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../services/engineering_engine.dart';
import '../utils/app_constants.dart';
import '../services/translation_service.dart'; // ✅ EKLENDİ

class MetalDetectorScreen extends StatefulWidget {
  final String lang; // ✅ EKLENDİ

  const MetalDetectorScreen({super.key, required this.lang});

  @override
  State<MetalDetectorScreen> createState() => _MetalDetectorScreenState();
}

class _MetalDetectorScreenState extends State<MetalDetectorScreen> {
  StreamSubscription<MagnetometerEvent>? _subscription;
  double _magnitude = 0.0;
  double _baseField = 0.0;
  final List<double> _history = List.generate(40, (index) => 0.0);

  // Çeviri yardımcısı
  String t(String key) => AppTranslations.t(key, widget.lang);

  @override
  void initState() {
    super.initState();
    _startDetection();
  }

  void _startDetection() {
    _subscription = magnetometerEvents.listen((event) {
      final m = EngineeringEngine.calculateMagneticField(event.x, event.y, event.z);
      if (mounted) {
        setState(() {
          _magnitude = m;
          if (_baseField == 0) _baseField = _magnitude;
          _history.removeAt(0);
          _history.add(_magnitude);
        });
      }
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double diff = (_magnitude - _baseField).abs();
    // ✅ AppConstants'tan manyetik anomali eşiği kullanıldı
    bool isDetected = diff > AppConstants.magneticAnomalyThreshold;

    return Scaffold(
      backgroundColor: AppConstants.darkBackground,
      appBar: AppBar(
        title: Text(t('menu_metal').toUpperCase(), style: const TextStyle(letterSpacing: 1.5, fontSize: 16)),
        backgroundColor: AppConstants.darkBackground,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 30),
          _buildRadarHUD(diff, isDetected),
          const SizedBox(height: 50),
          _buildLiveChart(diff),
          const Spacer(),
          _buildDetectionStatus(diff, isDetected),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildRadarHUD(double diff, bool detected) {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          ...List.generate(3, (i) => AnimatedContainer(
            duration: AppConstants.animationDuration,
            width: 120.0 + (i * 70), height: 120.0 + (i * 70),
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: detected
                        ? AppConstants.dangerColor.withOpacity(0.3)
                        : AppConstants.tealAccent.withOpacity(0.1),
                    width: 1
                )
            ),
          )),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                  Icons.radar_rounded,
                  size: 50,
                  color: detected ? AppConstants.dangerColor : AppConstants.tealAccent
              ),
              const SizedBox(height: 10),
              Text(
                  "${_magnitude.toStringAsFixed(1)} µT",
                  style: TextStyle(
                      color: detected ? AppConstants.dangerColor : Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'monospace'
                  )
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLiveChart(double diff) {
    return Container(
      height: 100,
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: _history.map((val) {
          double h = (val - _baseField).abs() * 3;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            width: 5,
            height: h.clamp(5.0, 100.0),
            decoration: BoxDecoration(
                color: h > 40
                    ? AppConstants.dangerColor
                    : AppConstants.tealAccent.withOpacity(0.6),
                borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall)
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDetectionStatus(double diff, bool detected) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 25),
      padding: AppConstants.defaultPadding,
      decoration: BoxDecoration(
          color: AppConstants.cardBackground,
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
          border: Border.all(
              color: detected ? AppConstants.dangerColor : Colors.white10
          )
      ),
      child: Row(
        children: [
          Icon(
              detected ? Icons.warning_amber_rounded : Icons.radar_rounded,
              color: detected ? AppConstants.dangerColor : AppConstants.tealAccent
          ),
          const SizedBox(width: 15),
          Expanded(
              child: Text(
                  detected ? t('met_warning') : t('met_scanning'),
                  style: TextStyle(
                      color: detected ? AppConstants.dangerColor : Colors.white70,
                      fontWeight: FontWeight.bold,
                      fontSize: 13
                  )
              )
          ),
          TextButton(
              onPressed: () => setState(() => _baseField = _magnitude),
              child: Text(t('met_reset'), style: const TextStyle(color: AppConstants.tealAccent, fontWeight: FontWeight.bold))
          ),
        ],
      ),
    );
  }
}