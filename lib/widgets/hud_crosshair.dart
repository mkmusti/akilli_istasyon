// lib/widgets/hud_crosshair.dart (İyileştirilmiş)
// ✅ Animasyon performansı optimize edildi
// ✅ Hata kontrolü eklendi

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/measurement_viewmodel.dart';
import '../utils/app_constants.dart';

class HudCrosshair extends StatefulWidget {
  const HudCrosshair({super.key});

  @override
  State<HudCrosshair> createState() => _HudCrosshairState();
}

class _HudCrosshairState extends State<HudCrosshair> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulseAnimation;
  bool _isActive = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    )..addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _controller.reverse();
      } else if (status == AnimationStatus.dismissed) {
        _controller.forward();
      }
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MeasurementViewModel>();
    _isActive = vm.isCrosshairActive;

    return GestureDetector(
      onTap: () {
        try {
          final newState = !_isActive;
          vm.toggleCrosshair(newState);

          if (newState) {
            vm.updateCrosshairDistance();
          }
        } catch (e) {
          debugPrint('❌ Crosshair toggle hatası: $e');
        }
      },
      onLongPress: () {
        if (_isActive) {
          _showDistanceLocked(context, vm.crosshairDistance);
        }
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) {
            // ✅ Animasyon değeri kontrolü
            final scale = _isActive ? _pulseAnimation.value.clamp(0.5, 1.5) : 1.0;

            return Transform.scale(
              scale: scale,
              child: CustomPaint(
                size: const Size(140, 140),
                painter: _CrosshairPainter(
                  isActive: _isActive,
                  distance: _isActive ? vm.crosshairDistance : 0,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _showDistanceLocked(BuildContext context, double distance) {
    // ✅ Geçerlilik kontrolü
    if (distance <= 0 || distance.isInfinite || distance.isNaN) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Geçersiz mesafe değeri'),
          backgroundColor: AppConstants.dangerColor,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        backgroundColor: AppConstants.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
          side: const BorderSide(color: AppConstants.tealAccent, width: 1),
        ),
        title: const Row(
          children: [
            Icon(Icons.location_on, color: AppConstants.tealAccent),
            SizedBox(width: 10),
            Text('Mesafe Sabitlendi', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: Text(
          '${AppConstants.formatDistance(distance)}\n\n'
              'Bu değer hafızaya alındı. Crosshair\'i tekrar tıklayarak '
              'gerçek zamanlı moda dönebilirsiniz.',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('TAMAM', style: TextStyle(color: AppConstants.tealAccent)),
          ),
        ],
      ),
    );
  }
}

class _CrosshairPainter extends CustomPainter {
  final bool isActive;
  final double distance;

  _CrosshairPainter({
    required this.isActive,
    required this.distance,
  });

  @override
  void paint(Canvas canvas, Size s) {
    final center = Offset(s.width / 2, s.height / 2);

    // Arka plan efekti
    if (isActive) {
      final haloPaint = Paint()
        ..color = AppConstants.tealAccent.withOpacity(0.1)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(center, 60, haloPaint);
    }

    // Ana crosshair çizgileri
    final linePaint = Paint()
      ..color = isActive ? AppConstants.tealAccent : Colors.cyanAccent.withOpacity(.8)
      ..strokeWidth = isActive ? 2.5 : 2.0
      ..style = PaintingStyle.stroke;

    // Yatay çizgiler
    canvas.drawLine(Offset(center.dx - 40, center.dy), Offset(center.dx - 10, center.dy), linePaint);
    canvas.drawLine(Offset(center.dx + 10, center.dy), Offset(center.dx + 40, center.dy), linePaint);

    // Dikey çizgiler
    canvas.drawLine(Offset(center.dx, center.dy - 40), Offset(center.dx, center.dy - 10), linePaint);
    canvas.drawLine(Offset(center.dx, center.dy + 10), Offset(center.dx, center.dy + 40), linePaint);

    // Merkez noktası
    final centerPaint = Paint()
      ..color = isActive ? AppConstants.tealAccent : Colors.cyanAccent.withOpacity(.8)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, isActive ? 8 : 6, centerPaint);

    // Mesafe yazısı
    if (isActive && distance > 0 && distance.isFinite) {
      final textPainter = TextPainter(
        text: TextSpan(
          text: AppConstants.formatDistance(distance),
          style: const TextStyle(
            color: AppConstants.tealAccent,
            fontSize: 11,
            fontWeight: FontWeight.bold,
            shadows: [
              Shadow(
                color: Colors.black87,
                blurRadius: 4,
                offset: Offset(1, 1),
              ),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      );

      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          center.dx - textPainter.width / 2,
          center.dy + 50,
        ),
      );
    }

    // Hedefleme noktaları (köşeler)
    if (isActive) {
      final dotPaint = Paint()
        ..color = AppConstants.tealAccent
        ..style = PaintingStyle.fill;

      const double dotSize = 4;
      const double offset = 25;

      canvas.drawCircle(Offset(center.dx - offset, center.dy - offset), dotSize, dotPaint);
      canvas.drawCircle(Offset(center.dx + offset, center.dy - offset), dotSize, dotPaint);
      canvas.drawCircle(Offset(center.dx - offset, center.dy + offset), dotSize, dotPaint);
      canvas.drawCircle(Offset(center.dx + offset, center.dy + offset), dotSize, dotPaint);
    }
  }

  @override
  bool shouldRepaint(_CrosshairPainter oldDelegate) {
    return oldDelegate.isActive != isActive ||
        oldDelegate.distance != distance;
  }
}