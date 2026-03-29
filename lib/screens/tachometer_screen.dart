// lib/ui/tachometer_screen.dart
// Geliştirici: Mustafa Karaosman (mkmusti@gmail.com)
// Sürüm: Faz 1 Gelişmiş - HUD Tasarımlı RPM Takometre Modülü (Tam Yerelleştirme)

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../services/engineering_engine.dart';
import '../utils/app_constants.dart';
import '../services/translation_service.dart'; // ✅ EKLENDİ

class TachometerScreen extends StatefulWidget {
  final CameraDescription camera;
  final String lang; // ✅ EKLENDİ

  const TachometerScreen({
    super.key,
    required this.camera,
    required this.lang, // ✅ EKLENDİ
  });

  @override
  State<TachometerScreen> createState() => _TachometerScreenState();
}

class _TachometerScreenState extends State<TachometerScreen> {
  CameraController? _controller;
  bool _isStrobeOn = false;
  // ✅ AppConstants'tan RPM limitleri kullanıldı
  double _currentRPM = (AppConstants.minRPM + AppConstants.maxRPM) / 2;
  Timer? _strobeTimer;

  // Çeviri yardımcısı
  String t(String key) => AppTranslations.t(key, widget.lang);

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    _controller = CameraController(widget.camera, ResolutionPreset.low, enableAudio: false);
    try {
      await _controller!.initialize();
      if (mounted) setState(() {});
    } catch (e) {
      debugPrint("Kamera hatası: $e");
    }
  }

  void _toggleStrobe() {
    if (_controller == null || !_controller!.value.isInitialized) return;

    setState(() {
      _isStrobeOn = !_isStrobeOn;
    });

    if (_isStrobeOn) {
      int period = EngineeringEngine.rpmToPeriodMs(_currentRPM);

      _strobeTimer = Timer.periodic(Duration(milliseconds: period), (timer) async {
        if (!_isStrobeOn) {
          timer.cancel();
          return;
        }
        try {
          await _controller?.setFlashMode(FlashMode.torch);
          await Future.delayed(Duration(milliseconds: (period / 5).round()));
          await _controller?.setFlashMode(FlashMode.off);
        } catch (e) {
          timer.cancel();
        }
      });
    } else {
      _strobeTimer?.cancel();
      _controller?.setFlashMode(FlashMode.off);
    }
  }

  @override
  void dispose() {
    _strobeTimer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.darkBackground,
      appBar: AppBar(
        title: Text(t('menu_rpm').toUpperCase(), style: const TextStyle(letterSpacing: 1.5, fontSize: 16)),
        backgroundColor: AppConstants.darkBackground,
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildRPMScreen(),
          const SizedBox(height: 50),
          _buildSlider(),
          const SizedBox(height: 50),
          _buildControls(),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              t('hlp_rpm_d'), // Kullanım kılavuzundaki açıklama
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white24, fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRPMScreen() {
    return Container(
      width: 220,
      height: 220,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: _isStrobeOn
              ? AppConstants.warningColor
              : AppConstants.tealAccent.withOpacity(0.2),
          width: 2,
        ),
        boxShadow: [
          if (_isStrobeOn)
            BoxShadow(
                color: AppConstants.warningColor.withOpacity(0.2),
                blurRadius: 30,
                spreadRadius: 5
            ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            _currentRPM.toInt().toString(),
            style: TextStyle(
                fontSize: 54,
                fontWeight: FontWeight.bold,
                color: _isStrobeOn
                    ? AppConstants.warningColor
                    : Colors.white,
                fontFamily: 'monospace'
            ),
          ),
          const Text("D/DK (RPM)", style: TextStyle(letterSpacing: 2, color: Colors.white54, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildSlider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                  AppConstants.minRPM.toInt().toString(),
                  style: const TextStyle(color: Colors.white38)
              ),
              Text(
                "${widget.lang == 'tr' ? 'FREKANS' : 'FREQUENCY'}: ${(_currentRPM / 60).toStringAsFixed(1)} Hz",
                style: const TextStyle(color: AppConstants.tealAccent, fontWeight: FontWeight.bold),
              ),
              Text(
                  AppConstants.maxRPM.toInt().toString(),
                  style: const TextStyle(color: Colors.white38)
              ),
            ],
          ),
          Slider(
            value: _currentRPM,
            min: AppConstants.minRPM,
            max: AppConstants.maxRPM,
            activeColor: AppConstants.tealAccent,
            inactiveColor: Colors.white10,
            onChanged: (val) {
              setState(() => _currentRPM = val);
              if (_isStrobeOn) {
                _strobeTimer?.cancel();
                _isStrobeOn = false;
                _toggleStrobe();
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return GestureDetector(
      onTap: _toggleStrobe,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
        decoration: BoxDecoration(
          color: _isStrobeOn
              ? AppConstants.dangerColor.withOpacity(0.2)
              : AppConstants.tealAccent.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
          border: Border.all(
              color: _isStrobeOn
                  ? AppConstants.dangerColor
                  : AppConstants.tealAccent
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
                _isStrobeOn ? Icons.stop_circle : Icons.flash_on,
                color: _isStrobeOn
                    ? AppConstants.dangerColor
                    : AppConstants.tealAccent
            ),
            const SizedBox(width: 10),
            Text(
              _isStrobeOn ? t('tac_stop') : t('tac_start'),
              style: TextStyle(
                  color: _isStrobeOn
                      ? AppConstants.dangerColor
                      : AppConstants.tealAccent,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2
              ),
            ),
          ],
        ),
      ),
    );
  }
}