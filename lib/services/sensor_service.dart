// Dosya tamamı SENİN PAYLAŞTIĞIN KOD + AppConstants entegrasyonu
// Email: mkmusti@gmail.com
// Sürüm: Faz 1 - Sensör Füzyonu ve Kalibrasyon

import 'dart:async';
import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:flutter_compass/flutter_compass.dart';
import '../utils/kalman_filter.dart';
import '../models/point_3d.dart';
import '../utils/app_constants.dart'; // ✅ EKLENDİ

/// SENSÖR FÜZYONU – Pitch/Roll/Heading + Mesafe Hesabı + 3D Nokta Üretimi
/// 🔥 Kalman filtresi ile stabilize edilmiş veri
class SensorService {

  static const double GRAVITY = AppConstants.gravity; // ✅ AppConstants kullanıldı

  final KalmanFilter _pitchFilter = KalmanFilter(
      Q: AppConstants.kalmanQDefault,
      R: AppConstants.kalmanRDefault
  );
  final KalmanFilter _rollFilter  = KalmanFilter(
      Q: AppConstants.kalmanQDefault,
      R: AppConstants.kalmanRDefault
  );
  final KalmanFilter _headingFilter = KalmanFilter(Q: 0.05, R: 0.3);

  StreamSubscription? _accelSubscription;
  StreamSubscription? _compassSubscription;

  double _pitch = 0.0;
  double _roll  = 0.0;
  double _heading = 0.0;
  double _distance = 0.0;
  double _userHeight = AppConstants.defaultUserHeight; // ✅ AppConstants kullanıldı

  double get pitch => _pitch;
  double get roll  => _roll;
  double get heading => _heading;
  double get distance => _distance;

  /// Başlatıcı
  void initialize({
    required double userHeight,
    required Function(Map<String,dynamic>) onData,
  }) {
    _userHeight = userHeight;

    _accelSubscription = accelerometerEvents.listen((event){
      double rawRoll  = atan2(event.x, sqrt(event.y*event.y+event.z*event.z))*180/pi;
      double rawPitch = atan2(event.y, sqrt(event.x*event.x+event.z*event.z))*180/pi;

      _roll  = _rollFilter.update(rawRoll);
      _pitch = _pitchFilter.update(rawPitch);
      _calculateDistance();

      onData(_getReport());
    });

    _compassSubscription = FlutterCompass.events?.listen((event){
      if(event.heading!=null){
        _heading = _headingFilter.update(event.heading!);
        onData(_getReport());
      }
    });
  }

  void updateHeight(double h){
    _userHeight = h;
    _calculateDistance();
  }

  void _calculateDistance(){
    double pitchRad = _pitch.abs()*pi/180;

    // ✅ AppConstants'tan açı eşikleri kullanıldı
    if(_pitch.abs() < AppConstants.minAngleThreshold ||
        _pitch.abs() > AppConstants.maxAngleThreshold){
      _distance = double.infinity;
    } else{
      _distance = _userHeight/tan(pitchRad);
    }
  }

  Point3D capturePoint(){
    double headingRad = _heading*pi/180;
    return Point3D(
      x:_distance*sin(headingRad),
      y:_distance*cos(headingRad),
      z:0,
    );
  }

  Map<String,dynamic> _getReport()=> {
    'pitch':_pitch,'roll':_roll,'heading':_heading,'distance':_distance,
  };

  void dispose(){
    _accelSubscription?.cancel();
    _compassSubscription?.cancel();
  }
}