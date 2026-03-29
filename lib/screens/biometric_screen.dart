// lib/ui/biometric_screen.dart
// Geliştirici: Mustafa Karaosman (mkmusti@gmail.com)
// Özellik: Gerçek Zamanlı PPG (Nabız) Analizörü - Tam Yerelleştirme

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import '../services/translation_service.dart'; // ✅ EKLENDİ

class BiometricScreen extends StatefulWidget {
  final CameraDescription camera;
  final String lang; // ✅ EKLENDİ

  const BiometricScreen({
    super.key,
    required this.camera,
    required this.lang, // ✅ EKLENDİ
  });

  @override
  State<BiometricScreen> createState() => _BiometricScreenState();
}

class _BiometricScreenState extends State<BiometricScreen> {
  CameraController? _controller;
  bool _isMeasuring = false;
  int _bpm = 0;
  final List<double> _redValues = [];
  final int _windowSize = 150;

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
      debugPrint("Kamera başlatılamadı: $e");
    }
  }

  void _processImage(CameraImage image) {
    if (!_isMeasuring) return;
    double totalRed = 0;
    final bytes = image.planes[0].bytes;
    int step = 25;
    for (int i = 0; i < bytes.length; i += step) {
      totalRed += bytes[i];
    }
    double averageRed = totalRed / (bytes.length / step);

    if (mounted) {
      setState(() {
        _redValues.add(averageRed);
        if (_redValues.length > _windowSize) _redValues.removeAt(0);
        _calculateBPM();
      });
    }
  }

  void _calculateBPM() {
    if (_redValues.length < 50) return;
    int peaks = 0;
    double avg = _redValues.reduce((a, b) => a + b) / _redValues.length;
    for (int i = 1; i < _redValues.length - 1; i++) {
      if (_redValues[i] > _redValues[i - 1] && _redValues[i] > _redValues[i + 1] && _redValues[i] > avg * 1.05) {
        peaks++;
      }
    }
    if (peaks > 0) {
      double durationInSeconds = _redValues.length / 30.0;
      int calculatedBPM = ((peaks / durationInSeconds) * 60).round();
      if (calculatedBPM > 45 && calculatedBPM < 160) _bpm = calculatedBPM;
    }
  }

  void _startMeasure() async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    _redValues.clear();
    setState(() { _isMeasuring = true; _bpm = 0; });
    try {
      await _controller!.setFlashMode(FlashMode.torch);
      await _controller!.startImageStream(_processImage);
      Timer(const Duration(seconds: 15), _stopMeasure);
    } catch (e) {
      _stopMeasure();
    }
  }

  void _stopMeasure() async {
    if (!_isMeasuring) return;
    await _controller?.stopImageStream();
    await _controller?.setFlashMode(FlashMode.off);
    if (mounted) {
      setState(() => _isMeasuring = false);
      HapticFeedback.heavyImpact();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(t('menu_heart').toUpperCase(), style: const TextStyle(letterSpacing: 2, fontSize: 16)),
        backgroundColor: Colors.black,
        centerTitle: true,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TweenAnimationBuilder(
            tween: Tween<double>(begin: 1.0, end: _isMeasuring ? 1.15 : 1.0),
            duration: const Duration(milliseconds: 600),
            curve: Curves.elasticOut,
            builder: (context, scale, child) {
              return Transform.scale(
                scale: scale,
                child: Icon(Icons.favorite, size: 100, color: _isMeasuring ? Colors.redAccent : Colors.tealAccent.withOpacity(0.3)),
              );
            },
          ),
          const SizedBox(height: 40),
          Text(_bpm > 0 ? "$_bpm" : "--", style: const TextStyle(fontSize: 80, fontWeight: FontWeight.bold, color: Colors.tealAccent, fontFamily: 'monospace')),
          Text(t('bio_bpm'), style: const TextStyle(color: Colors.white38, letterSpacing: 4)),
          const SizedBox(height: 60),
          if (!_isMeasuring)
            GestureDetector(
              onTap: _startMeasure,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.tealAccent),
                    color: Colors.tealAccent.withOpacity(0.1)
                ),
                child: Text(t('bio_start'), style: const TextStyle(color: Colors.tealAccent, fontWeight: FontWeight.bold)),
              ),
            )
          else
            const CircularProgressIndicator(color: Colors.redAccent),
          Padding(
            padding: const EdgeInsets.all(40.0),
            child: Text(t('bio_instr'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white24, fontSize: 11)),
          ),
        ],
      ),
    );
  }
}