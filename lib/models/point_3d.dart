import 'dart:math';

// Geliştirici: Mustafa Karaosman (mkmusti@gmail.com)
// Özellik: 3D Nokta ve Vektör Matematiği

class Point3D {
  final double x;
  final double y;
  final double z;

  Point3D({required this.x, required this.y, required this.z});

  // Noktanın orijine olan uzaklığı (vektör büyüklüğü)
  double get magnitude => sqrt(x * x + y * y + z * z);

  // İki vektörün nokta çarpımı
  double dot(Point3D other) => x * other.x + y * other.y + z * other.z;

  // İki nokta arasındaki mesafe
  double distanceTo(Point3D other) {
    return sqrt(pow(x - other.x, 2) + pow(y - other.y, 2) + pow(z - other.z, 2));
  }

  // HATA ÇÖZÜMÜ: Eksik olan vectorTo metodu eklendi
  // Bu metod, mevcut noktadan hedef noktaya giden vektörü döndürür
  Point3D vectorTo(Point3D target) {
    return Point3D(
      x: target.x - x,
      y: target.y - y,
      z: target.z - z,
    );
  }

  // Mevcut Fonksiyon (KORUNDU): İki vektör arası açı
  static double angleBetween(Point3D v1, Point3D v2) {
    final dotProduct = v1.dot(v2);
    final magnitudes = v1.magnitude * v2.magnitude;

    if (magnitudes == 0) return 0;

    final cosAngle = dotProduct / magnitudes;
    final clampedCos = cosAngle.clamp(-1.0, 1.0);
    return acos(clampedCos) * (180 / pi);
  }

  // Mevcut Fonksiyon (KORUNDU): Üç nokta arası açı (Merkez, Nokta1, Nokta2)
  static double angleBetweenThreePoints(Point3D center, Point3D p1, Point3D p2) {
    // vectorTo kullanarak merkezden noktalara giden vektörleri hesapla
    final v1 = center.vectorTo(p1);
    final v2 = center.vectorTo(p2);

    return angleBetween(v1, v2);
  }

// Eğer sınıfında Cross Product (Çapraz Çarpım) gibi başka metodlar varsa kural gereği silinmemelidir.
}