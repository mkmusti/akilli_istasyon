// Email: mkmusti@gmail.com
// Sürüm: Faz 1 - Işık Sensörü ve Flaş Yönetimi (AppConstants Entegrasyonu)

import 'dart:async';
import 'package:light_sensor/light_sensor.dart';
import 'package:camera/camera.dart';
import '../utils/app_constants.dart'; // ✅ EKLENDİ

class LightService {
  // ✅ AppConstants'tan eşik değerleri alındı
  static const double DARK_THRESHOLD = AppConstants.darkThreshold;
  static const double DIM_THRESHOLD = AppConstants.dimThreshold;

  StreamSubscription<int>? _lightSubscription;
  CameraController? _cameraController;

  double _currentLux = 0.0;
  bool _flashEnabled = false;
  bool _isManualMode = false;

  // --- Getters ---
  double get currentLux => _currentLux;
  bool get isFlashEnabled => _flashEnabled;

  /// Işık sensörünü ve dinleyiciyi başlat
  Future<void> initializeLightSensor(Function(double) onLuxChange) async {
    try {
      _lightSubscription = LightSensor.luxStream().listen((luxValue) {
        _currentLux = luxValue.toDouble();
        onLuxChange(_currentLux);

        // Eğer kullanıcı manuel müdahale etmediyse otomatik yönet
        if (!_isManualMode) {
          _autoManageFlash();
        }
      });
    } catch (e) {
      print('Işık sensörü hatası: $e');
    }
  }

  /// Kamera ve Flaş kontrolü için başlatma
  Future<void> initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return;

      _cameraController = CameraController(
        cameras.first,
        ResolutionPreset.low,
        enableAudio: false,
      );

      await _cameraController?.initialize();
    } catch (e) {
      print('Kamera/Flaş başlatma hatası: $e');
    }
  }

  /// Ortam ışığına göre otomatik flaş yönetimi
  void _autoManageFlash() {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    if (_currentLux < DARK_THRESHOLD && !_flashEnabled) {
      _setFlashMode(FlashMode.torch);
      _flashEnabled = true;
    } else if (_currentLux > DIM_THRESHOLD && _flashEnabled) {
      _setFlashMode(FlashMode.off);
      _flashEnabled = false;
    }
  }

  /// Flaş durumunu manuel değiştir (Toggle)
  Future<void> toggleFlash() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    _isManualMode = true; // Otomatik yönetimi devre dışı bırak

    if (_flashEnabled) {
      await _setFlashMode(FlashMode.off);
      _flashEnabled = false;
    } else {
      await _setFlashMode(FlashMode.torch);
      _flashEnabled = true;
    }
  }

  /// Flaş modunu ayarla
  Future<void> _setFlashMode(FlashMode mode) async {
    try {
      await _cameraController?.setFlashMode(mode);
    } catch (e) {
      print('Flaş ayar hatası: $e');
    }
  }

  /// UI için ışık durum raporu
  Map<String, dynamic> getLightReport() {
    String condition = AppConstants.getLightCondition(_currentLux); // ✅ AppConstants kullanıldı

    return {
      'currentLux': _currentLux,
      'flashEnabled': _flashEnabled,
      'isManualMode': _isManualMode,
      'isDark': _currentLux < DARK_THRESHOLD,
      'isDim': _currentLux >= DARK_THRESHOLD && _currentLux <= DIM_THRESHOLD,
      'isBright': _currentLux > DIM_THRESHOLD,
      'condition': condition, // ✅ AppConstants'tan gelen açıklama
      // Renk kodu döndür (UI kullanımı için)
      'color': _currentLux < DARK_THRESHOLD
          ? AppConstants.dangerColor // ✅ AppConstants kullanıldı
          : (_currentLux < DIM_THRESHOLD ? AppConstants.warningColor : AppConstants.successColor),
    };
  }

  void dispose() {
    _lightSubscription?.cancel();
    _cameraController?.dispose();
  }
}