/// Birim dönüşüm servisi
enum LengthUnit {
  auto,  // Otomatik seçim
  meter,
  centimeter,
  millimeter,
  inch,
  foot,
}

enum AreaUnit {
  auto,
  squareMeter,
  squareCentimeter,
  squareInch,
  squareFoot,
}

enum VolumeUnit {
  auto,
  cubicMeter,
  cubicCentimeter,
  liter,
  cubicInch,
  cubicFoot,
  gallon,
}

class UnitService {
  /// Uzunluk dönüşümü
  static String formatLength(double meters, LengthUnit unit) {
    if (unit == LengthUnit.auto) {
      unit = _autoSelectLength(meters);
    }

    switch (unit) {
      case LengthUnit.meter:
        return '${meters.toStringAsFixed(2)} m';
      case LengthUnit.centimeter:
        return '${(meters * 100).toStringAsFixed(1)} cm';
      case LengthUnit.millimeter:
        return '${(meters * 1000).toStringAsFixed(0)} mm';
      case LengthUnit.inch:
        return '${(meters * 39.3701).toStringAsFixed(2)} in';
      case LengthUnit.foot:
        return '${(meters * 3.28084).toStringAsFixed(2)} ft';
      default:
        return '${meters.toStringAsFixed(2)} m';
    }
  }

  /// Alan dönüşümü
  static String formatArea(double squareMeters, AreaUnit unit) {
    if (unit == AreaUnit.auto) {
      unit = _autoSelectArea(squareMeters);
    }

    switch (unit) {
      case AreaUnit.squareMeter:
        return '${squareMeters.toStringAsFixed(3)} m²';
      case AreaUnit.squareCentimeter:
        return '${(squareMeters * 10000).toStringAsFixed(1)} cm²';
      case AreaUnit.squareInch:
        return '${(squareMeters * 1550.0031).toStringAsFixed(2)} in²';
      case AreaUnit.squareFoot:
        return '${(squareMeters * 10.7639).toStringAsFixed(3)} ft²';
      default:
        return '${squareMeters.toStringAsFixed(3)} m²';
    }
  }

  /// Hacim dönüşümü
  static String formatVolume(double cubicMeters, VolumeUnit unit) {
    if (unit == VolumeUnit.auto) {
      unit = _autoSelectVolume(cubicMeters);
    }

    switch (unit) {
      case VolumeUnit.cubicMeter:
        return '${cubicMeters.toStringAsFixed(4)} m³';
      case VolumeUnit.cubicCentimeter:
        return '${(cubicMeters * 1e6).toStringAsFixed(1)} cm³';
      case VolumeUnit.liter:
        return '${(cubicMeters * 1000).toStringAsFixed(2)} L';
      case VolumeUnit.cubicInch:
        return '${(cubicMeters * 61023.7441).toStringAsFixed(2)} in³';
      case VolumeUnit.cubicFoot:
        return '${(cubicMeters * 35.3147).toStringAsFixed(3)} ft³';
      case VolumeUnit.gallon:
        return '${(cubicMeters * 264.172).toStringAsFixed(2)} gal';
      default:
        return '${cubicMeters.toStringAsFixed(4)} m³';
    }
  }

  /// Açı formatı
  static String formatAngle(double degrees) {
    return '${degrees.toStringAsFixed(1)}°';
  }

  /// Akıllı uzunluk birimi seçimi
  static LengthUnit _autoSelectLength(double meters) {
    if (meters < 0.01) {
      return LengthUnit.millimeter;
    } else if (meters < 1.0) {
      return LengthUnit.centimeter;
    } else {
      return LengthUnit.meter;
    }
  }

  /// Akıllı alan birimi seçimi
  static AreaUnit _autoSelectArea(double squareMeters) {
    if (squareMeters < 0.01) {
      return AreaUnit.squareCentimeter;
    } else {
      return AreaUnit.squareMeter;
    }
  }

  /// Akıllı hacim birimi seçimi
  static VolumeUnit _autoSelectVolume(double cubicMeters) {
    if (cubicMeters < 0.001) {
      return VolumeUnit.cubicCentimeter;
    } else if (cubicMeters < 1.0) {
      return VolumeUnit.liter;
    } else {
      return VolumeUnit.cubicMeter;
    }
  }

  /// GPS doğruluk formatı
  static String formatAccuracy(double? accuracy) {
    if (accuracy == null) return 'Bilinmiyor';
    return '±${accuracy.toStringAsFixed(1)} m';
  }

  /// Işık seviyesi formatı
  static String formatLux(double lux) {
    return '${lux.toStringAsFixed(0)} lx';
  }
}