// lib/ui/angle_measure_screen.dart
// Geliştirici: Mustafa Karaosman (mkmusti@gmail.com)
// Sürüm: 1.1.0 - Map Veri Yapısı ve lang Parametre Entegrasyonu

import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:provider/provider.dart';
import '../viewmodels/measurement_viewmodel.dart';
import '../models/measurement_mode.dart';
import '../services/camera_service.dart';
import '../services/translation_service.dart';
import '../widgets/hud_crosshair.dart';
import '../widgets/result_dialog.dart'; // ✅ Eklendi
import '../utils/app_constants.dart';

class AngleMeasureScreen extends StatefulWidget {
  final String lang;

  const AngleMeasureScreen({super.key, required this.lang});

  @override
  State<AngleMeasureScreen> createState() => _AngleMeasureScreenState();
}

class _AngleMeasureScreenState extends State<AngleMeasureScreen> {
  final CameraService _cameraService = CameraService();
  bool _isCameraReady = false;

  String t(String key) => AppTranslations.t(key, widget.lang);

  @override
  void initState() {
    super.initState();
    _initializeCamera();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = Provider.of<MeasurementViewModel>(context, listen: false);
      vm.setMode(MeasurementMode.angle);
      vm.initialize();
      vm.reset();
    });
  }

  Future<void> _initializeCamera() async {
    try {
      await _cameraService.acquire();
      if (mounted) {
        setState(() => _isCameraReady = true);
      }
    } catch (e) {
      debugPrint('❌ Kamera başlatılamadı: $e');
    }
  }

  @override
  void dispose() {
    _cameraService.release();
    super.dispose();
  }

  // ✅ DÜZELTİLDİ: List<String> yerine Map<String, String> kabul eder ve ResultDialog kullanır
  void _showResult(BuildContext context, Map<String, String> results) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => ResultDialog(
        results: results,
        lang: widget.lang,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MeasurementViewModel>();

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(t('menu_angle').toUpperCase(), style: const TextStyle(letterSpacing: 2)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Stack(
        children: [
          if (_isCameraReady && _cameraService.controller != null)
            Positioned.fill(child: CameraPreview(_cameraService.controller!))
          else
            const Center(child: CircularProgressIndicator(color: AppConstants.tealAccent)),

          const Center(child: HudCrosshair()),

          Column(
            children: [
              const SizedBox(height: 100),
              _buildInfoCard(vm),
              const Spacer(),
              _buildControlPanel(context, vm),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(MeasurementViewModel vm) {
    String instruction = "";
    if (widget.lang == 'tr') {
      switch (vm.capturedPoints.length) {
        case 0: instruction = "HEDEFLEYİN: Köşe (Merkez) noktasını işaretleyin"; break;
        case 1: instruction = "HEDEFLEYİN: İlk kol üzerindeki noktayı işaretleyin"; break;
        case 2: instruction = "HEDEFLEYİN: İkinci kol üzerindeki noktayı işaretleyin"; break;
        default: instruction = "Ölçüm hazır.";
      }
    } else {
      switch (vm.capturedPoints.length) {
        case 0: instruction = "AIM: Mark the Corner (Vertex) point"; break;
        case 1: instruction = "AIM: Mark the point on the first edge"; break;
        case 2: instruction = "AIM: Mark the point on the second edge"; break;
        default: instruction = "Measurement ready.";
      }
    }

    return Container(
      padding: const EdgeInsets.all(15),
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppConstants.tealAccent.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          Text(
            instruction,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: vm.capturedPoints.length / 3,
              backgroundColor: Colors.white10,
              color: AppConstants.tealAccent,
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlPanel(BuildContext context, MeasurementViewModel vm) {
    return Container(
      padding: const EdgeInsets.fromLTRB(30, 20, 30, 40),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.8),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            onPressed: () => vm.reset(),
            icon: const Icon(Icons.refresh_rounded, color: Colors.white70, size: 35),
          ),
          GestureDetector(
            onTap: vm.capturedPoints.length < 3 ? () {
              vm.capturePoint();
              if (vm.capturedPoints.length == 3) {
                // ✅ HATA ÇÖZÜMÜ: getFormattedResults artık Map döndürdüğü için uyumlu çalışır
                _showResult(context, vm.getFormattedResults());
              }
            } : null,
            child: Container(
              width: 85,
              height: 85,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black,
                border: Border.all(color: AppConstants.tealAccent, width: 3),
                boxShadow: [
                  BoxShadow(color: AppConstants.tealAccent.withValues(alpha: 0.3), blurRadius: 20, spreadRadius: 2)
                ],
              ),
              child: Icon(
                  vm.capturedPoints.length == 3 ? Icons.check : Icons.add_a_photo_rounded,
                  color: AppConstants.tealAccent,
                  size: 40
              ),
            ),
          ),
          Text(
            "${vm.capturedPoints.length}/3",
            style: const TextStyle(color: Colors.white54, fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ],
      ),
    );
  }
}