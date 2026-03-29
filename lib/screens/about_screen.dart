// lib/screens/about_screen.dart
// Geliştirici: Mustafa Karaosman (mkmusti@gmail.com)
// Sürüm: 1.0.6 - Tam Yerelleştirme Desteği

import 'package:flutter/material.dart';
import '../services/translation_service.dart';

class AboutScreen extends StatelessWidget {
  final String lang; // ✅ Constructor'da tanımlandı, hata çözüldü.

  const AboutScreen({
    super.key,
    required this.lang,
  });

  // Çeviri yardımcısı fonksiyonu
  String t(String key) => AppTranslations.t(key, lang);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          t('dr_about').toUpperCase(),
          style: const TextStyle(letterSpacing: 2, fontSize: 16),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Uygulama İkonu ve Dekorasyon
            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.tealAccent.withOpacity(0.05),
                border: Border.all(color: Colors.tealAccent.withOpacity(0.2), width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.tealAccent.withOpacity(0.1),
                    blurRadius: 40,
                    spreadRadius: 5,
                  )
                ],
              ),
              child: const Icon(
                Icons.engineering_rounded,
                size: 80,
                color: Colors.tealAccent,
              ),
            ),
            const SizedBox(height: 30),

            // Uygulama Adı
            Text(
              t('app_title'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                letterSpacing: 3,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 40),

            // Bilgi Bölümü
            _infoRow(t('ab_dev'), "Mustafa Karaosman"),
            _infoRow("E-Posta", "mkmusti@gmail.com"),
            _infoRow(t('ab_pkg'), "com.karaosman.geometri_olcer"),
            _infoRow(t('ab_ver'), "1.0.6"),

            const Spacer(),

            // Telif Hakkı (2026 Güncellemesi)
            Padding(
              padding: const EdgeInsets.only(bottom: 30),
              child: Text(
                "© 2026 ${t('ab_rights')}",
                style: const TextStyle(
                  color: Colors.white24,
                  fontSize: 10,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              color: Colors.tealAccent,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 1,
            color: Colors.white10,
          ),
        ],
      ),
    );
  }
}