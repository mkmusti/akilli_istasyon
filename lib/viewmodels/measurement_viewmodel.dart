// lib/viewmodels/measurement_viewmodel.dart
// Geliştirici: Mustafa Karaosman (mkmusti@gmail.com)
// Güncelleme: Map tabanlı sonuç raporlama ve performans optimizasyonu

import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:light_sensor/light_sensor.dart';
import '../models/measurement_mode.dart';
import '../models/point_3d.dart';
import '../services/engineering_engine.dart';
import '../utils/kalman_filter.dart';
import '../utils/throttle.dart';
import '../utils/app_constants.dart';

class MeasurementViewModel extends ChangeNotifier {
  MeasurementMode activeMode = MeasurementMode.sphere;
  List<Point3D> capturedPoints = [];

  // Crosshair (Hedefleyici) değerleri
  double _crosshairDistance = 0.0;
  bool _isCrosshairActive = false;

  // Kalman filtreler (Gürültü azaltma)
  final KalmanFilter _pitchFilter = KalmanFilter(Q: AppConstants.kalmanQDefault, R: AppConstants.kalmanRDefault);
  final KalmanFilter _rollFilter = KalmanFilter(Q: AppConstants.kalmanQDefault, R: AppConstants.kalmanRDefault);
  final KalmanFilter _headingFilter = KalmanFilter(Q: 0.05, R: 0.3);

  // Performans optimizasyon araçları
  late final Throttle _uiThrottle = Throttle(duration: const Duration(milliseconds: 50));
  late final Debounce _crosshairDebounce = Debounce(duration: const Duration(milliseconds: 100));

  double currentX = 0.0;
  double currentY = 0.0;
  double currentZ = 0.0;

  double _currentLux = 0.0;
  double _pitch = 0.0;
  double _roll = 0.0;
  double _heading = 0.0;
  double _userHeight = AppConstants.defaultUserHeight;

  StreamSubscription? _accelerometerSub;
  StreamSubscription? _magnetometerSub;
  StreamSubscription? _lightSub;

  bool _isInitialized = false;
  bool _isDisposed = false;

  // Getters
  double get pitch => _pitch;
  double get roll => _roll;
  double get heading => _heading;
  double get currentLux => _currentLux;
  double get crosshairDistance => _crosshairDistance;
  bool get isCrosshairActive => _isCrosshairActive;
  double get userHeight => _userHeight;

  /// Hedeflenen noktanın trigonometrik mesafesini hesaplar
  double get crosshairTargetDistance {
    if (_pitch <= AppConstants.minAngleThreshold || _pitch >= AppConstants.maxAngleThreshold) return 0.0;

    double pitchRad = _pitch * math.pi / 180;
    double tanValue = math.tan(pitchRad);

    if (tanValue.abs() < 0.001) return 0.0;

    double distance = _userHeight / tanValue;

    if (distance.isInfinite || distance.isNaN || distance < 0) return 0.0;
    return distance.clamp(0.1, 1000.0);
  }

  void toggleCrosshair(bool active) {
    _isCrosshairActive = active;
    notifyListeners();
  }

  void updateCrosshairDistance() {
    if (_isCrosshairActive && !_isDisposed) {
      _crosshairDebounce.call(() {
        if (!_isDisposed) {
          _crosshairDistance = crosshairTargetDistance;
          notifyListeners();
        }
      });
    }
  }

  double get distance {
    if (_isCrosshairActive && _crosshairDistance > 0) return _crosshairDistance;
    if (_pitch.abs() < AppConstants.minAngleThreshold || _pitch.abs() > AppConstants.maxAngleThreshold) return 0.0;

    double calculated = _userHeight * math.tan((90 - _pitch.abs()) * math.pi / 180);
    if (calculated.isInfinite || calculated.isNaN) return 0.0;
    return calculated.clamp(0.0, 1000.0);
  }

  bool get canCapture => capturedPoints.length < activeMode.requiredPoints;

  void initialize() {
    if (_isInitialized) return;

    try {
      // İvmeölçer (Pitch & Roll)
      _accelerometerSub = accelerometerEventStream().listen((event) {
        if (_isDisposed) return;
        currentX = event.x;
        currentY = event.y;
        currentZ = event.z;

        double rawPitch = math.atan2(-event.x, math.sqrt(event.y * event.y + event.z * event.z)) * (180 / math.pi);
        double rawRoll = math.atan2(event.y, event.z) * (180 / math.pi);

        _pitch = _pitchFilter.update(rawPitch);
        _roll = _rollFilter.update(rawRoll);

        if (_isCrosshairActive) updateCrosshairDistance();

        _uiThrottle.call(() { if (!_isDisposed) notifyListeners(); });
      });

      // Manyetometre (Heading/Pusula)
      _magnetometerSub = magnetometerEventStream().listen((event) {
        if (_isDisposed) return;
        double rawHeading = math.atan2(event.y, event.x) * (180 / math.pi);
        rawHeading = (rawHeading < 0) ? rawHeading + 360 : rawHeading;
        _heading = _headingFilter.update(rawHeading);
        _uiThrottle.call(() { if (!_isDisposed) notifyListeners(); });
      });

      // Işık Sensörü
      LightSensor.luxStream().listen((lux) {
        if (_isDisposed) return;
        _currentLux = lux.toDouble();
        _uiThrottle.call(() { if (!_isDisposed) notifyListeners(); });
      });

      _isInitialized = true;
    } catch (e) {
      debugPrint('❌ Başlatma hatası: $e');
    }
  }

  void updateHeight(double newHeight) {
    if (newHeight < 0.1 || newHeight > 3.0) return;
    _userHeight = newHeight;
    if (_isCrosshairActive) updateCrosshairDistance();
    notifyListeners();
  }

  void setMode(MeasurementMode mode) {
    activeMode = mode;
    capturedPoints.clear();
    notifyListeners();
  }

  void capturePoint() {
    if (canCapture) {
      capturedPoints.add(Point3D(x: currentX, y: currentY, z: currentZ));
      notifyListeners();
    }
  }

  void reset() {
    capturedPoints.clear();
    notifyListeners();
  }

  /// ✅ DÜZELTİLDİ: List<String> yerine Map<String, String> döndürür.
  /// Bu sayede ResultDialog ile olan tip uyuşmazlığı giderilmiştir.
  Map<String, String> getFormattedResults() {
    try {
      final rawResults = EngineeringEngine.analyze(activeMode, capturedPoints);
      if (rawResults == null) return {"Hata": "Veri yetersiz"};

      // Tüm sonuçları String Map yapısına dönüştürür
      return rawResults.map((key, value) => MapEntry(key, value.toString()));
    } catch (e) {
      debugPrint('❌ Hesaplama hatası: $e');
      return {"Hata": "Hesaplama yapılamadı"};
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _accelerometerSub?.cancel();
    _magnetometerSub?.cancel();
    _lightSub?.cancel();
    _uiThrottle.dispose();
    _crosshairDebounce.dispose();
    super.dispose();
  }
}