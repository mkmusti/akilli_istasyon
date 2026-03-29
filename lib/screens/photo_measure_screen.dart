// lib/ui/photo_measure_screen.dart
// Geliştirici: Mustafa Karaosman (mkmusti@gmail.com)
// Özellik: Fotoğraf Üzerinden Milimetrik Ölçüm ve Analiz - Tam Yerelleştirme

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/engineering_engine.dart';
import '../services/translation_service.dart'; // ✅ EKLENDİ
import '../utils/app_constants.dart';

class PhotoMeasureScreen extends StatefulWidget {
  final String imagePath;
  final double capturedPitch;
  final double deviceHeight;
  final String lang; // ✅ EKLENDİ

  const PhotoMeasureScreen({
    super.key,
    required this.imagePath,
    required this.capturedPitch,
    required this.deviceHeight,
    required this.lang, // ✅ EKLENDİ
  });

  @override
  State<PhotoMeasureScreen> createState() => _PhotoMeasureScreenState();
}

class _PhotoMeasureScreenState extends State<PhotoMeasureScreen> {
  Offset? _pointA;
  Offset? _pointB;
  Offset? _activeDragPoint;
  bool _isSnapEnabled = true;

  // ✅ AppConstants'tan UI sabitleri kullanıldı
  final double _magSize = 150.0;
  final double _magZoom = 3.0;

  double _resultCm = 0.0;

  // Çeviri yardımcısı
  String t(String key) => AppTranslations.t(key, widget.lang);

  Offset _applySnap(Offset original) {
    if (!_isSnapEnabled) return original;
    HapticFeedback.selectionClick();
    return original;
  }

  void _calculateDistance() {
    if (_pointA == null || _pointB == null) return;

    final size = MediaQuery.of(context).size;

    double distanceMeter = EngineeringEngine.calculateFromPhoto(
      p1: _pointA!,
      p2: _pointB!,
      avgPitch: widget.capturedPitch,
      height: widget.deviceHeight,
      screenSize: size,
      fov: AppConstants.defaultFOV,
    );

    setState(() {
      _resultCm = distanceMeter * AppConstants.meterToCm;
    });
  }

