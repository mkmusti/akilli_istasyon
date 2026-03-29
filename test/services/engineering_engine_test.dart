// test/services/engineering_engine_test.dart
// Unit testler - EngineeringEngine

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:geometri_olcer/services/engineering_engine.dart';
import 'package:geometri_olcer/models/point_3d.dart';
import 'package:geometri_olcer/models/measurement_mode.dart';

void main() {
  group('EngineeringEngine', () {

    test('calculateMagneticField returns correct magnitude', () {
      final result = EngineeringEngine.calculateMagneticField(3.0, 4.0, 0.0);
      expect(result, closeTo(5.0, 0.001)); // 3-4-5 üçgeni
    });

    test('rpmToPeriodMs converts correctly', () {
      expect(EngineeringEngine.rpmToPeriodMs(60.0), 1000); // 60 RPM = 1 saniye
      expect(EngineeringEngine.rpmToPeriodMs(120.0), 500); // 120 RPM = 0.5 saniye
      expect(EngineeringEngine.rpmToPeriodMs(0.0), 1000); // 0 RPM = fallback
    });

    test('calculateFromPhoto returns zero for invalid height', () {
      final result = EngineeringEngine.calculateFromPhoto(
        p1: const Offset(100, 100),
        p2: const Offset(200, 200),
        avgPitch: 45.0,
        height: -1.0, // Geçersiz yükseklik
        screenSize: const Size(1080, 1920),
      );
      expect(result, 0.0);
    });

    test('calculateFromPhoto returns zero for extreme pitch', () {
      final result = EngineeringEngine.calculateFromPhoto(
        p1: const Offset(100, 100),
        p2: const Offset(200, 200),
        avgPitch: 95.0, // Geçersiz açı
        height: 1.6,
        screenSize: const Size(1080, 1920),
      );
      expect(result, 0.0);
    });

    test('calculateFromPhoto returns valid result for normal input', () {
      final result = EngineeringEngine.calculateFromPhoto(
        p1: const Offset(540, 500),
        p2: const Offset(540, 1000),
        avgPitch: 45.0,
        height: 1.6,
        screenSize: const Size(1080, 1920),
      );

      // Sonuç pozitif ve makul sınırlar içinde olmalı
      expect(result, greaterThan(0.0));
      expect(result, lessThan(100.0));
    });

    test('convertUnit - Temperature conversions', () {
      // Celsius to Fahrenheit
      expect(
        EngineeringEngine.convertUnit(0, 'Celsius', 'Fahrenheit', 'Sıcaklık'),
        closeTo(32.0, 0.1),
      );

      // Fahrenheit to Celsius
      expect(
        EngineeringEngine.convertUnit(32, 'Fahrenheit', 'Celsius', 'Sıcaklık'),
        closeTo(0.0, 0.1),
      );

      // Celsius to Kelvin
      expect(
        EngineeringEngine.convertUnit(0, 'Celsius', 'Kelvin', 'Sıcaklık'),
        closeTo(273.15, 0.1),
      );
    });

    test('convertUnit - Length conversions', () {
      // Meters to centimeters
      expect(
        EngineeringEngine.convertUnit(1.0, 'm', 'cm', 'Uzunluk'),
        closeTo(100.0, 0.01),
      );

      // Kilometers to meters
      expect(
        EngineeringEngine.convertUnit(1.0, 'km', 'm', 'Uzunluk'),
        closeTo(1000.0, 0.01),
      );
    });

    test('analyze - Sphere with valid points', () {
      final points = [
        Point3D(x: 0, y: 0, z: 0),
        Point3D(x: 2, y: 0, z: 0), // 2 metre çap
      ];

      final result = EngineeringEngine.analyze(MeasurementMode.sphere, points);

      expect(result, isNotNull);
      expect(result!.containsKey('Yarıçap'), true);
      expect(result.containsKey('Hacim'), true);
      expect(result.containsKey('Yüzey Alanı'), true);
    });

    test('analyze - Returns null for insufficient points', () {
      final points = [Point3D(x: 0, y: 0, z: 0)];

      final result = EngineeringEngine.analyze(MeasurementMode.sphere, points);

      expect(result, isNull);
    });

    test('analyze - Angle calculation', () {
      final points = [
        Point3D(x: 1, y: 0, z: 0),
        Point3D(x: 0, y: 0, z: 0), // Merkez
        Point3D(x: 0, y: 1, z: 0),
      ];

      final result = EngineeringEngine.analyze(MeasurementMode.angle, points);

      expect(result, isNotNull);
      expect(result!.containsKey('Açı (Derece)'), true);
    });
  });
}