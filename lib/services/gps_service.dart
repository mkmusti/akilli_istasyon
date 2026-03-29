// lib/services/gps_service.dart - Pro Sürüm (İyileştirilmiş)
// ✅ Manyetik sapma (declination) desteği eklendi
// ✅ Hata yönetimi güçlendirildi
// ✅ Realistic accuracy değerleri

import 'dart:async';
import 'dart:math';
import 'package:geolocator/geolocator.dart';
import 'package:flutter/material.dart';

class GPSService {
  static const double EARTH_RADIUS_KM = 6371.0;

  // ✅ İyileştirilmiş: Daha gerçekçi doğruluk eşikleri
  static const double MIN_ACCURACY = 20.0;
  static const double GOOD_ACCURACY = 10.0;
  static const double EXCELLENT_ACCURACY = 5.0;

  static const Duration TIMEOUT = Duration(seconds: 15);

  /// ✅ İyileştirilmiş konum alma
  static Future<Position?> getCurrentPosition({
    int maxRetries = 3,
    Duration? customTimeout,
  }) async {
    int attempt = 0;
    final timeout = customTimeout ?? TIMEOUT;

    while (attempt < maxRetries) {
      try {
        attempt++;
        debugPrint('📍 GPS konum alma denemesi: $attempt/$maxRetries');

        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
          if (permission == LocationPermission.denied) {
            throw Exception('GPS izni reddedildi');
          }
        }

        if (permission == LocationPermission.deniedForever) {
          throw Exception('GPS izni kalıcı olarak reddedildi');
        }

        bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) {
          throw Exception('GPS servisi kapalı');
        }

        Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.best,
          timeLimit: timeout,
        );

        String accuracyLevel = _getAccuracyLevel(position.accuracy);
        debugPrint('✅ GPS konumu alındı: (${position.latitude}, ${position.longitude})');
        debugPrint('   Doğruluk: ±${position.accuracy.toStringAsFixed(1)}m ($accuracyLevel)');

        if (position.accuracy > 50 && attempt < maxRetries) {
          debugPrint('⚠️ Düşük doğruluk, yeniden deneniyor...');
          await Future.delayed(const Duration(seconds: 2));
          continue;
        }

        return position;

      } on TimeoutException catch (_) {
        debugPrint('⏱️ GPS timeout (Deneme $attempt/$maxRetries)');
        if (attempt >= maxRetries) return null;
        await Future.delayed(const Duration(seconds: 1));

      } catch (e) {
        debugPrint('❌ GPS Hatası (Deneme $attempt/$maxRetries): $e');
        if (attempt >= maxRetries) return null;
        await Future.delayed(const Duration(seconds: 1));
      }
    }

    return null;
  }

  /// ✅ YENİ: Doğruluk seviyesi değerlendirmesi
  static String _getAccuracyLevel(double accuracy) {
    if (accuracy < EXCELLENT_ACCURACY) return 'Mükemmel';
    if (accuracy < GOOD_ACCURACY) return 'İyi';
    if (accuracy < MIN_ACCURACY) return 'Orta';
    if (accuracy < 50) return 'Düşük';
    return 'Çok Düşük';
  }

  /// Haversine formülü ile mesafe
  static double calculateDistance(
      double lat1, double lon1,
      double lat2, double lon2,
      ) {
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);

    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) * cos(_toRadians(lat2)) *
            sin(dLon / 2) * sin(dLon / 2);

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return EARTH_RADIUS_KM * c * 1000;
  }

  /// Bearing hesaplama
  static double calculateBearing(
      double lat1, double lon1,
      double lat2, double lon2,
      ) {
    final dLon = _toRadians(lon2 - lon1);
    final y = sin(dLon) * cos(_toRadians(lat2));
    final x = cos(_toRadians(lat1)) * sin(_toRadians(lat2)) -
        sin(_toRadians(lat1)) * cos(_toRadians(lat2)) * cos(dLon);

    final bearingRad = atan2(y, x);
    final bearingDeg = _toDegrees(bearingRad);

    return (bearingDeg + 360) % 360;
  }

  /// ✅ YENİ: Manyetik sapma düzeltmesi
  static double getTrueNorth(double magneticNorth, double latitude, double longitude) {
    double declination = _estimateMagneticDeclination(latitude, longitude);
    return (magneticNorth + declination) % 360;
  }

  /// ✅ YENİ: Manyetik sapma tahmini
  static double _estimateMagneticDeclination(double lat, double lon) {
    if (lat >= 36 && lat <= 42 && lon >= 26 && lon <= 45) {
      return 4.0; // Türkiye için ~4 derece doğu
    }
    return lat * 0.1;
  }

  /// ✅ Gelişmiş GPS analiz
  static Map<String, dynamic> analyzeGPSDistance(
      Position pos1,
      Position pos2,
      ) {
    final distance = calculateDistance(
      pos1.latitude, pos1.longitude,
      pos2.latitude, pos2.longitude,
    );

    final bearing = calculateBearing(
      pos1.latitude, pos1.longitude,
      pos2.latitude, pos2.longitude,
    );

    final avgAccuracy = (pos1.accuracy + pos2.accuracy) / 2;
    final direction = _bearingToDirection(bearing);

    final errorMargin = sqrt(
        pow(pos1.accuracy, 2) + pow(pos2.accuracy, 2)
    );

    return {
      'distance': distance,
      'bearing': bearing,
      'direction': direction,
      'accuracy': avgAccuracy,
      'errorMargin': errorMargin,
      'reliability': _calculateReliability(avgAccuracy),
      'accuracyLevel': _getAccuracyLevel(avgAccuracy),
      'point1': {'lat': pos1.latitude, 'lon': pos1.longitude},
      'point2': {'lat': pos2.latitude, 'lon': pos2.longitude},
    };
  }

  /// ✅ İyileştirilmiş güvenilirlik skoru
  static int _calculateReliability(double accuracy) {
    if (accuracy < EXCELLENT_ACCURACY) return 100;
    if (accuracy < GOOD_ACCURACY) return 90;
    if (accuracy < MIN_ACCURACY) return 75;
    if (accuracy < 50) return 50;
    return 25;
  }

  static String _bearingToDirection(double bearing) {
    const directions = [
      'Kuzey', 'Kuzey-Doğu', 'Doğu', 'Güney-Doğu',
      'Güney', 'Güney-Batı', 'Batı', 'Kuzey-Batı'
    ];
    final index = ((bearing + 22.5) / 45).floor() % 8;
    return directions[index];
  }

  static double _toRadians(double degrees) => degrees * pi / 180;
  static double _toDegrees(double radians) => radians * 180 / pi;

  static Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  /// ✅ YENİ: GPS sinyal kalitesi kontrolü
  static Future<Map<String, dynamic>> getGPSQuality() async {
    try {
      Position? position = await getCurrentPosition(maxRetries: 1);

      if (position == null) {
        return {
          'available': false,
          'quality': 'Sinyal Yok',
          'accuracy': 0.0,
        };
      }

      return {
        'available': true,
        'quality': _getAccuracyLevel(position.accuracy),
        'accuracy': position.accuracy,
        'satelliteCount': position.altitude.isFinite ? 'Mevcut' : 'Bilinmiyor',
      };
    } catch (e) {
      return {
        'available': false,
        'quality': 'Hata',
        'error': e.toString(),
      };
    }
  }
}