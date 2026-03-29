// lib/ui/physics_screen.dart
// Geliştirici: Mustafa Karaosman (mkmusti@gmail.com)
// Faz 1 - Titreşim ve Sismograf Analiz Ekranı (Tam Yerelleştirme)

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../utils/app_constants.dart';
import '../services/translation_service.dart'; // ✅ EKLENDİ

class PhysicsScreen extends StatefulWidget {
  final String lang; // ✅ EKLENDİ

  const PhysicsScreen({super.key, required this.lang});

  @override
  State<PhysicsScreen> createState() => _PhysicsScreenState();
}

class _PhysicsScreenState extends State<PhysicsScreen> {
  double _accTotal = 0.0;
  late List<double> _accHistory;
  StreamSubscription? _accSub;

  // Çeviri yardımcısı
  String t(String key) => AppTranslations.t(key, widget.lang);

  @override
  void initState() {
    super.initState();
    _accHistory = List.generate(AppConstants.seismicHistorySize, (index) => 0.0);

    _accSub = accelerometerEvents.listen((event) {
      // Bileşke ivme (Yerçekimi dahil)
      if (mounted) {
        setState(() {
          _accTotal = event.x.abs() + event.y.abs() + event.z.abs();
          _accHistory.removeAt(0);
          _accHistory.add(_accTotal);
        });
      }
    });
  }

  @override
  void dispose() {
    _accSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ✅ AppConstants'tan eşik değeri kullanıldı
    bool isShaking = _accTotal > AppConstants.shakeThreshold;

    return Scaffold(
      backgroundColor: AppConstants.darkBackground,
      appBar: AppBar(
        title: Text(t('hlp_seismic_t').toUpperCase(), style: const TextStyle(letterSpacing: 1.5, fontSize: 16)),
        backgroundColor: AppConstants.darkBackground,
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          const SizedBox(height: 50),
          _buildLiveDisplay(isShaking),
          const SizedBox(height: 50),
          Text(
              widget.lang == 'tr' ? "ANLIK SARSINTI GRAFİĞİ" : "REAL-TIME SEISMIC CHART",
              style: const TextStyle(color: AppConstants.tealAccent, fontSize: 10, letterSpacing: 2)
          ),
          const SizedBox(height: 20),
          _buildSeismicChart(),
          const Spacer(),
          _buildInfoPanel(isShaking),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildLiveDisplay(bool shaking) {
    return Center(
      child: Column(
        children: [
          Text(
            _accTotal.toStringAsFixed(2),
            style: TextStyle(
                fontSize: 54,
                fontWeight: FontWeight.bold,
                color: shaking ? AppConstants.dangerColor : AppConstants.tealAccent,
                fontFamily: 'monospace'
            ),
          ),
          const Text("m/s²", style: TextStyle(color: Colors.white38, letterSpacing: 2)),
        ],
      ),
    );
  }

  Widget _buildSeismicChart() {
    return Container(
      height: 180,
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 25),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppConstants.cardBackground,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        border: Border.all(color: Colors.white10),
      ),
      child: CustomPaint(
        painter: SeismicPainter(data: _accHistory),
      ),
    );
  }

  Widget _buildInfoPanel(bool shaking) {
    return Container(
      padding: AppConstants.defaultPadding,
      margin: const EdgeInsets.symmetric(horizontal: 25),
      decoration: BoxDecoration(
        color: shaking ? AppConstants.dangerColor.withOpacity(0.1) : AppConstants.cardBackground,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        border: Border.all(
            color: shaking ? AppConstants.dangerColor : AppConstants.tealAccent.withOpacity(0.3)
        ),
      ),
      child: Row(
        children: [
          Icon(
              shaking ? Icons.warning_amber_rounded : Icons.vibration,
              color: shaking ? AppConstants.dangerColor : AppConstants.tealAccent
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              shaking ? t('phy_warning') : t('phy_stable'),
              style: TextStyle(
                  color: shaking ? AppConstants.dangerColor : Colors.white70,
                  fontWeight: FontWeight.bold,
                  fontSize: 12
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SeismicPainter extends CustomPainter {
  final List<double> data;
  SeismicPainter({required this.data});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;
    final paint = Paint()
      ..color = AppConstants.tealAccent
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    final path = Path();
    double xStep = size.width / (data.length - 1);

    path.moveTo(0, size.height / 2);
    for (int i = 0; i < data.length; i++) {
      double x = i * xStep;
      // İvme verisini görselleştirmek için ölçeklendiriyoruz
      // 9.81 yerçekimi olduğu için grafiğin ortalanması sağlanır
      double y = size.height - ((data[i] / 30.0) * size.height).clamp(0.0, size.height);
      path.lineTo(x, y);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => true;
}