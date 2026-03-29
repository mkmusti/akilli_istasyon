/// 1 boyutlu Kalman Filtresi (sensör gürültüsü temizleme)
class KalmanFilter {
  double Q; // Süreç gürültü kovaryansı
  double R; // Ölçüm gürültü kovaryansı
  double P; // Tahmin hata kovaryansı
  double X; // Durum tahmini
  double K; // Kalman kazancı

  KalmanFilter({
    this.Q = 0.1,  // Düşük = yavaş değişim
    this.R = 0.5,  // Yüksek = gürültülü sensör
    this.P = 1.0,
    this.X = 0.0,
  }) : K = 0.0;

  /// Yeni ölçüm ile filtrelenmiş değer
  double update(double measurement) {
    // Tahmin aşaması
    P += Q;

    // Güncelleme aşaması
    K = P / (P + R);
    X += K * (measurement - X);
    P *= (1 - K);

    return X;
  }

  /// Filtreyi sıfırla
  void reset({double initialValue = 0.0}) {
    X = initialValue;
    P = 1.0;
    K = 0.0;
  }

  /// Filtre durumu
  @override
  String toString() => 'KalmanFilter(X: ${X.toStringAsFixed(3)}, '
      'P: ${P.toStringAsFixed(3)}, '
      'K: ${K.toStringAsFixed(3)})';
}

/// 3D vektör için Kalman filtresi
class KalmanFilter3D {
  final KalmanFilter x;
  final KalmanFilter y;
  final KalmanFilter z;

  KalmanFilter3D({
    double Q = 0.1,
    double R = 0.5,
  })  : x = KalmanFilter(Q: Q, R: R),
        y = KalmanFilter(Q: Q, R: R),
        z = KalmanFilter(Q: Q, R: R);

  /// 3D ölçümü filtrele
  Map<String, double> update({
    required double mx,
    required double my,
    required double mz,
  }) {
    return {
      'x': x.update(mx),
      'y': y.update(my),
      'z': z.update(mz),
    };
  }

  void reset() {
    x.reset();
    y.reset();
    z.reset();
  }
}