import 'package:flutter/material.dart';
import '../models/point_3d.dart';
import '../models/measurement_mode.dart';

// Geliştirici: Mustafa Karaosman (mkmusti@gmail.com)
// Özellik: 3D Tel Kafes (Wireframe) Çizici

class WireframePainter extends CustomPainter {
  final List<Point3D> points;
  final double rotationY;
  final MeasurementMode mode;

  WireframePainter({
    required this.points,
    required this.rotationY,
    required this.mode,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final paint = Paint()
      ..color = Colors.tealAccent
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final pointPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Merkezi hesapla
    final center = Offset(size.width / 2, size.height / 2);

    // Noktaları ve aralarındaki çizgileri çiz
    for (int i = 0; i < points.length; i++) {
      // 3D'den 2D'ye izdüşüm (Projection)
      // rotationY parametresini burada matematiksel modeline dahil edebilirsin
      final currentPos = Offset(center.dx + points[i].x, center.dy + points[i].y);

      // Noktayı çiz
      canvas.drawCircle(currentPos, 4, pointPaint);

      // Çizgileri bağla (Mode'a göre mantık değişebilir, burada sıralı bağlantı yapılmıştır)
      if (i > 0) {
        final prevPos = Offset(center.dx + points[i-1].x, center.dy + points[i-1].y);
        canvas.drawLine(prevPos, currentPos, paint);
      }
    }

    // Özel Mod Çizimleri (Örn: Küre veya Prizma tamamlandığında kapatma çizgileri)
    if (points.length == mode.requiredPoints && points.length > 2) {
      final firstPos = Offset(center.dx + points.first.x, center.dy + points.first.y);
      final lastPos = Offset(center.dx + points.last.x, center.dy + points.last.y);
      canvas.drawLine(lastPos, firstPos, paint..color = Colors.tealAccent.withOpacity(0.5));
    }
  }

  // HATANIN DÜZELTİLDİĞİ YER:
  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    // oldDelegate'i açıkça WireframePainter tipine dönüştürüyoruz.
    // Böylece points, rotationY ve mode özelliklerine erişim hatası giderilir.
    if (oldDelegate is! WireframePainter) return true;

    final old = oldDelegate;

    return old.points.length != points.length ||
        old.rotationY != rotationY ||
        old.mode != mode;
  }

// Mevcut dosyanızda başka yardımcı fonksiyonlar varsa
// kuralımız gereği onları da buraya (aşağıya) eklemeye devam edebilirsiniz.
}