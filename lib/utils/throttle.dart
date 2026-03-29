// lib/utils/throttle.dart - Performans İyileştirme (Geliştirilmiş)
// Geliştirici: Mustafa Karaosman (mkmusti@gmail.com)
// ✅ Memory leak önlemleri eklendi
// ✅ Dispose kontrolü eklendi

import 'dart:async';
import 'package:flutter/material.dart';

/// Throttle: Belirli bir süre içinde gelen çok sayıdaki çağrıdan sadece ilkini çalıştırır
class Throttle {
  final Duration duration;
  Timer? _timer;
  bool _isReady = true;
  bool _isDisposed = false;

  Throttle({required this.duration});

  void call(void Function() action) {
    if (_isDisposed) {
      debugPrint('⚠️ Throttle zaten dispose edilmiş, işlem atlandı');
      return;
    }

    if (_isReady) {
      _isReady = false;

      try {
        action();
      } catch (e) {
        debugPrint('❌ Throttle action hatası: $e');
      }

      _timer?.cancel();
      _timer = Timer(duration, () {
        if (!_isDisposed) {
          _isReady = true;
        }
      });
    }
  }

  /// ✅ İyileştirilmiş dispose
  void dispose() {
    _isDisposed = true;
    _timer?.cancel();
    _timer = null;
    _isReady = false;
  }

  /// ✅ YENİ: Durum kontrolü
  bool get isReady => _isReady && !_isDisposed;
  bool get isDisposed => _isDisposed;
}

/// Debounce: Art arda gelen çağrılardan sadece sonuncusunu çalıştırır
class Debounce {
  final Duration duration;
  Timer? _timer;
  bool _isDisposed = false;

  Debounce({required this.duration});

  void call(void Function() action) {
    if (_isDisposed) {
      debugPrint('⚠️ Debounce zaten dispose edilmiş, işlem atlandı');
      return;
    }

    _timer?.cancel();
    _timer = Timer(duration, () {
      if (!_isDisposed) {
        try {
          action();
        } catch (e) {
          debugPrint('❌ Debounce action hatası: $e');
        }
      }
    });
  }

  /// ✅ İyileştirilmiş dispose
  void dispose() {
    _isDisposed = true;
    _timer?.cancel();
    _timer = null;
  }

  /// ✅ YENİ: Bekleyen timer'ı iptal et
  void cancel() {
    _timer?.cancel();
  }

  /// ✅ YENİ: Durum kontrolü
  bool get isDisposed => _isDisposed;
  bool get isPending => _timer != null && _timer!.isActive;
}

/// ✅ YENİ: RateLimiter - Belirli sürede maksimum çağrı sayısını sınırlar
class RateLimiter {
  final int maxCalls;
  final Duration window;
  final List<DateTime> _callTimes = [];
  bool _isDisposed = false;

  RateLimiter({
    required this.maxCalls,
    required this.window,
  });

  bool canCall() {
    if (_isDisposed) return false;

    final now = DateTime.now();

    // Eski çağrıları temizle
    _callTimes.removeWhere((time) => now.difference(time) > window);

    return _callTimes.length < maxCalls;
  }

  bool call(void Function() action) {
    if (_isDisposed) {
      debugPrint('⚠️ RateLimiter zaten dispose edilmiş');
      return false;
    }

    if (canCall()) {
      _callTimes.add(DateTime.now());
      try {
        action();
        return true;
      } catch (e) {
        debugPrint('❌ RateLimiter action hatası: $e');
        return false;
      }
    }

    debugPrint('⚠️ Rate limit aşıldı: ${_callTimes.length}/$maxCalls');
    return false;
  }

  void dispose() {
    _isDisposed = true;
    _callTimes.clear();
  }

  int get remainingCalls => maxCalls - _callTimes.length;
  bool get isDisposed => _isDisposed;
}