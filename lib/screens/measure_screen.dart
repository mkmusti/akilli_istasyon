// lib/screens/measure_screen.dart
// Geliştirici: Mustafa Karaosman (mkmusti@gmail.com)
// Sürüm: 1.2.0 - Reklam Entegrasyonu ve HUD Animasyonları

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart'; // ✅ Yeni eklendi

import '../viewmodels/measurement_viewmodel.dart';
import '../services/camera_service.dart';
import '../models/measurement_mode.dart';
import '../services/translation_service.dart';
import '../widgets/hud_top_bar.dart';
import '../widgets/hud_crosshair.dart';
import '../widgets/result_dialog.dart';
import '../widgets/banner_ad_widget.dart'; // ✅ Yeni eklendi
import '../utils/app_constants.dart';

// Ekranlar
import 'settings_screen.dart';
import 'metal_detector_screen.dart';
import 'tachometer_screen.dart';
import 'physics_screen.dart';
import 'biometric_screen.dart';
import 'leveler_screen.dart';
import 'angle_measure_screen.dart';
import 'environmental_screen.dart';
import 'photo_measure_screen.dart';

class MeasureScreen extends StatefulWidget {
  final bool isDarkMode;
  final String language;
  final Function(bool) onThemeChanged;
  final Function(String) onLanguageChanged;

  const MeasureScreen({
    super.key,
    required this.isDarkMode,
    required this.language,
    required this.onThemeChanged,
    required this.onLanguageChanged,
  });

  @override
  State<MeasureScreen> createState() => _MeasureScreenState();
}

class _MeasureScreenState extends State<MeasureScreen> {
  final CameraService _cameraService = CameraService();
  bool _isCameraReady = false;
  bool _is3DPanelVisible = false;
  bool _isSampling = false;
  Timer? _crosshairUpdateTimer;

