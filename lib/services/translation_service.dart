// lib/services/translation_service.dart
// Geliştirici: Mustafa Karaosman (mkmusti@gmail.com)
// Sürüm: 1.0.5 - Tam Yerelleştirme Desteği

class AppTranslations {
  static Map<String, Map<String, String>> translations = {
    'tr': {
      // --- GENEL & DASHBOARD ---
      'app_title': 'AKILLI İSTASYON PRO',
      'menu_distance': 'Mesafe',
      'menu_photo': 'Foto-Metraj',
      'menu_angle': 'Açı Ölçer',
      'menu_rpm': 'RPM Ölçer',
      'menu_heart': 'Nabız',
      'menu_audio': 'Ses Analizi',
      'menu_metal': 'Metal Dedektörü',
      'menu_leveler': 'Su Terazisi',
      'menu_converter': 'Çevirici',
      'menu_settings': 'Ayarlar',
      'menu_history': 'Geçmiş',
      'menu_calibrate': 'Kalibre Et',
      'menu_vibration': 'Sarsıntı',

      // --- NAVİGASYON & ÇEKMECE ---
      'dr_help': 'Yardım & Rehber',
      'dr_feedback': 'Geri Bildirim',
      'dr_about': 'Hakkında',
      'dr_theme': 'Karanlık Tema',
      'dr_lang': 'English\'e Geç',

      // --- SPLASH SCREEN ---
      'spl_status': 'Sistem Hazırlanıyor...',

      // --- GEÇMİŞ (HISTORY) ---
      'his_title': 'Ölçüm Geçmişi',
      'his_deleted': 'Kayıt silindi',
      'his_total': 'Toplam',
      'his_recent': 'Son 7 Gün',
      'his_modes': 'Modlar',
      'his_empty': 'Henüz bir ölçüm kaydı bulunmuyor.',

      // --- KALİBRASYON (CALIBRATION) ---
      'cal_title': 'Sensör Kalibrasyonu',
      'cal_instr': 'Cihazı düz ve sabit bir zemine yerleştirin.',
      'cal_progress': 'Sensörler okunuyor, lütfen hareket ettirmeyin...',
      'cal_reset_msg': 'Kalibrasyon sıfırlandı.',
      'cal_start': 'KALİBRASYONU BAŞLAT',
      'cal_factory': 'Fabrika Ayarlarına Dön',
      'cal_current': 'Aktif Kayma Değerleri',

      // --- NABIZ (BIOMETRIC) ---
      'bio_bpm': 'BPM (NABIZ)',
      'bio_start': 'ÖLÇÜMÜ BAŞLAT',
      'bio_instr': 'Parmağınızı kamera lensine ve flaşa hafifçe kapatın.',

      // --- SES ANALİZİ (ENVIRONMENTAL) ---
      'env_start': 'ANALİZİ BAŞLAT',
      'env_stop': 'ANALİZİ DURDUR',
      'env_level': 'Gürültü Seviyesi',
      'env_max': 'Maksimum',

      // --- SU TERAZİSİ (LEVELER) ---
      'lvl_flat': 'ZEMİN DÜZ',
      'lvl_aligning': 'HİZALANIYOR...',

      // --- METAL DEDEKTÖRÜ ---
      'met_warning': 'YÜKSEK MANYETİK ALAN!',
      'met_scanning': 'NORMAL ALAN TARANIYOR',
      'met_reset': 'SIFIRLA',

      // --- SİSMOGRAF (PHYSICS) ---
      'phy_warning': 'SARSINTI TESPİT EDİLDİ!',
      'phy_stable': 'SİSTEM STABİL / İZLENİYOR',

      // --- TAKOMETRE (TACHOMETER) ---
      'tac_start': 'STROBOSKOPU BAŞLAT',
      'tac_stop': 'STROBOSKOPU DURDUR',

      // --- SONUÇ DİYALOĞU ---
      'res_report': 'ÖLÇÜM RAPORU',
      'res_new': 'YENİ ÖLÇÜM',

      // --- AYARLAR (SETTINGS) ---
      'st_phys_params': 'FİZİKSEL PARAMETRELER',
      'st_view_lang': 'GÖRÜNÜM VE DİL',
      'st_support_info': 'DESTEK VE BİLGİ',
      'st_height': 'Cihaz Yerden Yüksekliği',
      'st_lang_title': 'Uygulama Dili',

      // --- BİRİM ÇEVİRİCİ KATEGORİLERİ ---
      'cat_energy': 'Isı (Enerji)',
      'cat_temp': 'Sıcaklık',
      'cat_length': 'Uzunluk',
      'cat_area': 'Alan',
      'cat_volume': 'Hacim',
      'cat_mass': 'Kütle',

      // --- HAKKINDA & FEEDBACK ---
      'ab_dev': 'Geliştirici',
      'ab_pkg': 'Paket Adı',
      'ab_ver': 'Sürüm',
      'ab_rights': 'Tüm Hakları Saklıdır',
      'fb_title': 'Bize Ulaşın',
      'fb_type': 'Geri Bildirim Türü',
      'fb_msg': 'Mesajınız',
      'fb_hint': 'Detayları buraya yazın...',
      'fb_send': 'GERİ BİLDİRİM GÖNDER',
      'fb_success': 'Mesajınız mkmusti@gmail.com adresine iletildi!',

      // --- YARDIM REHBERİ (HELP) ---
      'hlp_title': 'Kullanım Kılavuzu',
      'hlp_intro': 'Akıllı İstasyon Pro araçlarını en doğru şekilde kullanmak için aşağıdaki yönergeleri takip edin.',
      'hlp_dist_t': 'Mesafe Ölçümü',
      'hlp_dist_d': '1. Ayarlardan cihaz yüksekliğini girin.\n2. Telefonu göz hizanızda dik tutun.\n3. Hedefi (Crosshair) nesnenin tam taban noktasına doğrultun.',
      'hlp_photo_t': 'Foto-Metraj',
      'hlp_photo_d': '1. Alanın fotoğrafını çekin.\n2. Snap özelliğini kullanarak noktaları köşelere tutturun.\n3. Büyüteç ile milimetrik hassasiyette ölçüm yapın.',
      'hlp_angle_t': 'Açı Ölçer',
      'hlp_angle_d': '1. Köşe noktasına (merkez) odaklanıp butona basın.\n2. İlk kenarı seçin.\n3. İkinci kenarı seçtiğinizde açı hesaplanacaktır.',
      'hlp_rpm_t': 'Takometre (RPM)',
      'hlp_rpm_d': '1. Dönen nesneye kamerayı doğrultun.\n2. Flaşı başlatın.\n3. Nesne duruyormuş gibi görünene kadar RPM değerini kaydırın.',
      'hlp_heart_t': 'Nabız Ölçer',
      'hlp_heart_d': 'Parmağınızı kamera lensine ve flaşa kapatın. Kalp atış hızınız (BPM) analiz edilene kadar bekleyin.',
      'hlp_level_t': 'Su Terazisi',
      'hlp_level_d': 'Cihazı zemine bırakın. Baloncuk merkezde ve yeşil olduğunda zemin tam dengededir.',
      'hlp_seismic_t': 'Sismograf',
      'hlp_seismic_d': 'Cihazı sabit yüzeye koyun. Titreşimler anlık grafikte milimetrik olarak izlenir.',
      'hlp_metal_t': 'Metal Dedektörü',
      'hlp_metal_d': 'Cihazın arkasını yüzeylere yaklaştırın. Manyetik alan arttığında ekran kırmızıya döner.',

      // --- UYARILAR ---
      'warn_level_title': 'Cihaz Eğik!',
      'warn_level_msg': 'Doğru mesafe ölçümü için lütfen telefonu dik tutun.',
    },
    'en': {
      'app_title': 'SMART STATION PRO',
      'menu_distance': 'Distance',
      'menu_photo': 'Photo-Measure',
      'menu_angle': 'Angle Meter',
      'menu_rpm': 'RPM Meter',
      'menu_heart': 'Heart Rate',
      'menu_audio': 'Audio Analysis',
      'menu_metal': 'Metal Detector',
      'menu_leveler': 'Leveler',
      'menu_converter': 'Converter',
      'menu_settings': 'Settings',
      'menu_history': 'History',
      'menu_calibrate': 'Calibrate',
      'menu_vibration': 'Vibration',
      'dr_help': 'User Guide',
      'dr_feedback': 'Feedback',
      'dr_about': 'About',
      'dr_theme': 'Dark Mode',
      'dr_lang': 'Switch to Turkish',
      'spl_status': 'System Preparing...',
      'his_title': 'Measurement History',
      'his_deleted': 'Record deleted',
      'his_total': 'Total',
      'his_recent': 'Last 7 Days',
      'his_modes': 'Modes',
      'his_empty': 'No measurement records found yet.',
      'cal_title': 'Sensor Calibration',
      'cal_instr': 'Place the device on a flat and steady surface.',
      'cal_progress': 'Reading sensors, please do not move...',
      'cal_reset_msg': 'Calibration reset.',
      'cal_start': 'START CALIBRATION',
      'cal_factory': 'Reset to Factory',
      'cal_current': 'Active Offset Values',
      'bio_bpm': 'BPM (HEART RATE)',
      'bio_start': 'START MEASUREMENT',
      'bio_instr': 'Cover camera lens and flash with your finger.',
      'env_start': 'START ANALYSIS',
      'env_stop': 'STOP ANALYSIS',
      'env_level': 'Noise Level',
      'env_max': 'Maximum',
      'lvl_flat': 'SURFACE LEVEL',
      'lvl_aligning': 'ALIGNING...',
      'met_warning': 'HIGH MAGNETIC FIELD!',
      'met_scanning': 'SCANNING NORMAL FIELD',
      'met_reset': 'RESET',
      'phy_warning': 'VIBRATION DETECTED!',
      'phy_stable': 'SYSTEM STABLE / MONITORING',
      'tac_start': 'START STROBE',
      'tac_stop': 'STOP STROBE',
      'res_report': 'MEASUREMENT REPORT',
      'res_new': 'NEW MEASUREMENT',
      'st_phys_params': 'PHYSICAL PARAMETERS',
      'st_view_lang': 'APPEARANCE & LANGUAGE',
      'st_support_info': 'SUPPORT & INFO',
      'st_height': 'Device Ground Height',
      'st_lang_title': 'App Language',
      'cat_energy': 'Heat (Energy)',
      'cat_temp': 'Temperature',
      'cat_length': 'Length',
      'cat_area': 'Area',
      'cat_volume': 'Volume',
      'cat_mass': 'Mass',
      'ab_dev': 'Developer',
      'ab_pkg': 'Package Name',
      'ab_ver': 'Version',
      'ab_rights': 'All Rights Reserved',
      'fb_title': 'Contact Us',
      'fb_type': 'Feedback Type',
      'fb_msg': 'Your Message',
      'fb_hint': 'Type details here...',
      'fb_send': 'SEND FEEDBACK',
      'fb_success': 'Message sent to mkmusti@gmail.com!',
      'hlp_title': 'User Manual',
      'hlp_intro': 'Follow these instructions to get the most accurate results.',
      'hlp_dist_t': 'Distance Measurement',
      'hlp_dist_d': '1. Set height in settings.\n2. Hold phone at eye level.\n3. Aim crosshair at the object\'s base.',
      'hlp_photo_t': 'Photo-Measure',
      'hlp_photo_d': '1. Take photo.\n2. Use Snap to pin points to corners.\n3. Use magnifier for precision.',
      'hlp_angle_t': 'Angle Measurement',
      'hlp_angle_d': '1. Capture vertex.\n2. Select first edge.\n3. Select second edge to see angle.',
      'hlp_rpm_t': 'Tachometer (RPM)',
      'hlp_rpm_d': '1. Point camera at object.\n2. Start strobe.\n3. Adjust RPM until object looks still.',
      'hlp_heart_t': 'Heart Rate',
      'hlp_heart_d': 'Cover lens and flash. Wait for BPM analysis.',
      'hlp_level_t': 'Bubble Level',
      'hlp_level_d': 'Place on surface. Green bubble center means level.',
      'hlp_seismic_t': 'Seismograph',
      'hlp_seismic_d': 'Place on steady surface to monitor micro-vibrations.',
      'hlp_metal_t': 'Metal Detector',
      'hlp_metal_d': 'Move near surfaces. Magnetic field increase indicates hidden metals.',
      'warn_level_title': 'Tilt Warning!',
      'warn_level_msg': 'Please hold the phone vertically for accuracy.',
    }
  };

  static String t(String key, String lang) {
    return translations[lang]?[key] ?? key;
  }
}