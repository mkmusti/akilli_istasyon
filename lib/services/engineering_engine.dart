// lib/services/engineering_engine.dart (İyileştirilmiş)
// ✅ Lens distortion düzeltmesi eklendi
// ✅ Sonsuz değer kontrolleri eklendi
// ✅ Hata yönetimi güçlendirildi

import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/point_3d.dart';
import '../models/measurement_mode.dart';
import '../utils/app_constants.dart';

/// Tüm matematiksel ve fiziksel hesaplamaları yöneten motor
class EngineeringEngine {

  /// Formatlama Yardımcısı
  static String _f(double val, String unit) => "${val.toStringAsFixed(2)} $unit";

  /// Ana geometrik analiz fonksiyonu
  static Map<String, dynamic>? analyze(MeasurementMode mode, List<Point3D> points) {
    if (points.isEmpty) return null;

    try {
      switch (mode) {
        case MeasurementMode.sphere:
          return points.length >= 2 ? _analyzeSphere(points) : null;
        case MeasurementMode.cylinder:
          return points.length >= 3 ? _analyzeCylinder(points) : null;
        case MeasurementMode.triangularPrism:
          return points.length >= 4 ? _analyzeTriangularPrism(points) : null;
        case MeasurementMode.rectangularPrism:
          return points.length >= 5 ? _analyzeRectangularPrism(points) : null;
        case MeasurementMode.pyramid:
          return points.length >= 5 ? _analyzePyramid(points) : null;
        case MeasurementMode.cone:
          return points.length >= 3 ? _analyzeCone(points) : null;
        case MeasurementMode.angle:
          return points.length >= 3 ? _analyzeAngle(points) : null;
        case MeasurementMode.distance:
        case MeasurementMode.gps:
          return points.length >= 2 ? {"Mesafe [1-2]": _f(points[0].distanceTo(points[1]), "m")} : null;
        default:
          return null;
      }
    } catch (e) {
      debugPrint('❌ Analiz hatası: $e');
      return {"Hata": "Hesaplama başarısız: $e"};
    }
  }

  // --- Geometrik Analiz Fonksiyonları ---

  static Map<String, dynamic> _analyzeSphere(List<Point3D> points) {
    final diameter = points[0].distanceTo(points[1]);
    final radius = diameter / 2;
    return {
      'Ayrıt [1-2] (Çap)': AppConstants.formatDistance(diameter),
      'Yarıçap': AppConstants.formatDistance(radius),
      'Hacim': _f((4 / 3) * pi * pow(radius, 3), "m³"),
      'Yüzey Alanı': _f(4 * pi * pow(radius, 2), "m²"),
    };
  }

  static Map<String, dynamic> _analyzeCylinder(List<Point3D> points) {
    final d = points[0].distanceTo(points[1]);
    final r = d / 2;
    final h = points[1].distanceTo(points[2]);
    final baseArea = pi * pow(r, 2);
    final lateralArea = 2 * pi * r * h;
    return {
      'Taban Çapı [1-2]': AppConstants.formatDistance(d),
      'Yükseklik [2-3]': AppConstants.formatDistance(h),
      'Taban Alanı': _f(baseArea, "m²"),
      'Yanal Alan': _f(lateralArea, "m²"),
      'Hacim': _f(baseArea * h, "m³"),
      'Toplam Alan': _f((2 * baseArea) + lateralArea, "m²"),
    };
  }

  static Map<String, dynamic> _analyzeTriangularPrism(List<Point3D> points) {
    final a = points[0].distanceTo(points[1]);
    final b = points[1].distanceTo(points[2]);
    final c = points[2].distanceTo(points[0]);
    final h = points[2].distanceTo(points[3]);
    final s = (a + b + c) / 2;
    final baseArea = sqrt(s * (s - a) * (s - b) * (s - c));
    return {
      'Ayrıt [1-2]': AppConstants.formatDistance(a),
      'Ayrıt [2-3]': AppConstants.formatDistance(b),
      'Ayrıt [3-1]': AppConstants.formatDistance(c),
      'Yükseklik [3-4]': AppConstants.formatDistance(h),
      'Hacim': _f(baseArea * h, "m³"),
      'Toplam Alan': _f(((a + b + c) * h) + (2 * baseArea), "m²"),
    };
  }

