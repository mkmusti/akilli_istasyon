// lib/screens/splash_screen.dart (AppConstants & Dil Entegrasyonu)
// Geliştirici: Mustafa Karaosman (mkmusti@gmail.com)

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../utils/app_constants.dart';
import '../services/translation_service.dart'; // ✅ EKLENDİ

class SplashScreen extends StatefulWidget {
  final VoidCallback onFinish;
  final String lang; // ✅ EKLENDİ

  const SplashScreen({
    super.key,
    required this.onFinish,
    required this.lang, // ✅ EKLENDİ
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late String _currentStatus;

  // Çeviri yardımcısı
  String t(String key) => AppTranslations.t(key, widget.lang);

  @override
  void initState() {
    super.initState();
    _currentStatus = t('spl_status'); // Başlangıç metni çeviriden alınır

    _controller = AnimationController(
      vsync: this,
      duration: AppConstants.animationDuration,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );

    _controller.forward();
    _initSequence();
  }

  /// İzin ve başlatma akışı
  Future<void> _initSequence() async {
    await Future.delayed(const Duration(milliseconds: 500));

    // 1. Kamera İzni
    setState(() => _currentStatus = widget.lang == 'tr' ? "Optik Sensörler Hazırlanıyor..." : "Optical Sensors Preparing...");
    if (!await _checkPermission(Permission.camera, t('menu_distance'))) return;

    // 2. Konum İzni
    setState(() => _currentStatus = widget.lang == 'tr' ? "GPS Modülü Bağlanıyor..." : "GPS Module Connecting...");
    if (!await _checkPermission(Permission.location, "GPS")) return;

    // 3. Mikrofon İzni
    setState(() => _currentStatus = widget.lang == 'tr' ? "Akustik Analizör Ayarlanıyor..." : "Acoustic Analyzer Setting Up...");
    if (!await _checkPermission(Permission.microphone, t('menu_audio'))) return;

    // 4. Sensör İzinleri (Android 12+)
    setState(() => _currentStatus = widget.lang == 'tr' ? "Fiziksel Sensörler Kalibre Ediliyor..." : "Physical Sensors Calibrating...");
    if (!await _checkPermission(Permission.sensors, t('menu_calibrate'))) return;

    setState(() => _currentStatus = t('lvl_flat')); // Sistem hazır mesajı
    await Future.delayed(AppConstants.splashDisplayTime);

    widget.onFinish();
  }

  /// İzin kontrolü yapan yardımcı metod
  Future<bool> _checkPermission(Permission permission, String name) async {
    final status = await permission.request();
    if (status.isGranted) {
      return true;
    } else {
      await _showPermissionDialog(name);
      return false;
    }
  }

  Future<void> _showPermissionDialog(String permissionName) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppConstants.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
          side: const BorderSide(color: AppConstants.tealAccent, width: 0.5),
        ),
        title: Row(
          children: [
            const Icon(Icons.security_rounded, color: AppConstants.dangerColor),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.lang == 'tr' ? "$permissionName İzni Gerekli" : "$permissionName Permission Required",
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
            ),
          ],
        ),
        content: Text(
          widget.lang == 'tr'
              ? "Uygulamanın çalışabilmesi için $permissionName iznine ihtiyacı var. Lütfen ayarlardan izin verin."
              : "The app needs $permissionName permission to function. Please allow it in settings.",
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => openAppSettings(),
            child: Text(widget.lang == 'tr' ? "AYARLARI AÇ" : "OPEN SETTINGS", style: const TextStyle(color: AppConstants.tealAccent)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppConstants.tealAccent),
            onPressed: () {
              Navigator.pop(context);
              _initSequence();
            },
            child: Text(widget.lang == 'tr' ? "TEKRAR DENE" : "TRY AGAIN", style: const TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.darkBackground,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ScaleTransition(
                scale: _scaleAnimation,
                child: const Icon(
                  Icons.engineering_rounded,
                  size: 100,
                  color: AppConstants.tealAccent,
                ),
              ),
              const SizedBox(height: 30),
              const Text(
                AppConstants.appName,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 6,
                ),
              ),
              const SizedBox(height: 10),
              _buildProgressLine(),
              const SizedBox(height: 60),
              _buildStatusIndicator(),
              const SizedBox(height: 40),
              Text(
                AppConstants.email,
                style: const TextStyle(color: Colors.white24, fontSize: 10, letterSpacing: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressLine() {
    return Container(
      width: 100,
      height: 2,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.transparent, AppConstants.tealAccent, Colors.transparent],
        ),
      ),
    );
  }

  Widget _buildStatusIndicator() {
    return Column(
      children: [
        const SizedBox(
          width: 25,
          height: 25,
          child: CircularProgressIndicator(
            color: AppConstants.tealAccent,
            strokeWidth: 2,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          _currentStatus.toUpperCase(),
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 10,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }
}