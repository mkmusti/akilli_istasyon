// lib/screens/feedback_screen.dart
// Geliştirici: Mustafa Karaosman (mkmusti@gmail.com)
// Sürüm: 1.0.6 - Tam Yerelleştirme ve Modern HUD Giriş Formu

import 'package:flutter/material.dart';
import '../services/translation_service.dart';
import '../utils/app_constants.dart';

class FeedbackScreen extends StatefulWidget {
  final String lang;
  const FeedbackScreen({super.key, required this.lang});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final TextEditingController _ctrl = TextEditingController();

  // Çeviri yardımcısı
  String t(String key) => AppTranslations.t(key, widget.lang);

  void _send() {
    if (_ctrl.text.isEmpty) return;

    final String fullMsg = "APP: com.karaosman.geometri_olcer\nMSG: ${_ctrl.text}";

    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppConstants.tealAccent, width: 0.5),
        ),
        title: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: AppConstants.tealAccent),
            const SizedBox(width: 10),
            Text(t('dr_feedback'), style: const TextStyle(color: Colors.white, fontSize: 18)),
          ],
        ),
        content: Text(
          t('fb_success'),
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(c); // Diyaloğu kapat
              Navigator.pop(context); // Ekranı kapat
            },
            child: const Text("OK", style: TextStyle(color: AppConstants.tealAccent, fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(t('fb_title').toUpperCase(), style: const TextStyle(letterSpacing: 2, fontSize: 14)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          children: [
            const Icon(Icons.mail_outline_rounded, size: 60, color: AppConstants.tealAccent),
            const SizedBox(height: 30),

            // Mesaj Alanı
            TextField(
              controller: _ctrl,
              maxLines: 8,
              style: const TextStyle(color: Colors.white),
              cursorColor: AppConstants.tealAccent,
              decoration: InputDecoration(
                labelText: t('fb_msg'),
                labelStyle: const TextStyle(color: AppConstants.tealAccent, fontSize: 12),
                hintText: t('fb_hint'),
                hintStyle: const TextStyle(color: Colors.white24, fontSize: 13),
                filled: true,
                fillColor: Colors.white.withOpacity(0.05),
                alignLabelWithHint: true,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: Colors.white10),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: AppConstants.tealAccent),
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Gönder Butonu
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.tealAccent,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 5,
                  shadowColor: AppConstants.tealAccent.withOpacity(0.3),
                ),
                onPressed: _send,
                child: Text(
                  t('fb_send'),
                  style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
                ),
              ),
            ),

            const SizedBox(height: 40),
            Text(
              "mkmusti@gmail.com",
              style: TextStyle(color: Colors.white.withOpacity(0.2), fontSize: 11, letterSpacing: 1),
            ),
          ],
        ),
      ),
    );
  }
}