  static Map<String, dynamic> _analyzeRectangularPrism(List<Point3D> points) {
    final edge1 = points[0].distanceTo(points[1]);
    final edge2 = points[1].distanceTo(points[2]);
    final h = points[3].distanceTo(points[4]);
    return {
      'En [1-2]': AppConstants.formatDistance(edge1),
      'Boy [2-3]': AppConstants.formatDistance(edge2),
      'Yükseklik [4-5]': AppConstants.formatDistance(h),
      'Hacim': _f(edge1 * edge2 * h, "m³"),
      'Toplam Alan': _f(2 * (edge1 * edge2 + edge1 * h + edge2 * h), "m²"),
    };
  }

  static Map<String, dynamic> _analyzePyramid(List<Point3D> points) {
    final a = points[0].distanceTo(points[1]);
    final b = points[1].distanceTo(points[2]);
    final h = points[4].distanceTo(points[0]);
    final baseArea = a * b;
    return {
      'Taban Ayrıtı [1-2]': AppConstants.formatDistance(a),
      'Taban Ayrıtı [2-3]': AppConstants.formatDistance(b),
      'Yükseklik [1-5]': AppConstants.formatDistance(h),
      'Hacim': _f((1 / 3) * baseArea * h, "m³"),
    };
  }

  static Map<String, dynamic> _analyzeCone(List<Point3D> points) {
    final d = points[0].distanceTo(points[1]);
    final r = d / 2;
    final h = points[1].distanceTo(points[2]);
    return {
      'Taban Çapı [1-2]': AppConstants.formatDistance(d),
      'Yükseklik [2-3]': AppConstants.formatDistance(h),
      'Hacim': _f((1 / 3) * pi * pow(r, 2) * h, "m³"),
    };
  }

  static Map<String, dynamic> _analyzeAngle(List<Point3D> points) {
    final v1 = points[1].vectorTo(points[0]);
    final v2 = points[1].vectorTo(points[2]);
    final angle = Point3D.angleBetween(v1, v2);
    return {
      'Açı (Derece)': AppConstants.formatAngle(angle),
      'Tepe Noktası': "Nokta 2",
    };
  }

  // --- Manyetik & RPM Fonksiyonları ---

  static double calculateMagneticField(double x, double y, double z) =>
      sqrt(pow(x, 2) + pow(y, 2) + pow(z, 2));

  static int rpmToPeriodMs(double rpm) => rpm > 0 ? (60000 / rpm).round() : 1000;

  // --- Üniversal Birim Çeviri Sistemi ---

  static double convertUnit(double value, String from, String to, String category) {
    if (category == 'Sıcaklık') {
      double celsius;
      if (from == 'Fahrenheit') celsius = (value - 32) / 1.8;
      else if (from == 'Kelvin') celsius = value - 273.15;
      else if (from == 'Rankine') celsius = (value - 491.67) * 5 / 9;
      else celsius = value;

      if (to == 'Celsius') return celsius;
      if (to == 'Fahrenheit') return (celsius * 1.8) + 32;
      if (to == 'Kelvin') return celsius + 273.15;
      return (celsius * 1.8) + 491.67;
    }

    final Map<String, Map<String, double>> factors = {
      'Isı (Enerji)': {'Joule': 1.0, 'KiloJoule': 1000.0, 'Kalori (cal)': 4.184, 'KiloKalori (kcal)': 4184.0, 'BTU': 1055.06, 'kWh': 3600000.0, 'Wh': 3600.0},
      'Uzunluk': {'m': 1.0, 'cm': 0.01, 'mm': 0.001, 'km': 1000.0, 'inç': 0.0254, 'ft': 0.3048, 'mil': 1609.34},
      'Alan': {'m²': 1.0, 'cm²': 0.0001, 'km²': 1000000.0, 'hektar': 10000.0, 'dönüm': 1000.0},
      'Hacim': {'m³': 1.0, 'litre': 0.001, 'ml': 0.000001, 'galon': 0.00378541, 'ft³': 0.0283168},
      'Kütle': {'kg': 1.0, 'gram': 0.001, 'ton': 1000.0, 'libre': 0.453592, 'ons': 0.0283495},
      'Hız': {'m/s': 1.0, 'km/h': 0.277778, 'mph': 0.44704, 'knot': 0.514444},
      'Kuvvet': {'Newton': 1.0, 'kN': 1000.0, 'lbf': 4.44822, 'kgf': 9.80665},
      'Basınç': {'Pascal': 1.0, 'Bar': 100000.0, 'Atm': 101325.0, 'PSI': 6894.76, 'mmHg': 133.322},
      'Güç': {'Watt': 1.0, 'kW': 1000.0, 'Beygir (HP)': 745.7, 'BTU/hr': 0.293071},
      'Veri Depolama': {'Bit': 0.125, 'Byte': 1.0, 'KB': 1024.0, 'MB': 1048576.0, 'GB': 1073741824.0, 'TB': 1099511627776.0},
    };

    if (!factors.containsKey(category)) return value;
    double baseValue = value * (factors[category]![from] ?? 1.0);
    return baseValue / (factors[category]![to] ?? 1.0);
  }

