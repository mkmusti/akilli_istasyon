// lib/services/camera_service.dart - Singleton Pattern (İyileştirilmiş)
// Geliştirici: Mustafa Karaosman (mkmusti@gmail.com)
// ✅ Hata yönetimi güçlendirildi
// ✅ Ref count hata durumlarında düzeltildi

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

class CameraService {
  static final CameraService _instance = CameraService._internal();
  factory CameraService() => _instance;
  CameraService._internal();

  CameraController? _controller;
  List<CameraDescription>? _cameras;
  bool _isInitialized = false;
  int _referenceCount = 0;

  CameraDescription? get selectedCamera =>
      (_cameras != null && _cameras!.isNotEmpty) ? _cameras![0] : null;

  CameraController? get controller => _controller;
  bool get isInitialized => _isInitialized;
  int get referenceCount => _referenceCount; // ✅ Debug için eklendi

  /// ✅ İyileştirilmiş: Hata durumunda ref count düzeltiliyor
  Future<void> acquire() async {
    _referenceCount++;
    debugPrint('📹 CameraService.acquire() - Ref count: $_referenceCount');

    if (_isInitialized && _controller != null) {
      debugPrint('✅ Kamera zaten başlatılmış, tekrar kullanılıyor.');
      return;
    }

    try {
      _cameras = await availableCameras();
      if (_cameras == null || _cameras!.isEmpty) {
        _referenceCount--; // ✅ Hata durumunda geri al
        throw CameraException('NO_CAMERA', 'Hiçbir kamera bulunamadı');
      }

      _controller = CameraController(
        _cameras![0],
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await _controller!.initialize();
      _isInitialized = true;
      debugPrint('✅ Kamera başarıyla başlatıldı.');

    } catch (e) {
      _referenceCount--; // ✅ CRITICAL FIX: Hata durumunda ref count düzelt
      debugPrint('❌ Kamera başlatma hatası: $e');
      _isInitialized = false;
      _controller = null;
      rethrow;
    }
  }

  /// ✅ Referans sayacıyla güvenli kapatma
  void release() {
    if (_referenceCount > 0) {
      _referenceCount--;
      debugPrint('📹 CameraService.release() - Ref count: $_referenceCount');
    }

    // Sadece hiç referans yoksa kapat
    if (_referenceCount == 0 && _controller != null) {
      debugPrint('🔒 Tüm referanslar temizlendi, kamera kapatılıyor.');
      _controller?.dispose();
      _controller = null;
      _isInitialized = false;
    }
  }

  /// ✅ Acil durum için zorla kapatma (improved logging)
  void forceDispose() {
    debugPrint('⚠️ Kamera ZORLA kapatılıyor! Ref count: $_referenceCount');
    _controller?.dispose();
    _controller = null;
    _isInitialized = false;
    _referenceCount = 0;
  }

  /// ✅ Flaş kontrolü - Hata yönetimi iyileştirildi
  Future<bool> setFlashMode(FlashMode mode) async {
    if (_controller == null || !_controller!.value.isInitialized) {
      debugPrint('⚠️ Kamera başlatılmamış, flaş ayarlanamıyor.');
      return false;
    }

    try {
      await _controller!.setFlashMode(mode);
      return true;
    } catch (e) {
      debugPrint('❌ Flaş modu ayarlama hatası: $e');
      return false;
    }
  }

  /// ✅ Fotoğraf çek - İyileştirilmiş hata yönetimi
  Future<XFile?> takePicture() async {
    if (_controller == null || !_controller!.value.isInitialized) {
      debugPrint('⚠️ Kamera başlatılmamış, fotoğraf çekilemiyor.');
      return null;
    }

    if (!_controller!.value.isTakingPicture) {
      try {
        return await _controller!.takePicture();
      } catch (e) {
        debugPrint('❌ Fotoğraf çekme hatası: $e');
        return null;
      }
    }

    debugPrint('⚠️ Zaten fotoğraf çekiliyor, işlem atlandı.');
    return null;
  }

  /// ✅ YENİ: Kamera durumu raporu
  Map<String, dynamic> getStatus() {
    return {
      'isInitialized': _isInitialized,
      'referenceCount': _referenceCount,
      'hasController': _controller != null,
      'cameraCount': _cameras?.length ?? 0,
    };
  }
}