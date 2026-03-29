// lib/utils/app_constants.dart - Merkezi Sabitler

import 'package:flutter/material.dart';

class AppConstants {
  // Uygulama Bilgileri
  static const String appName = 'Geometrik Ölçumler Pro';
  static const String packageName = 'com.karaosman.geometri_olcer';
  static const String version = '1.0.4';
  static const String developer = 'Mustafa Karaosman';
  static const String email = 'mkmusti@gmail.com';

  // Fiziksel Sabitler
  static const double earthRadiusKm = 6371.0;
  static const double gravity = 9.81; // m/s²
  static const double speedOfSound = 343.0; // m/s (20°C'de)

  // GPS Ayarları
  static const double gpsMinAccuracy = 10.0; // metre
  static const double gpsAcceptableAccuracy = 50.0; // metre
  static const Duration gpsTimeout = Duration(seconds: 15);
  static const int gpsMaxRetries = 3;

  // Sensör Kalibrasyonu
  static const double minAngleThreshold = 5.0; // derece
  static const double maxAngleThreshold = 85.0; // derece

  // Kalman Filtre Parametreleri
  static const double kalmanQDefault = 0.08; // Süreç gürültüsü
  static const double kalmanRDefault = 0.4;  // Ölçüm gürültüsü

  // Işık Sensörü Eşikleri
  static const double darkThreshold = 20.0;  // lux
  static const double dimThreshold = 60.0;   // lux
  static const double brightThreshold = 100.0; // lux

  // Ses Analizi
  static const double loudThreshold = 85.0; // dB (OSHA limit)
  static const double safeThreshold = 70.0; // dB

  // Titreşim/Sismik
  static const double shakeThreshold = 15.0; // m/s²
  static const int seismicHistorySize = 50;

  // Manyetometre
  static const double magneticAnomalyThreshold = 15.0; // µT

  // Kamera
  static const double defaultFOV = 60.0; // derece (dikey)
  static const int photoStabilizationSamples = 25;
  static const Duration photoStabilizationTime = Duration(milliseconds: 550);

  // RPM/Takometre
  static const double minRPM = 100.0;
  static const double maxRPM = 5000.0;

  // UI Sabitleri
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration splashDisplayTime = Duration(seconds: 2);

  static const EdgeInsets defaultPadding = EdgeInsets.all(16.0);
  static const EdgeInsets compactPadding = EdgeInsets.all(8.0);

  static const double borderRadiusSmall = 8.0;
  static const double borderRadiusMedium = 15.0;
  static const double borderRadiusLarge = 25.0;

  // Renkler (Material Theme dışı özel renkler)
  static const Color tealAccent = Color(0xFF00E5FF);
  static const Color darkBackground = Color(0xFF000000);
  static const Color cardBackground = Color(0xFF1A1A1A);
  static const Color warningColor = Color(0xFFFF9800);
  static const Color dangerColor = Color(0xFFE53935);
  static const Color successColor = Color(0xFF43A047);

  // Mesafe Birimleri (metre cinsinden)
  static const double meterToCm = 100.0;
  static const double meterToMm = 1000.0;
  static const double meterToInch = 39.3701;
  static const double meterToFoot = 3.28084;
  static const double meterToMile = 0.000621371;

  // Kullanıcı Ayarları Default Değerleri
  static const double defaultUserHeight = 1.60; // metre
  static const String defaultLanguage = 'tr';
  static const bool defaultDarkMode = true;

  // Ölçüm Güvenilirlik Skorları
  static int getReliabilityScore(double accuracy) {
    if (accuracy < 5) return 100;
    if (accuracy < 10) return 90;
    if (accuracy < 20) return 75;
    if (accuracy < 50) return 50;
    return 25;
  }

  // Açı formatı
  static String formatAngle(double degrees) {
    return '${degrees.toStringAsFixed(1)}°';
  }

  // Mesafe formatı (Akıllı birim seçimi)
  static String formatDistance(double meters) {
    if (meters < 0.01) {
      return '${(meters * meterToMm).toStringAsFixed(0)} mm';
    } else if (meters < 1.0) {
      return '${(meters * meterToCm).toStringAsFixed(1)} cm';
    } else if (meters < 1000.0) {
      return '${meters.toStringAsFixed(2)} m';
    } else {
      return '${(meters / 1000).toStringAsFixed(2)} km';
    }
  }

  // Doğruluk formatı
  static String formatAccuracy(double? accuracy) {
    if (accuracy == null) return 'Bilinmiyor';
    return '±${accuracy.toStringAsFixed(1)} m';
  }

  // Işık seviyesi açıklaması
  static String getLightCondition(double lux) {
    if (lux < darkThreshold) return 'Karanlık';
    if (lux < dimThreshold) return 'Loş';
    if (lux < brightThreshold) return 'Normal';
    return 'Parlak';
  }

  // Ses seviyesi açıklaması
  static String getNoiseLevel(double db) {
    if (db < 40) return 'Sessiz';
    if (db < safeThreshold) return 'Normal';
    if (db < loudThreshold) return 'Gürültülü';
    return 'Tehlikeli';
  }
}

// Shared Preferences Keys
class PrefsKeys {
  static const String userHeight = 'user_height';
  static const String language = 'language';
  static const String darkMode = 'dark_mode';
  static const String firstLaunch = 'first_launch';
  static const String lastCalibration = 'last_calibration';
}

// Analytics Event Names (Firebase vb. için hazır)
class AnalyticsEvents {
  static const String appOpened = 'app_opened';
  static const String measurementStarted = 'measurement_started';
  static const String measurementCompleted = 'measurement_completed';
  static const String screenshotTaken = 'screenshot_taken';
  static const String settingsChanged = 'settings_changed';
  static const String errorOccurred = 'error_occurred';
}