  /// ✅ İYİLEŞTİRİLMİŞ: Lens distortion düzeltmesi ve gelişmiş hata kontrolü
  static double calculateFromPhoto({
    required Offset p1,
    required Offset p2,
    required double avgPitch,
    required double height,
    required Size screenSize,
    double fov = AppConstants.defaultFOV,
    bool correctDistortion = true,
  }) {
    try {
      // Geçerlilik kontrolleri
      if (height <= 0 || height > 10) {
        debugPrint('⚠️ Geçersiz yükseklik: $height');
        return 0.0;
      }

      if (avgPitch.abs() < AppConstants.minAngleThreshold ||
          avgPitch.abs() > AppConstants.maxAngleThreshold) {
        debugPrint('⚠️ Geçersiz pitch açısı: $avgPitch');
        return 0.0;
      }

      // Pikselleri normalize et
      double dy1 = (p1.dy / screenSize.height) - 0.5;
      double dy2 = (p2.dy / screenSize.height) - 0.5;
      double dx1 = (p1.dx / screenSize.width) - 0.5;
      double dx2 = (p2.dx / screenSize.width) - 0.5;

      // ✅ YENİ: Barrel distortion düzeltmesi
      if (correctDistortion) {
        const double k1 = 0.05;

        double r1Squared = dx1 * dx1 + dy1 * dy1;
        double r2Squared = dx2 * dx2 + dy2 * dy2;

        double distortion1 = 1 + k1 * r1Squared;
        double distortion2 = 1 + k1 * r2Squared;

        dx1 *= distortion1;
        dy1 *= distortion1;
        dx2 *= distortion2;
        dy2 *= distortion2;
      }

      // Açıları hesapla
      double angle1 = avgPitch + (dy1 * fov);
      double angle2 = avgPitch + (dy2 * fov);

      if (angle1.abs() > 89 || angle2.abs() > 89) {
        debugPrint('⚠️ Aşırı açı değeri: $angle1, $angle2');
        return 0.0;
      }

      // Mesafeleri hesapla
      double tanAngle1 = tan((90 - angle1) * pi / 180);
      double tanAngle2 = tan((90 - angle2) * pi / 180);

      if (tanAngle1.isInfinite || tanAngle1.isNaN ||
          tanAngle2.isInfinite || tanAngle2.isNaN) {
        debugPrint('⚠️ Geçersiz tan değeri');
        return 0.0;
      }

      double dist1 = height * tanAngle1;
      double dist2 = height * tanAngle2;

      // Yatay sapma
      double horizFov = fov * (screenSize.width / screenSize.height);
      double lateral1 = dist1 * tan((dx1 * horizFov) * pi / 180);
      double lateral2 = dist2 * tan((dx2 * horizFov) * pi / 180);

      // Pisagor
      double deltaX = lateral1 - lateral2;
      double deltaY = dist1 - dist2;

      double result = sqrt(pow(deltaX, 2) + pow(deltaY, 2));

      if (result.isInfinite || result.isNaN || result < 0) {
        debugPrint('⚠️ Geçersiz sonuç: $result');
        return 0.0;
      }

      return result.clamp(0.001, 100.0);

    } catch (e) {
      debugPrint('❌ Fotoğraf hesaplama hatası: $e');
      return 0.0;
    }
  }
}