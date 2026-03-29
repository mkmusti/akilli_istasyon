// lib/widgets/result_dialog.dart
// Geliştirici: Mustafa Karaosman (mkmusti@gmail.com)
// Sürüm: 1.1.0 - Tam Yerelleştirme ve HUD Rapor Tasarımı

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/measurement_viewmodel.dart';
import '../services/translation_service.dart'; // ✅ Eklendi
import '../utils/app_constants.dart';

class ResultDialog extends StatelessWidget {
  final Map<String, String> results; // ✅ Dinamik Map yapısına geçildi
  final String lang; // ✅ EKLENDİ: Hata çözümü için zorunlu parametre

  const ResultDialog({
    super.key,
    required this.results,
    required this.lang, // ✅ EKLENDİ
  });

  // Çeviri yardımcısı
  String t(String key) => AppTranslations.t(key, lang);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1A1A1A).withValues(alpha: 0.95), // ✅ withOpacity -> withValues modernizasyonu
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: AppConstants.tealAccent.withValues(alpha: 0.3)),
      ),
      title: Center(
        child: Text(
          lang == 'tr' ? "ÖLÇÜM RAPORU" : "MEASUREMENT REPORT",
          style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5
          ),
        ),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: results.entries.map((entry) {
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 6),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                        entry.key.toUpperCase(),
                        style: const TextStyle(color: Colors.white70, fontSize: 11, letterSpacing: 1)
                    ),
                    Text(
                        entry.value,
                        style: const TextStyle(
                            color: AppConstants.tealAccent,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            fontFamily: 'monospace'
                        )
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10, left: 10, right: 10),
          child: SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                context.read<MeasurementViewModel>().reset();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.tealAccent,
                foregroundColor: Colors.black,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              child: Text(
                lang == 'tr' ? "YENİ ÖLÇÜM" : "NEW MEASUREMENT",
                style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
              ),
            ),
          ),
        ),
      ],
    );
  }
}