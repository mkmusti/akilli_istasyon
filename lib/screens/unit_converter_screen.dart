// lib/screens/unit_converter_screen.dart
// Geliştirici: Mustafa Karaosman (mkmusti@gmail.com)
// Sürüm: 1.0.8 - Tam Yerelleştirme ve Modern HUD Güncellemesi

import 'package:flutter/material.dart';
import '../services/engineering_engine.dart';
import '../services/translation_service.dart'; // ✅ Eklendi
import '../utils/app_constants.dart';

class UnitConverterScreen extends StatefulWidget {
  final String lang; // ✅ Eklendi: Navigasyon hatasını çözen parametre

  const UnitConverterScreen({
    super.key,
    required this.lang,
  });

  @override
  State<UnitConverterScreen> createState() => _UnitConverterScreenState();
}

class _UnitConverterScreenState extends State<UnitConverterScreen> {
  late String _cat;
  late String _from;
  late String _to;
  double _input = 1.0;
  double _output = 1.0;

  // Çeviri yardımcısı
  String t(String key) => AppTranslations.t(key, widget.lang);

  // Kategoriler ve birimlerin dile göre anahtarlanması
  late final Map<String, List<String>> _units;

  @override
  void initState() {
    super.initState();

    // Kategori isimlerini dile göre başlatıyoruz
    _units = {
      widget.lang == 'tr' ? 'Isı (Enerji)' : 'Heat (Energy)': ['Joule', 'KiloJoule', 'Kalori (cal)', 'KiloKalori (kcal)', 'BTU', 'kWh', 'Wh'],
      widget.lang == 'tr' ? 'Sıcaklık' : 'Temperature': ['Celsius', 'Fahrenheit', 'Kelvin', 'Rankine'],
      widget.lang == 'tr' ? 'Uzunluk' : 'Length': ['m', 'cm', 'mm', 'km', 'inç', 'ft', 'mil'],
      widget.lang == 'tr' ? 'Alan' : 'Area': ['m²', 'cm²', 'km²', 'hektar', 'dönüm'],
      widget.lang == 'tr' ? 'Hacim' : 'Volume': ['m³', 'litre', 'ml', 'galon', 'ft³'],
      widget.lang == 'tr' ? 'Kütle' : 'Mass': ['kg', 'gram', 'ton', 'libre', 'ons'],
      widget.lang == 'tr' ? 'Hız' : 'Speed': ['m/s', 'km/h', 'mph', 'knot'],
      widget.lang == 'tr' ? 'Kuvvet' : 'Force': ['Newton', 'kN', 'lbf', 'kgf'],
      widget.lang == 'tr' ? 'Basınç' : 'Pressure': ['Pascal', 'Bar', 'Atm', 'PSI', 'mmHg'],
      widget.lang == 'tr' ? 'Güç' : 'Power': ['Watt', 'kW', 'Beygir (HP)', 'BTU/hr'],
      widget.lang == 'tr' ? 'Veri Depolama' : 'Data Storage': ['Bit', 'Byte', 'KB', 'MB', 'GB', 'TB'],
    };

    _cat = _units.keys.firstWhere((k) => k.contains(widget.lang == 'tr' ? 'Uzunluk' : 'Length'));
    _from = _units[_cat]![0];
    _to = _units[_cat]![1];
    _convert();
  }

  void _convert() {
    setState(() {
      _output = EngineeringEngine.convertUnit(_input, _from, _to, _cat);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          widget.lang == 'tr' ? "ÜNİVERSAL ÇEVİRİCİ" : "UNIVERSAL CONVERTER",
          style: const TextStyle(letterSpacing: 1.2, fontSize: 16),
        ),
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Kategori Seçimi
            _buildDropdown(
                widget.lang == 'tr' ? "Kategori" : "Category",
                _cat,
                _units.keys.toList(),
                    (v) {
                  setState(() {
                    _cat = v!;
                    _from = _units[_cat]![0];
                    _to = _units[_cat]![1];
                    _convert();
                  });
                }
            ),
            const SizedBox(height: 25),

            // Giriş Alanı
            TextField(
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                labelText: "${widget.lang == 'tr' ? 'Giriş Değeri' : 'Input Value'} ($_from)",
                labelStyle: const TextStyle(color: AppConstants.tealAccent),
                focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: AppConstants.tealAccent, width: 2)),
                enabledBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.white10)),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.02),
              ),
              onChanged: (v) {
                _input = double.tryParse(v) ?? 0;
                _convert();
              },
            ),

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Icon(Icons.keyboard_double_arrow_down_rounded, color: AppConstants.tealAccent, size: 40),
            ),

            // Sonuç Kartı
            _buildResultCard(),

            const SizedBox(height: 30),

            // Kaynak ve Hedef Birim Seçimi
            Row(
              children: [
                Expanded(child: _buildDropdown(widget.lang == 'tr' ? "Kaynak" : "Source", _from, _units[_cat]!, (v) { _from = v!; _convert(); })),
                const SizedBox(width: 15),
                Expanded(child: _buildDropdown(widget.lang == 'tr' ? "Hedef" : "Target", _to, _units[_cat]!, (v) { _to = v!; _convert(); })),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
          color: AppConstants.tealAccent.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: AppConstants.tealAccent.withValues(alpha: 0.3)),
          boxShadow: [
            BoxShadow(color: AppConstants.tealAccent.withValues(alpha: 0.02), blurRadius: 20, spreadRadius: 5)
          ]
      ),
      child: Column(
        children: [
          SelectableText(
            _output < 0.0001 ? _output.toStringAsExponential(4) : _output.toStringAsFixed(4),
            style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: AppConstants.tealAccent, fontFamily: 'monospace'),
          ),
          const SizedBox(height: 10),
          Text(_to.toUpperCase(), style: const TextStyle(color: Colors.white54, letterSpacing: 2, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildDropdown(String label, String val, List<String> items, Function(String?) onCh) {
    return DropdownButtonFormField<String>(
      value: val,
      dropdownColor: const Color(0xFF1A1A1A),
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white38),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Colors.white10)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: onCh,
    );
  }
}