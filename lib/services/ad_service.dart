// lib/services/ad_service.dart
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  // Debug modunda test reklamları, Release modunda gerçek reklamlar
  static String get bannerAdUnitId {
    if (kDebugMode) {
      return Platform.isAndroid
          ? 'ca-app-pub-3940256099942544/6300978111'
          : 'ca-app-pub-3940256099942544/2934735716';
    }
    // GERÇEK ID'lerini buraya girebilirsin
    return Platform.isAndroid ? 'YOUR_ANDROID_ID' : 'YOUR_IOS_ID';
  }
}