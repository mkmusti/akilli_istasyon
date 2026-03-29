// lib/ui/calibration_screen.dart
// Geliştirici: Mustafa Karaosman (mkmusti@gmail.com)
// Özellik: Sensör Kayma (Offset) Analizi ve Manuel Kalibrasyon

import 'package:flutter/material.dart';
import '../services/calibration_service.dart';
import '../services/translation_service.dart'; // ✅ EKLENDİ
import '../utils/app_constants.dart';

class CalibrationScreen extends StatefulWidget {
  final String lang; // ✅ EKLENDİ: Navigasyon hatasını çözen parametre

  const CalibrationScreen({
    super.key,
    required this.lang,
  });

  @override
  State<CalibrationScreen> createState() => _CalibrationScreenState();
}

class _CalibrationScreenState extends State<CalibrationScreen> {
  late String _status;
  bool _isCalibrating = false;
  CalibrationData? _currentData;

  // Çeviri yardımcısı
  String t(String key) => AppTranslations.t(key, widget.lang);

  @override
  void initState() {
    super.initState();
    // İlk durum mesajı çeviriden alınır
    _status = widget.lang == 'tr'
        ? "Cihazı düz ve sabit bir zemine yerleştirin."
        : "Place the device on a flat and stable surface.";
    _loadCurrentCalibration();
  }

  Future<void> _loadCurrentCalibration() async {
    final data = await CalibrationService.getCalibration();
    setState(() => _currentData = data);
  }

  Future<void> _startCalibration() async {
    setState(() {
      _isCalibrating = true;
      _status = widget.lang == 'tr'
          ? "Sensörler okunuyor, lütfen hareket ettirmeyin..."
          : "Reading sensors, please do not move...";
    });

    // Servis içindeki durum güncellemelerini dile göre yönetiyoruz
    final data = await CalibrationService.performManualCalibration(
      onStatusUpdate: (msg) {
        // Eğer servis İngilizce/Teknik mesaj veriyorsa burada yerelleştirilebilir
        setState(() => _status = msg);
      },
    );

    setState(() {
      _isCalibrating = false;
      _currentData = data;
    });
  }

  Future<void> _reset() async {
    await CalibrationService.resetCalibration();
    setState(() {
      _currentData = null;
      _status = widget.lang == 'tr' ? "Kalibrasyon sıfırlandı." : "Calibration reset.";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(t('cal_title').toUpperCase(), style: const TextStyle(letterSpacing: 1.5, fontSize: 16)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Görsel Geri Bildirim (HUD Tasarımı)
            _buildVisualIndicator(),

            const SizedBox(height: 30),

            // Durum Metni
            Text(
              _status,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, color: Colors.white70, height: 1.4),
            ),
            const SizedBox(height: 40),

            // Mevcut Değerler Kartı
            if (_currentData != null) _buildInfoCard(),

            const Spacer(),

            // Kontrol Butonları
            if (!_isCalibrating) ...[
              ElevatedButton(
                onPressed: _startCalibration,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.tealAccent,
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 8,
                  shadowColor: AppConstants.tealAccent.withOpacity(0.3),
                ),
                child: Text(
                  widget.lang == 'tr' ? "KALİBRASYONU BAŞLAT" : "START CALIBRATION",
                  style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                ),
              ),
              const SizedBox(height: 15),
              TextButton(
                onPressed: _reset,
                child: Text(
                  widget.lang == 'tr' ? "Fabrika Ayarlarına Dön" : "Restore Factory Defaults",
                  style: const TextStyle(color: Colors.white38),
                ),
              ),
            ] else
              const Column(
                children: [
                  CircularProgressIndicator(color: AppConstants.tealAccent, strokeWidth: 2),
                  SizedBox(height: 20),
                ],
              ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildVisualIndicator() {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _isCalibrating ? AppConstants.tealAccent.withOpacity(0.05) : Colors.transparent,
        border: Border.all(
          color: _isCalibrating ? AppConstants.tealAccent : Colors.white10,
          width: 1,
        ),
      ),
      child: Icon(
        _isCalibrating ? Icons.sync_rounded : Icons.vibration_rounded,
        size: 80,
        color: _isCalibrating ? AppConstants.tealAccent : Colors.white24,
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppConstants.tealAccent.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            widget.lang == 'tr' ? "AKTİF KAYMA DEĞERLERİ" : "ACTIVE OFFSET VALUES",
            style: const TextStyle(color: AppConstants.tealAccent, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _valueItem("Pitch", _currentData!.pitchOffset),
              _valueItem("Roll", _currentData!.rollOffset),
              _valueItem("Heading", _currentData!.headingOffset),
            ],
          ),
        ],
      ),
    );
  }

  Widget _valueItem(String label, double val) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 10)),
        const SizedBox(height: 5),
        Text(
          "${val >= 0 ? '+' : ''}${val.toStringAsFixed(2)}°",
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, fontFamily: 'monospace'),
        ),
      ],
    );
  }
}