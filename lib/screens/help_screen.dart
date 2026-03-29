// lib/screens/help_screen.dart
// Geliştirici: Mustafa Karaosman (mkmusti@gmail.com)

import 'package:flutter/material.dart';
import '../services/translation_service.dart';
import '../utils/app_constants.dart';

class HelpScreen extends StatelessWidget {
  final String lang;
  const HelpScreen({super.key, required this.lang});

  String t(String key) => AppTranslations.t(key, lang);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(t('hlp_title'), style: const TextStyle(fontSize: 18, letterSpacing: 1.2)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t('hlp_intro'),
              style: const TextStyle(color: Colors.white54, fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 25),

            _buildCategory(context, "GEOMETRİ VE MESAFE", [
              _HelpItem(t('hlp_dist_t'), t('hlp_dist_d'), Icons.straighten),
              _HelpItem(t('hlp_angle_t'), t('hlp_angle_d'), Icons.architecture),
              _HelpItem(t('hlp_photo_t'), t('hlp_photo_d'), Icons.add_a_photo),
            ]),

            _buildCategory(context, "MÜHENDİSLİK ARAÇLARI", [
              _HelpItem(t('hlp_rpm_t'), t('hlp_rpm_d'), Icons.speed),
              _HelpItem(t('hlp_leveler'), t('hlp_level_d'), Icons.blur_on), // 'hlp_leveler' key uyumu sağlandı
              _HelpItem(t('hlp_seismic_t'), t('hlp_seismic_d'), Icons.vibration),
            ]),

            _buildCategory(context, "SENSÖR ANALİZLERİ", [
              _HelpItem(t('hlp_heart_t'), t('hlp_heart_d'), Icons.favorite_border),
              _HelpItem(t('hlp_metal_t'), t('hlp_metal_d'), Icons.radar),
            ]),

            const SizedBox(height: 40),
            Center(
              child: Text(
                "Destek için: mkmusti@gmail.com",
                style: TextStyle(color: AppConstants.tealAccent.withOpacity(0.5), fontSize: 11),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildCategory(BuildContext context, String title, List<_HelpItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          child: Text(title, style: const TextStyle(color: AppConstants.tealAccent, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        ),
        ...items.map((item) => _buildHelpCard(item)).toList(),
        const SizedBox(height: 15),
      ],
    );
  }

  Widget _buildHelpCard(_HelpItem item) {
    return Card(
      color: Colors.white.withOpacity(0.03),
      margin: const EdgeInsets.only(bottom: 10),
      // ✅ DÜZELTİLDİ: 'border' yerine 'side: BorderSide' kullanıldı
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: const BorderSide(color: Colors.white10),
      ),
      child: ExpansionTile(
        leading: Icon(item.icon, color: AppConstants.tealAccent, size: 24),
        title: Text(item.title, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
        iconColor: AppConstants.tealAccent,
        collapsedIconColor: Colors.white24,
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          const Divider(color: Colors.white10),
          const SizedBox(height: 8),
          Text(
            item.description,
            style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.6),
          ),
        ],
      ),
    );
  }
}

class _HelpItem {
  final String title;
  final String description;
  final IconData icon;
  _HelpItem(this.title, this.description, this.icon);
}