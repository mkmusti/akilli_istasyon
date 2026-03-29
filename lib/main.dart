import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Proje Dosyaları
import 'screens/measure_screen.dart';
import 'viewmodels/measurement_viewmodel.dart';

// Geliştirici: Mustafa Karaosman (mkmusti@gmail.com)
// Paket: com.karaosman.geometri_olcer

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. SharedPreferences'tan verileri çekiyoruz
  final prefs = await SharedPreferences.getInstance();

  double savedHeight = prefs.getDouble('user_height') ?? 1.70;
  bool isDark = prefs.getBool('is_dark_mode') ?? true;
  String lang = prefs.getString('app_language') ?? 'tr';

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) {
          final vm = MeasurementViewModel();
          vm.updateHeight(savedHeight); // Kayıtlı boyu ViewModel'e yükle
          return vm;
        }),
      ],
      child: MyApp(
        initialDarkMode: isDark,
        initialLanguage: lang,
      ),
    ),
  );
}

class MyApp extends StatefulWidget {
  final bool initialDarkMode;
  final String initialLanguage;

  const MyApp({
    super.key,
    required this.initialDarkMode,
    required this.initialLanguage,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late bool _isDarkMode;
  late String _language;

  @override
  void initState() {
    super.initState();
    _isDarkMode = widget.initialDarkMode;
    _language = widget.initialLanguage;
  }

  // Tema ve Dil değişimlerini yöneten merkezi metodlar
  void _updateTheme(bool value) {
    setState(() => _isDarkMode = value);
  }

  void _updateLanguage(String lang) {
    setState(() => _language = lang);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Geometri Ölçer',
      debugShowCheckedModeBanner: false,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.teal,
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        primarySwatch: Colors.teal,
        useMaterial3: true,
      ),
      // MeasureScreen artık bu ayarları kabul edecek şekilde güncellendi
      home: MeasureScreen(
        isDarkMode: _isDarkMode,
        language: _language,
        onThemeChanged: _updateTheme,
        onLanguageChanged: _updateLanguage,
      ),
    );
  }
}