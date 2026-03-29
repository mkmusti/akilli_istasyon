// test/widget_test.dart
// Geliştirici: Mustafa Karaosman (mkmusti@gmail.com)
// Paket: com.karaosman.geometri_olcer

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:geometri_olcer/main.dart';
import 'package:geometri_olcer/viewmodels/measurement_viewmodel.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // 1. Uygulamayı ve Provider'ı yükle
    // Uygulama içinde Provider kullanıldığı için testte de sarmalamamız gerekir.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) {
            final vm = MeasurementViewModel();
            vm.updateHeight(1.70); // Test için varsayılan boy
            return vm;
          }),
        ],
        child: const MyApp(
          // initialHeight buraya yazılmaz, ViewModel içinde yukarıda set edilir.
          initialDarkMode: true,
          initialLanguage: 'tr',
        ),
      ),
    );

    // 2. Animasyonların ve başlangıç gecikmelerinin geçmesi için bekle
    // SplashScreen veya geçiş efektleri için süre tanıyoruz.
    await tester.pump(const Duration(seconds: 2));

    // 3. Arayüz doğrulaması
    // MeasureScreen yüklendiğinde alt barda veya ekranda Ayarlar butonu olmalıdır.
    expect(find.byIcon(Icons.settings_rounded), findsOneWidget);

    debugPrint('✅ Smoke test başarıyla tamamlandı: Parametre hatası giderildi ve Provider entegre edildi.');
  });
}