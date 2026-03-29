// test/models/point_3d_test.dart
// Unit testler - Point3D

import 'package:flutter_test/flutter_test.dart';
import 'package:geometri_olcer/models/point_3d.dart';
import 'dart:math';

void main() {
  group('Point3D', () {

    test('magnitude - Origin point', () {
      final point = Point3D(x: 0, y: 0, z: 0);
      expect(point.magnitude, 0.0);
    });

    test('magnitude - 3-4-5 triangle', () {
      final point = Point3D(x: 3, y: 4, z: 0);
      expect(point.magnitude, closeTo(5.0, 0.001));
    });

    test('magnitude - 3D point', () {
      final point = Point3D(x: 1, y: 2, z: 2);
      expect(point.magnitude, closeTo(3.0, 0.001)); // sqrt(1+4+4)=3
    });

    test('dot product - Perpendicular vectors', () {
      final p1 = Point3D(x: 1, y: 0, z: 0);
      final p2 = Point3D(x: 0, y: 1, z: 0);

      expect(p1.dot(p2), closeTo(0.0, 0.001));
    });

    test('dot product - Parallel vectors', () {
      final p1 = Point3D(x: 1, y: 0, z: 0);
      final p2 = Point3D(x: 2, y: 0, z: 0);

      expect(p1.dot(p2), closeTo(2.0, 0.001));
    });

    test('distanceTo - Same point', () {
      final p1 = Point3D(x: 1, y: 2, z: 3);
      final p2 = Point3D(x: 1, y: 2, z: 3);

      expect(p1.distanceTo(p2), closeTo(0.0, 0.001));
    });

    test('distanceTo - Known distance', () {
      final p1 = Point3D(x: 0, y: 0, z: 0);
      final p2 = Point3D(x: 3, y: 4, z: 0);

      expect(p1.distanceTo(p2), closeTo(5.0, 0.001));
    });

    test('distanceTo - 3D distance', () {
      final p1 = Point3D(x: 0, y: 0, z: 0);
      final p2 = Point3D(x: 1, y: 1, z: 1);

      expect(p1.distanceTo(p2), closeTo(sqrt(3), 0.001));
    });

    test('vectorTo - Creates correct vector', () {
      final p1 = Point3D(x: 1, y: 2, z: 3);
      final p2 = Point3D(x: 4, y: 6, z: 9);

      final vector = p1.vectorTo(p2);

      expect(vector.x, 3.0);
      expect(vector.y, 4.0);
      expect(vector.z, 6.0);
    });

    test('angleBetween - Perpendicular vectors (90 degrees)', () {
      final v1 = Point3D(x: 1, y: 0, z: 0);
      final v2 = Point3D(x: 0, y: 1, z: 0);

      final angle = Point3D.angleBetween(v1, v2);

      expect(angle, closeTo(90.0, 0.1));
    });

    test('angleBetween - Parallel vectors (0 degrees)', () {
      final v1 = Point3D(x: 1, y: 0, z: 0);
      final v2 = Point3D(x: 2, y: 0, z: 0);

      final angle = Point3D.angleBetween(v1, v2);

      expect(angle, closeTo(0.0, 0.1));
    });

    test('angleBetween - Opposite vectors (180 degrees)', () {
      final v1 = Point3D(x: 1, y: 0, z: 0);
      final v2 = Point3D(x: -1, y: 0, z: 0);

      final angle = Point3D.angleBetween(v1, v2);

      expect(angle, closeTo(180.0, 0.1));
    });

    test('angleBetween - 45 degree vectors', () {
      final v1 = Point3D(x: 1, y: 0, z: 0);
      final v2 = Point3D(x: 1, y: 1, z: 0);

      final angle = Point3D.angleBetween(v1, v2);

      expect(angle, closeTo(45.0, 0.1));
    });

    test('angleBetweenThreePoints - Right angle', () {
      final center = Point3D(x: 0, y: 0, z: 0);
      final p1 = Point3D(x: 1, y: 0, z: 0);
      final p2 = Point3D(x: 0, y: 1, z: 0);

      final angle = Point3D.angleBetweenThreePoints(center, p1, p2);

      expect(angle, closeTo(90.0, 0.1));
    });

    test('angleBetweenThreePoints - Straight line (180 degrees)', () {
      final center = Point3D(x: 0, y: 0, z: 0);
      final p1 = Point3D(x: 1, y: 0, z: 0);
      final p2 = Point3D(x: -1, y: 0, z: 0);

      final angle = Point3D.angleBetweenThreePoints(center, p1, p2);

      expect(angle, closeTo(180.0, 0.1));
    });

    test('Zero magnitude vectors - Edge case', () {
      final v1 = Point3D(x: 0, y: 0, z: 0);
      final v2 = Point3D(x: 1, y: 0, z: 0);

      final angle = Point3D.angleBetween(v1, v2);

      // Sıfır vektör için açı 0 döner (magnitude kontrolü)
      expect(angle, 0.0);
    });
  });
}