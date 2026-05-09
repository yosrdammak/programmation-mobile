// lib/main.dart

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'firebase_options.dart';
import 'services/storage_service.dart';
import 'services/notification_service.dart';
import 'features/home/home_page.dart';
import 'features/profile/profile_page.dart';
import 'features/health/health_page.dart';
import 'features/water/water_page.dart';
import 'features/sport/sport_page.dart';
import 'features/weight/weight_update_page.dart';
import 'features/meal_plan/meal_plan_page.dart';
import 'features/settings/settings_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr_FR', null);

  // ✅ 1. Initialiser et demander la permission de notification
  final notifService = NotificationService();
  await notifService.init();
  await notifService.requestPermission();
  print('✅ Notifications initialisées');

  // ✅ 2. Firebase
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    print('✅ Firebase initialisé');
  } catch (e) { print('❌ Firebase: $e'); }

  // ✅ 3. Charger les paramètres
  AppSettings settings;
  try {
    settings = await StorageService().getSettings();
  } catch (e) {
    print('⚠️ Paramètres par défaut: $e');
    settings = AppSettings();
  }

  print('🔔 waterReminders: ${settings.waterReminders}');
  print('🔔 dailySummary: ${settings.dailySummaryNotification}');
  print('🔔 weightReminder: ${settings.weightReminder}');
  print('🔔 langue: ${settings.language}');

  // ✅ 4. Programmer les notifications avec la langue sauvegardée
  try {
    await notifService.scheduleWaterReminders(enabled: settings.waterReminders, lang: settings.language);
    await notifService.scheduleDailySummary(enabled: settings.dailySummaryNotification, lang: settings.language);
    await notifService.scheduleWeightCheckReminder(enabled: settings.weightReminder, lang: settings.language);
    print('✅ Notifications programmées');
  } catch (e) { print('⚠️ Programmation notifications: $e'); }

  runApp(FoodScannerApp(initialSettings: settings));
}

class FoodScannerApp extends StatefulWidget {
  final AppSettings initialSettings;
  const FoodScannerApp({Key? key, required this.initialSettings}) : super(key: key);
  @override
  State<FoodScannerApp> createState() => _FoodScannerAppState();
}

class _FoodScannerAppState extends State<FoodScannerApp> {
  late AppSettings _settings;
  late Locale _locale;

  @override
  void initState() {
    super.initState();
    _settings = widget.initialSettings;
    _locale = _getLocaleFromLanguage(_settings.language);
  }

  Locale _getLocaleFromLanguage(String language) {
    switch (language) {
      case 'en': return const Locale('en');
      case 'ar': return const Locale('ar');
      default: return const Locale('fr');
    }
  }

  void _onSettingsChanged(AppSettings s) {
    setState(() { _settings = s; _locale = _getLocaleFromLanguage(s.language); });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NutriTrack Pro',
      debugShowCheckedModeBanner: false,
      locale: _locale,
      supportedLocales: const [Locale('fr'), Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      themeMode: _settings.darkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        primarySwatch: Colors.teal, useMaterial3: true,
        appBarTheme: const AppBarTheme(elevation: 0, centerTitle: true, foregroundColor: Colors.white),
        cardTheme: CardThemeData(elevation: 2, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
        elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14))),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark, primarySwatch: Colors.teal, useMaterial3: true,
        appBarTheme: const AppBarTheme(elevation: 0, centerTitle: true, foregroundColor: Colors.white),
        cardTheme: CardThemeData(elevation: 2, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
      ),
      home: HomePage(onSettingsChanged: _onSettingsChanged),
      routes: {
        '/profile': (ctx) => ProfilePage(),
        '/health': (ctx) => const HealthPage(),
        '/water': (ctx) => const WaterPage(),
        '/sport': (ctx) => const SportPage(),
        '/weight': (ctx) => const WeightUpdatePage(),
        '/meal-plan': (ctx) => const MealPlanPage(),
        '/settings': (ctx) => SettingsPage(onSettingsChanged: _onSettingsChanged),
      },
    );
  }
}