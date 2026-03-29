enum MeasurementMode {
  sphere,
  cylinder,
  triangularPrism,
  rectangularPrism,
  pyramid,           // Kare/Dikdörtgen Piramit (Taban 4 + Tepe 1 = 5 nokta)
  cone,              // Koni (Taban çap 2 + Tepe 1 = 3 nokta)
  angle,
  gps,
  level,
  distance,
}

extension MeasurementModeExtension on MeasurementMode {
  String get displayName {
    switch (this) {
      case MeasurementMode.sphere: return 'Küre';
      case MeasurementMode.cylinder: return 'Silindir';
      case MeasurementMode.triangularPrism: return 'Üçgen Prizma';
      case MeasurementMode.rectangularPrism: return 'Dikdörtgen Prizma';
      case MeasurementMode.pyramid: return 'Piramit';
      case MeasurementMode.cone: return 'Koni';
      case MeasurementMode.angle: return 'Açı Ölçer';
      case MeasurementMode.gps: return 'GPS Mesafe';
      case MeasurementMode.level: return 'Su Terazisi';
      case MeasurementMode.distance: return 'Mesafe';
    }
  }

  int get requiredPoints {
    switch (this) {
      case MeasurementMode.sphere: return 2;
      case MeasurementMode.cylinder: return 3;
      case MeasurementMode.triangularPrism: return 4;
      case MeasurementMode.rectangularPrism: return 5;
      case MeasurementMode.pyramid: return 5;
      case MeasurementMode.cone: return 3;
      case MeasurementMode.angle: return 3;
      case MeasurementMode.gps: return 2;
      case MeasurementMode.distance: return 2;
      case MeasurementMode.level: return 0;
    }
  }

  String get icon {
    switch (this) {
      case MeasurementMode.sphere: return '⚪';
      case MeasurementMode.cylinder: return '🛢️';
      case MeasurementMode.triangularPrism: return '🔺';
      case MeasurementMode.rectangularPrism: return '📦';
      case MeasurementMode.pyramid: return '▲';
      case MeasurementMode.cone: return '🍦';
      case MeasurementMode.angle: return '📐';
      case MeasurementMode.gps: return '🌍';
      case MeasurementMode.level: return '⚖️';
      case MeasurementMode.distance: return '📏';
    }
  }
}