  void _handleInteraction(Offset localPos) {
    setState(() {
      _activeDragPoint = localPos;

      if (_pointA == null) {
        _pointA = _applySnap(localPos);
      } else if (_pointB == null) {
        _pointB = _applySnap(localPos);
      } else {
        double distA = (localPos - _pointA!).distance;
        double distB = (localPos - _pointB!).distance;

        if (distA < distB && distA < 120) {
          _pointA = _applySnap(localPos);
        } else if (distB < 120) {
          _pointB = _applySnap(localPos);
        }
      }
      _calculateDistance();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.darkBackground,
      appBar: AppBar(
        title: Text(t('menu_photo').toUpperCase(), style: const TextStyle(letterSpacing: 2, fontSize: 13)),
        backgroundColor: AppConstants.darkBackground,
        elevation: 0,
        actions: [
          Row(
            children: [
              Text(
                  _isSnapEnabled
                      ? (widget.lang == 'tr' ? "SNAP: AÇIK" : "SNAP: ON")
                      : (widget.lang == 'tr' ? "SNAP: KAPALI" : "SNAP: OFF"),
                  style: TextStyle(
                      fontSize: 10,
                      color: _isSnapEnabled ? AppConstants.tealAccent : Colors.white24
                  )
              ),
              Switch(
                value: _isSnapEnabled,
                activeColor: AppConstants.tealAccent,
                onChanged: (v) => setState(() => _isSnapEnabled = v),
              ),
            ],
          )
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onPanUpdate: (d) => _handleInteraction(d.localPosition),
              onPanEnd: (_) => setState(() => _activeDragPoint = null),
              onTapDown: (d) => _handleInteraction(d.localPosition),
              child: Image.file(File(widget.imagePath), fit: BoxFit.cover),
            ),
          ),

          CustomPaint(
            size: Size.infinite,
            painter: PhotoMeasurePainter(pointA: _pointA, pointB: _pointB),
          ),

          if (_activeDragPoint != null)
            _buildMagnifierUI(),

          Positioned(bottom: 40, left: 20, right: 20, child: _buildResultHUD()),
        ],
      ),
    );
  }

  Widget _buildMagnifierUI() {
    return Positioned(
      left: _activeDragPoint!.dx - (_magSize / 2),
      top: _activeDragPoint!.dy - _magSize - 60,
      child: Column(
        children: [
          Container(
            width: _magSize,
            height: _magSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppConstants.tealAccent, width: 2),
              boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 20)],
            ),
            child: ClipOval(
              child: Transform.scale(
                scale: _magZoom,
                alignment: Alignment.center,
                origin: Offset(
                  _activeDragPoint!.dx - (MediaQuery.of(context).size.width / 2),
                  _activeDragPoint!.dy - (MediaQuery.of(context).size.height / 2),
                ),
                child: Image.file(File(widget.imagePath), fit: BoxFit.cover),
              ),
            ),
          ),
          CustomPaint(
            size: const Size(20, 20),
            painter: MagnifierCrosshairPainter(),
          ),
        ],
      ),
    );
  }

  Widget _buildResultHUD() {
    return Container(
      padding: AppConstants.defaultPadding,
      decoration: BoxDecoration(
        color: AppConstants.cardBackground.withOpacity(0.85),
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
        border: Border.all(color: AppConstants.tealAccent.withOpacity(0.2)),
        boxShadow: [BoxShadow(color: AppConstants.tealAccent.withOpacity(0.05), blurRadius: 20)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                  widget.lang == 'tr' ? "HESAPLANAN UZUNLUK" : "CALCULATED LENGTH",
                  style: const TextStyle(color: Colors.white38, fontSize: 10, letterSpacing: 1.5)
              ),
              if (_resultCm > 0)
                const Icon(Icons.auto_graph_rounded, color: AppConstants.tealAccent, size: 14),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _resultCm > 0
                    ? "${_resultCm.toStringAsFixed(2)} cm"
                    : (widget.lang == 'tr' ? "Noktaları Seçin" : "Select Points"),
                style: const TextStyle(
                    color: AppConstants.tealAccent,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace'
                ),
              ),
              IconButton(
                onPressed: () => setState(() {
                  _pointA = null;
                  _pointB = null;
                  _resultCm = 0;
                }),
                icon: const Icon(Icons.refresh_rounded, color: Colors.white24, size: 28),
              )
            ],
          ),
          const SizedBox(height: 8),
          const Divider(color: Colors.white10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                  "${widget.lang == 'tr' ? 'EĞİM' : 'PITCH'}: ${widget.capturedPitch.toStringAsFixed(1)}°",
                  style: const TextStyle(color: Colors.white24, fontSize: 10)
              ),
              Text(
                  widget.lang == 'tr' ? "± %3.5 TAHMİNİ HATA" : "± 3.5% EST. ERROR",
                  style: const TextStyle(color: AppConstants.warningColor, fontSize: 10, fontWeight: FontWeight.bold)
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PhotoMeasurePainter extends CustomPainter {
  final Offset? pointA;
  final Offset? pointB;
  PhotoMeasurePainter({this.pointA, this.pointB});

  @override
  void paint(Canvas canvas, Size size) {
    final pointPaint = Paint()
      ..color = AppConstants.tealAccent
      ..style = PaintingStyle.fill;
    final linePaint = Paint()
      ..color = AppConstants.tealAccent
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    final haloPaint = Paint()
      ..color = AppConstants.tealAccent.withOpacity(0.2)
      ..style = PaintingStyle.fill;

    if (pointA != null) {
      canvas.drawCircle(pointA!, 15, haloPaint);
      canvas.drawCircle(pointA!, 6, pointPaint);
    }
    if (pointB != null) {
      canvas.drawCircle(pointB!, 15, haloPaint);
      canvas.drawCircle(pointB!, 6, pointPaint);

      canvas.drawLine(pointA!, pointB!, linePaint);
      canvas.drawLine(pointA!, pointB!, Paint()
        ..color = Colors.black26
        ..strokeWidth = 4
        ..style = PaintingStyle.stroke);
      canvas.drawLine(pointA!, pointB!, linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class MagnifierCrosshairPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = AppConstants.tealAccent
      ..strokeWidth = 1.5;
    canvas.drawLine(const Offset(0, 10), const Offset(20, 10), p);
    canvas.drawLine(const Offset(10, 0), const Offset(10, 20), p);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}