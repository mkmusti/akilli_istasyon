// lib/services/calibration_service.dart - Sensör Kalibrasyonu

import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CalibrationData {
  final double pitchOffset;
  final double rollOffset;
  final double headingOffset;
  final DateTime timestamp;

  CalibrationData({
    required this.pitchOffset,
    required this.rollOffset,
    required this.headingOffset,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'pitchOffset': pitchOffset,
    'rollOffset': rollOffset,
    'headingOffset': headingOffset,
    'timestamp': timestamp.toIso8601String(),
  };

  factory CalibrationData.fromJson(Map<String, dynamic> json) {
    return CalibrationData(
      pitchOffset: json['pitchOffset'],
      rollOffset: json['rollOffset'],
      headingOffset: json['headingOffset'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}

class CalibrationService {
  static const String _calibrationKey = 'sensor_calibration';
  static const Duration _calibrationValidity = Duration(days: 30);

  /// Kalibrasyon verilerini kaydet
  static Future<bool> saveCalibration(CalibrationData data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_calibrationKey, jsonEncode(data.toJson()));
      print('✅ Kalibrasyon kaydedildi');
      return true;
    } catch (e) {
      print('❌ Kalibrasyon kaydetme hatası: $e');
      return false;
    }
  }

  /// Mevcut kalibrasyonu getir
  static Future<CalibrationData?> getCalibration() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_calibrationKey);

      if (jsonString == null) return null;

      final data = CalibrationData.fromJson(jsonDecode(jsonString));

      // Geçerlilik kontrolü
      if (DateTime.now().difference(data.timestamp) > _calibrationValidity) {
        print('⚠️ Kalibrasyon süresi dolmuş');
        return null;
      }

      return data;
    } catch (e) {
      print('❌ Kalibrasyon okuma hatası: $e');
      return null;
    }
  }

  /// Kalibrasyon gerekli mi?
  static Future<bool> needsCalibration() async {
    final data = await getCalibration();
    return data == null;
  }

  /// Otomatik kalibrasyon yap (Cihaz düz yüzeyde)
  static Future<CalibrationData?> performAutoCalibration({
    Duration sampleDuration = const Duration(seconds: 3),
  }) async {
    print('🔧 Otomatik kalibrasyon başlatılıyor...');

    List<double> pitchSamples = [];
    List<double> rollSamples = [];
    List<double> headingSamples = [];

    final accelSub = accelerometerEvents.listen((event) {
      double pitch = atan2(-event.x, sqrt(event.y * event.y + event.z * event.z)) * 180 / pi;
      double roll = atan2(event.y, event.z) * 180 / pi;
      pitchSamples.add(pitch);
      rollSamples.add(roll);
    });

    final compassSub = FlutterCompass.events?.listen((event) {
      if (event.heading != null) {
        headingSamples.add(event.heading!);
      }
    });

    // Belirtilen süre bekle
    await Future.delayed(sampleDuration);

    accelSub.cancel();
    compassSub?.cancel();

    if (pitchSamples.isEmpty || rollSamples.isEmpty) {
      print('❌ Yeterli veri toplanamadı');
      return null;
    }

    // Ortalama hesapla (Bu değerler sıfır olmalı düz yüzeyde)
    final pitchOffset = pitchSamples.reduce((a, b) => a + b) / pitchSamples.length;
    final rollOffset = rollSamples.reduce((a, b) => a + b) / rollSamples.length;
    final headingOffset = headingSamples.isNotEmpty
        ? headingSamples.reduce((a, b) => a + b) / headingSamples.length
        : 0.0;

    final data = CalibrationData(
      pitchOffset: pitchOffset,
      rollOffset: rollOffset,
      headingOffset: headingOffset,
      timestamp: DateTime.now(),
    );

    await saveCalibration(data);
    print('✅ Kalibrasyon tamamlandı: Pitch=$pitchOffset, Roll=$rollOffset, Heading=$headingOffset');

    return data;
  }

  /// Manuel kalibrasyon (Kullanıcı düz yüzeyde sabit tutuyor)
  static Future<CalibrationData?> performManualCalibration({
    required Function(String) onStatusUpdate,
  }) async {
    onStatusUpdate('Cihazı düz bir yüzeye yerleştirin...');
    await Future.delayed(const Duration(seconds: 2));

    onStatusUpdate('Kalibrasyon yapılıyor... (3 saniye)');
    final data = await performAutoCalibration();

    if (data != null) {
      onStatusUpdate('✅ Kalibrasyon tamamlandı!');
    } else {
      onStatusUpdate('❌ Kalibrasyon başarısız');
    }

    return data;
  }

  /// Kalibrasyonu sıfırla
  static Future<bool> resetCalibration() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_calibrationKey);
      print('✅ Kalibrasyon sıfırlandı');
      return true;
    } catch (e) {
      print('❌ Kalibrasyon sıfırlama hatası: $e');
      return false;
    }
  }
}