  String t(String key) => AppTranslations.t(key, widget.language);

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MeasurementViewModel>().initialize();
      _startCrosshairUpdates();
    });
  }

  void _startCrosshairUpdates() {
    _crosshairUpdateTimer = Timer.periodic(
      const Duration(milliseconds: 100),
          (_) {
        final vm = context.read<MeasurementViewModel>();
        if (vm.isCrosshairActive) {
          vm.updateCrosshairDistance();
        }
      },
    );
  }

  Future<void> _initializeCamera() async {
    try {
      await _cameraService.acquire();
      if (mounted) setState(() => _isCameraReady = true);
    } catch (e) {
      debugPrint('❌ Kamera hatası: $e');
    }
  }

  Future<void> _captureAndGoToPhotoMeasure(MeasurementViewModel vm) async {
    if (_cameraService.controller == null || !_cameraService.controller!.value.isInitialized) return;
    setState(() => _isSampling = true);

    List<double> pitchSamples = [];
    Timer.periodic(const Duration(milliseconds: 20), (timer) {
      pitchSamples.add(vm.pitch);
      if (pitchSamples.length >= AppConstants.photoStabilizationSamples) timer.cancel();
    });

    await Future.delayed(AppConstants.photoStabilizationTime);

    double avgPitch = pitchSamples.isNotEmpty
        ? pitchSamples.reduce((a, b) => a + b) / pitchSamples.length
        : vm.pitch;

    try {
      final XFile photo = await _cameraService.controller!.takePicture();
      if (!mounted) return;
      setState(() => _isSampling = false);

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PhotoMeasureScreen(
            imagePath: photo.path,
            capturedPitch: avgPitch,
            deviceHeight: vm.userHeight,
            lang: widget.language,
          ),
        ),
      );
    } catch (e) {
      debugPrint("Fotoğraf hatası: $e");
      setState(() => _isSampling = false);
    }
  }

  @override
  void dispose() {
    _cameraService.release();
    _crosshairUpdateTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MeasurementViewModel>();
    final isCrosshairActive = vm.isCrosshairActive;

    return Scaffold(
      backgroundColor: widget.isDarkMode ? Colors.black : Colors.white,
      body: Stack(
        children: [
          // 📹 KATMAN 1: Kamera Önizleme
          if (_isCameraReady && _cameraService.controller != null)
            Positioned.fill(
              child: Opacity(
                opacity: isCrosshairActive ? 0.9 : 1.0,
                child: CameraPreview(_cameraService.controller!),
              ),
            )
          else
            const Center(child: CircularProgressIndicator(color: AppConstants.tealAccent)),

          // 🎯 KATMAN 2: Nişangah
          const Center(child: HudCrosshair()),

          // 📊 KATMAN 3: Üst HUD (Animasyonlu Açılış)
          Positioned(
            top: 0, left: 0, right: 0,
            child: SafeArea(
              child: HudTopBar(
                pitch: vm.pitch,
                roll: vm.roll,
                heading: vm.heading,
                distance: vm.distance,
                lang: widget.language,
              )
                  .animate()
                  .fadeIn(duration: 600.ms)
                  .slideY(begin: -1, end: 0, curve: Curves.easeOutBack),
            ),
          ),

          // 📝 KATMAN 4: Tarama Bilgi Overlay
          if (isCrosshairActive)
            Positioned(
              top: MediaQuery.of(context).padding.top + 80,
              left: 0, right: 0,
              child: _buildCrosshairOverlay(vm).animate().fadeIn(),
            ),

          // ⏳ KATMAN 5: Stabilizasyon Uyarısı
          if (_isSampling)
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(color: AppConstants.warningColor),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.54),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      widget.language == 'tr' ? "STABİLİZASYON..." : "STABILIZING...",
                      style: const TextStyle(color: AppConstants.warningColor, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),

          // 📐 KATMAN 6: Yan 3D Menü
          if (_is3DPanelVisible)
            Positioned(
              left: 15,
              top: MediaQuery.of(context).size.height * 0.12,
              child: _buildSide3DMenu(vm).animate().slideX(begin: -1, end: 0),
            ),

          // 📸 KATMAN 7: Ölçüm Butonu
          Positioned(
            bottom: 240, left: 0, right: 0,
            child: _buildCaptureButton(context, vm).animate().scale(delay: 400.ms, duration: 400.ms),
          ),

          // 📱 KATMAN 8: Alt Navigasyon + Reklam (Animasyonlu Açılış)
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const BannerAdWidget(), // ✅ Reklam Widget'ı eklendi
                _buildDualLayerBottomBar(vm),
              ],
            )
                .animate()
                .fadeIn(delay: 200.ms)
                .slideY(begin: 1, end: 0, curve: Curves.easeOut),
          ),
        ],
      ),
    );
  }

  // --- Yardımcı Widgetlar (Silinmeyen Fonksiyonlar) ---

  Widget _buildCrosshairOverlay(MeasurementViewModel vm) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        border: Border.all(color: AppConstants.tealAccent.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.info_outline, color: AppConstants.tealAccent, size: 14),
              const SizedBox(width: 8),
              Text(
                t('met_scanning').toUpperCase(),
                style: const TextStyle(color: AppConstants.tealAccent, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '• ${t('hlp_dist_d').split('\n').last}\n'
                '• ${t('st_height')}: ${vm.userHeight.toStringAsFixed(2)} m\n'
                '• ${t('menu_angle')}: ${vm.pitch.toStringAsFixed(1)}°',
            style: const TextStyle(color: Colors.white70, fontSize: 10, height: 1.4),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDualLayerBottomBar(MeasurementViewModel vm) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: AppConstants.darkBackground.withValues(alpha: 0.92),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(35)),
        border: Border.all(color: Colors.white10),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _navItem(
                  icon: Icons.my_location,
                  label: t('menu_distance'),
                  isActive: vm.isCrosshairActive,
                  onTap: () => vm.toggleCrosshair(!vm.isCrosshairActive),
                ),
                _navItem(
                  icon: Icons.view_in_ar_rounded,
                  label: "3D",
                  isActive: _is3DPanelVisible,
                  onTap: () => setState(() => _is3DPanelVisible = !_is3DPanelVisible),
                ),
                _navItem(
                  icon: Icons.straighten_rounded,
                  label: t('menu_distance'),
                  isActive: vm.activeMode == MeasurementMode.distance,
                  onTap: () {
                    vm.setMode(MeasurementMode.distance);
                    vm.toggleCrosshair(false);
                  },
                ),
                _navItem(
                  icon: Icons.architecture,
                  label: t('menu_angle'),
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(
                        builder: (c) => AngleMeasureScreen(lang: widget.language)
                    ));
                  },
                ),
                _navItem(
                  icon: Icons.add_a_photo_rounded,
                  label: t('menu_photo'),
                  onTap: () => _captureAndGoToPhotoMeasure(vm),
                ),
              ],
            ),
            const Divider(color: Colors.white10, indent: 40, endIndent: 40, height: 20),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  const SizedBox(width: 20),
                  _navItem(
                    icon: Icons.favorite_rounded,
                    label: t('menu_heart'),
                    onTap: () {
                      if (_cameraService.selectedCamera != null) {
                        Navigator.push(context, MaterialPageRoute(
                            builder: (c) => BiometricScreen(camera: _cameraService.selectedCamera!, lang: widget.language)
                        ));
                      }
                    },
                  ),
                  _navItem(
                    icon: Icons.blur_on_rounded,
                    label: t('menu_leveler'),
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(
                          builder: (c) => LevelerScreen(lang: widget.language)
                      ));
                    },
                  ),
                  _navItem(
                    icon: Icons.graphic_eq_rounded,
                    label: t('menu_audio'),
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(
                          builder: (c) => EnvironmentalScreen(lang: widget.language)
                      ));
                    },
                  ),
                  _navItem(
                    icon: Icons.vibration,
                    label: t('menu_vibration'),
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(
                          builder: (c) => PhysicsScreen(lang: widget.language)
                      ));
                    },
                  ),
                  _navItem(
                    icon: Icons.sensors_rounded,
                    label: t('menu_metal'),
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(
                          builder: (c) => MetalDetectorScreen(lang: widget.language)
                      ));
                    },
                  ),
                  _navItem(
                    icon: Icons.speed_rounded,
                    label: t('menu_rpm'),
                    onTap: () {
                      if (_cameraService.selectedCamera != null) {
                        Navigator.push(context, MaterialPageRoute(
                            builder: (c) => TachometerScreen(camera: _cameraService.selectedCamera!, lang: widget.language)
                        ));
                      }
                    },
                  ),
                  _navItem(
                    icon: Icons.settings_rounded,
                    label: t('menu_settings'),
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(
                        builder: (c) => SettingsScreen(
                          height: vm.userHeight,
                          isDarkMode: widget.isDarkMode,
                          language: widget.language,
                          onThemeChanged: widget.onThemeChanged,
                          onLanguageChanged: widget.onLanguageChanged,
                          onHeightChanged: (h) => vm.updateHeight(h),
                        ),
                      ));
                    },
                  ),
                  const SizedBox(width: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _navItem({required IconData icon, required String label, required VoidCallback onTap, bool isActive = false}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isActive ? AppConstants.tealAccent : Colors.white54, size: 20),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(color: isActive ? AppConstants.tealAccent : Colors.white38, fontSize: 8)),
          ],
        ),
      ),
    );
  }

  Widget _buildCaptureButton(BuildContext context, MeasurementViewModel vm) {
    return Center(
      child: GestureDetector(
        onTap: () {
          vm.capturePoint();
          if (!vm.canCapture) {
            showDialog(
                context: context,
                builder: (context) => ResultDialog(results: vm.getFormattedResults(), lang: widget.language)
            );
          }
        },
        child: Container(
          width: 80, height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppConstants.darkBackground,
            border: Border.all(color: vm.isCrosshairActive ? AppConstants.warningColor : AppConstants.tealAccent, width: 3),
            boxShadow: [BoxShadow(color: (vm.isCrosshairActive ? AppConstants.warningColor : AppConstants.tealAccent).withValues(alpha: 0.4), blurRadius: 20)],
          ),
          child: Icon(Icons.add_location_alt_rounded, color: vm.isCrosshairActive ? AppConstants.warningColor : AppConstants.tealAccent, size: 38),
        ),
      ),
    );
  }

  Widget _buildSide3DMenu(MeasurementViewModel vm) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: AppConstants.darkBackground.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
        border: Border.all(color: AppConstants.tealAccent.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          MeasurementMode.sphere,
          MeasurementMode.cylinder,
          MeasurementMode.triangularPrism,
          MeasurementMode.rectangularPrism,
          MeasurementMode.pyramid,
          MeasurementMode.cone
        ].map((m) {
          bool isSelected = vm.activeMode == m;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: GestureDetector(
              onTap: () => vm.setMode(m),
              child: AnimatedContainer(
                duration: AppConstants.animationDuration,
                width: 44, height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? AppConstants.tealAccent : Colors.white.withValues(alpha: 0.05),
                ),
                child: Center(child: Text(m.icon, style: const TextStyle(fontSize: 20))),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}