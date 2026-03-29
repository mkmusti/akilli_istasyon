// lib/ui/history_screen.dart
// Geliştirici: Mustafa Karaosman (mkmusti@gmail.com)
// Özellik: Ölçüm Geçmişi, İstatistikler ve Kayıt Yönetimi (Tam Yerelleştirme)

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/measurement_storage_service.dart';
import '../models/measurement_mode.dart';
import '../services/translation_service.dart'; // ✅ EKLENDİ
import '../utils/app_constants.dart';

class HistoryScreen extends StatefulWidget {
  final String lang; // ✅ EKLENDİ

  const HistoryScreen({super.key, required this.lang});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<MeasurementRecord> _history = [];
  Map<String, dynamic> _stats = {};
  bool _isLoading = true;

  // Çeviri yardımcısı
  String t(String key) => AppTranslations.t(key, widget.lang);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final history = await MeasurementStorageService.getHistory();
    final stats = await MeasurementStorageService.getStatistics();
    setState(() {
      _history = history;
      _stats = stats;
      _isLoading = false;
    });
  }

  Future<void> _deleteRecord(String id) async {
    // Servis dosyasındaki güncel metod ismi kullanıldı
    final success = await MeasurementStorageService.deleteById(id);
    if (success) {
      _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(t('his_deleted')),
            backgroundColor: AppConstants.dangerColor,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(t('his_title')),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _loadData,
            icon: const Icon(Icons.refresh, color: AppConstants.tealAccent),
          )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppConstants.tealAccent))
          : Column(
        children: [
          _buildStatsSummary(),
          Expanded(
            child: _history.isEmpty ? _buildEmptyState() : _buildHistoryList(),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSummary() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppConstants.tealAccent.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppConstants.tealAccent.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem(t('his_total'), "${_stats['totalCount'] ?? 0}"),
          _statItem(t('his_recent'), "${_stats['recentCount'] ?? 0}"),
          _statItem(t('his_modes'), "${(_stats['byMode'] as Map?)?.length ?? 0}"),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 12)),
        Text(value, style: const TextStyle(color: AppConstants.tealAccent, fontSize: 20, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildHistoryList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _history.length,
      itemBuilder: (context, index) {
        final record = _history[index];
        return Card(
          color: Colors.white.withOpacity(0.05),
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: const BorderSide(color: Colors.white10),
          ),
          child: ExpansionTile(
            leading: CircleAvatar(
              backgroundColor: AppConstants.tealAccent.withOpacity(0.1),
              child: Text(record.mode.icon, style: const TextStyle(fontSize: 18)),
            ),
            title: Text(
              record.mode.displayName,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              DateFormat('dd.MM.yyyy - HH:mm').format(record.timestamp),
              style: const TextStyle(color: Colors.white38, fontSize: 12),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.white24, size: 20),
              onPressed: () => _deleteRecord(record.id),
            ),
            childrenPadding: const EdgeInsets.all(16),
            expandedAlignment: Alignment.centerLeft,
            children: [
              const Divider(color: Colors.white10),
              ...record.results.entries.map((e) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(e.key, style: const TextStyle(color: Colors.white60)),
                    Text(e.value.toString(), style: const TextStyle(color: AppConstants.tealAccent, fontWeight: FontWeight.bold)),
                  ],
                ),
              )),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.history_toggle_off, size: 64, color: Colors.white10),
          const SizedBox(height: 16),
          Text(t('his_empty'), style: const TextStyle(color: Colors.white24)),
        ],
      ),
    );
  }
}