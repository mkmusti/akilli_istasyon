// lib/services/measurement_storage_service.dart - Veri Saklama

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/measurement_mode.dart';

class MeasurementRecord {
  final String id;
  final DateTime timestamp;
  final MeasurementMode mode;
  final Map<String, dynamic> results;
  final Map<String, dynamic>? metadata; // GPS koordinatları, fotoğraf yolu vb.

  MeasurementRecord({
    required this.id,
    required this.timestamp,
    required this.mode,
    required this.results,
    this.metadata,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'timestamp': timestamp.toIso8601String(),
    'mode': mode.name,
    'results': results,
    'metadata': metadata,
  };

  factory MeasurementRecord.fromJson(Map<String, dynamic> json) {
    return MeasurementRecord(
      id: json['id'],
      timestamp: DateTime.parse(json['timestamp']),
      mode: MeasurementMode.values.firstWhere((m) => m.name == json['mode']),
      results: json['results'],
      metadata: json['metadata'],
    );
  }
}

class MeasurementStorageService {
  static const String _storageKey = 'measurement_history';
  static const int _maxRecords = 500;

  /// Yeni ölçüm kaydet
  static Future<bool> saveMeasurement(MeasurementRecord record) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      List<MeasurementRecord> history = await getHistory();

      // Yeni kaydı başa ekle
      history.insert(0, record);

      // Limit aşımını önle
      if (history.length > _maxRecords) {
        history = history.sublist(0, _maxRecords);
      }

      // JSON'a çevir ve kaydet
      final jsonList = history.map((r) => r.toJson()).toList();
      await prefs.setString(_storageKey, jsonEncode(jsonList));

      print('✅ Ölçüm kaydedildi: ${record.id}');
      return true;
    } catch (e) {
      print('❌ Kayıt hatası: $e');
      return false;
    }
  }

  /// Tüm geçmişi getir
  static Future<List<MeasurementRecord>> getHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_storageKey);

      if (jsonString == null || jsonString.isEmpty) {
        return [];
      }

      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.map((json) => MeasurementRecord.fromJson(json)).toList();
    } catch (e) {
      print('❌ Geçmiş okuma hatası: $e');
      return [];
    }
  }

  /// Belirli bir kaydı getir
  static Future<MeasurementRecord?> getById(String id) async {
    final history = await getHistory();
    try {
      return history.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Kayıt sil
  static Future<bool> deleteById(String id) async {
    try {
      List<MeasurementRecord> history = await getHistory();
      history.removeWhere((r) => r.id == id);

      final prefs = await SharedPreferences.getInstance();
      final jsonList = history.map((r) => r.toJson()).toList();
      await prefs.setString(_storageKey, jsonEncode(jsonList));

      print('✅ Kayıt silindi: $id');
      return true;
    } catch (e) {
      print('❌ Silme hatası: $e');
      return false;
    }
  }

  /// Tüm geçmişi temizle
  static Future<bool> clearAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_storageKey);
      print('✅ Tüm geçmiş temizlendi');
      return true;
    } catch (e) {
      print('❌ Temizleme hatası: $e');
      return false;
    }
  }

  /// Filtreleme: Son N gün
  static Future<List<MeasurementRecord>> getRecent(int days) async {
    final history = await getHistory();
    final cutoff = DateTime.now().subtract(Duration(days: days));
    return history.where((r) => r.timestamp.isAfter(cutoff)).toList();
  }

  /// Filtreleme: Belirli mod
  static Future<List<MeasurementRecord>> getByMode(MeasurementMode mode) async {
    final history = await getHistory();
    return history.where((r) => r.mode == mode).toList();
  }

  /// İstatistikler
  static Future<Map<String, dynamic>> getStatistics() async {
    final history = await getHistory();

    if (history.isEmpty) {
      return {
        'totalCount': 0,
        'byMode': {},
        'recentCount': 0,
      };
    }

    // Mod bazında sayılar
    final Map<String, int> byMode = {};
    for (var mode in MeasurementMode.values) {
      byMode[mode.displayName] = history.where((r) => r.mode == mode).length;
    }

    // Son 7 günlük
    final recentCount = (await getRecent(7)).length;

    return {
      'totalCount': history.length,
      'byMode': byMode,
      'recentCount': recentCount,
      'oldestDate': history.last.timestamp.toIso8601String(),
      'newestDate': history.first.timestamp.toIso8601String(),
    };
  }

  /// CSV export (Pro özellik)
  static Future<String> exportToCSV() async {
    final history = await getHistory();

    StringBuffer csv = StringBuffer();
    csv.writeln('Tarih,Mod,Sonuçlar');

    for (var record in history) {
      final date = record.timestamp.toString();
      final mode = record.mode.displayName;
      final results = record.results.entries
          .map((e) => '${e.key}=${e.value}')
          .join('; ');

      csv.writeln('"$date","$mode","$results"');
    }

    return csv.toString();
  }
}

// pubspec.yaml'a ekle:
// dependencies:
//   shared_preferences: ^2.2.2