// lib/ui/environmental_screen.dart
// Geliştirici: Mustafa Karaosman (mkmusti@gmail.com)
// Sürüm: Faz 1 - Gelişmiş Ses ve Gürültü Analiz İstasyonu (Tam Yerelleştirme)

import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:noise_meter/noise_meter.dart';
import '../utils/app_constants.dart';
import '../services/translation_service.dart'; // ✅ EKLENDİ

class EnvironmentalScreen extends StatefulWidget {
  final String lang; // ✅ EKLENDİ

  const EnvironmentalScreen({super.key, required this.lang});

  @override
  State<EnvironmentalScreen> createState() => _EnvironmentalScreenState();
}

class _EnvironmentalScreenState extends State<EnvironmentalScreen> {
  bool _isRecording = false;
  NoiseMeter? _noiseMeter;
  StreamSubscription<NoiseReading>? _noiseSubscription;
  double _dbLevel = 0.0;
  double _maxDb = 0.0;
  final List<double> _chartData = List.generate(40, (index) => 0.0);

  // Çeviri yardımcısı
  String t(String key) => AppTranslations.t(key, widget.lang);

  @override
  void initState() {
    super.initState();
    _noiseMeter = NoiseMeter();
    _startListening();
  }

  void _startListening() {
    try {
      _noiseSubscription = _noiseMeter?.noise.listen((reading) {
        if (!mounted) return;
        setState(() {
          _dbLevel = reading.meanDecibel;
          if (_dbLevel > _maxDb) _maxDb = _dbLevel;

          _chartData.removeAt(0);
          _chartData.add(_dbLevel);
        });
      });
      setState(() => _isRecording = true);
    } catch (e) {
      debugPrint("Ses sensörü hatası: $e");
    }
  }

  void _stopListening() {
    _noiseSubscription?.cancel();
    if (mounted) {
      setState(() {
        _isRecording = false;
        _dbLevel = 0;
      });
    }
  }

  @override
  void dispose() {
    _stopListening();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ✅ AppConstants'tan ses eşikleri kullanıldı
    bool isLoud = _dbLevel > AppConstants.loudThreshold;
    bool isSafe = _dbLevel < AppConstants.safeThreshold;

    return Scaffold(
      backgroundColor: AppConstants.darkBackground,
      appBar: AppBar(
        title: Text(t('menu_audio').toUpperCase(), style: const TextStyle(letterSpacing: 2, fontSize: 16)),
        backgroundColor: AppConstants.darkBackground,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 30),
          _buildHUDGauge(isLoud, isSafe),
          const SizedBox(height: 50),
          _buildLiveWaveform(isLoud),
          const Spacer(),
          _buildInfoPanel(isLoud),
          const SizedBox(height: 40),
          _buildControlUI(),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildHUDGauge(bool isLoud, bool isSafe) {
    Color gaugeColor;
    if (isLoud) {
      gaugeColor = AppConstants.dangerColor;
    } else if (isSafe) {
      gaugeColor = AppConstants.successColor;
    } else {
      gaugeColor = AppConstants.warningColor;
    }

    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 220,
            height: 220,
            child: CircularProgressIndicator(
              value: (_dbLevel / 120).clamp(0, 1),
              strokeWidth: 2,
              backgroundColor: Colors.white10,
              color: gaugeColor,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _dbLevel.toInt().toString(),
                style: TextStyle(
                    fontSize: 72,
                    fontWeight: FontWeight.bold,
                    color: gaugeColor,
                    fontFamily: 'monospace'
                ),
              ),
              // Durum metni (AppConstants + Translation birleşimi)
              Text(
                "${AppConstants.getNoiseLevel(_dbLevel).toUpperCase()} (${_dbLevel.toStringAsFixed(1)} dB)",
                style: TextStyle(
                    color: gaugeColor.withOpacity(0.5),
                    letterSpacing: 2,
                    fontSize: 10
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLiveWaveform(bool isLoud) {
    return Container(
      height: 100,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: _chartData.map((val) {
          double h = (val / 120) * 100;
          return AnimatedContainer(
            duration: AppConstants.animationDuration,
            width: 4,
            height: max(4, h),
            decoration: BoxDecoration(
              color: val > AppConstants.loudThreshold
                  ? AppConstants.dangerColor
                  : AppConstants.tealAccent.withOpacity(0.5),
              borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildInfoPanel(bool isLoud) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 30),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppConstants.cardBackground,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        border: Border.all(
            color: isLoud
                ? AppConstants.dangerColor.withOpacity(0.5)
                : Colors.white10
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem(t('env_max'), "${_maxDb.toStringAsFixed(1)} dB"),
          Container(width: 1, height: 30, color: Colors.white10),
          _statItem(
              widget.lang == 'tr' ? "DURUM" : "STATUS",
              isLoud
                  ? (widget.lang == 'tr' ? "RİSKLİ" : "RISKY")
                  : (widget.lang == 'tr' ? "NORMAL" : "NORMAL")
          ),
        ],
      ),
    );
  }

  Widget _statItem(String label, String val) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 9, letterSpacing: 1)),
        const SizedBox(height: 5),
        Text(val, style: const TextStyle(color: AppConstants.tealAccent, fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }

  Widget _buildControlUI() {
    return GestureDetector(
      onTap: _isRecording ? _stopListening : _startListening,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
          border: Border.all(color: _isRecording ? AppConstants.dangerColor : AppConstants.tealAccent),
          color: (_isRecording ? AppConstants.dangerColor : AppConstants.tealAccent).withOpacity(0.1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
                _isRecording ? Icons.stop : Icons.play_arrow,
                color: _isRecording ? AppConstants.dangerColor : AppConstants.tealAccent
            ),
            const SizedBox(width: 10),
            Text(
              _isRecording ? t('env_stop') : t('env_start'),
              style: TextStyle(
                  color: _isRecording ? AppConstants.dangerColor : AppConstants.tealAccent,
                  fontWeight: FontWeight.bold
              ),
            ),
          ],
        ),
      ),
    );
  }
}