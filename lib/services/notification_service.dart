// lib/services/notification_service.dart

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;
import 'dart:async';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  Timer? _waterTimer;

  static const int waterBaseId = 10;
  static const int dailySummaryId = 2;
  static const int weightCheckId = 3;

  Future<void> init() async {
    if (_initialized) return;
    tzdata.initializeTimeZones();
    final location = tz.getLocation("Africa/Tunis");
    tz.setLocalLocation(location);
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(const InitializationSettings(android: android));
    await _createChannels();
    _initialized = true;
    print('✅ NotificationService initialisé');
  }

  Future<void> _ensureInit() async {
    if (!_initialized) await init();
  }

  Future<void> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      await android.requestNotificationsPermission();
      print('✅ Permission notification demandée');
    }
  }

  Future<void> _createChannels() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel('water', 'Rappels eau', description: 'Rappels hydratation', importance: Importance.high),
    );
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel('summary', 'Résumé quotidien', description: 'Résumé nutritionnel', importance: Importance.high),
    );
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel('weight', 'Suivi du poids', description: 'Rappel pesée', importance: Importance.defaultImportance),
    );
    print('✅ Canaux de notification créés');
  }

  // =====================================================
  // 💧 RAPPELS D'EAU - Toutes les 1h (8 fois par jour)
  // =====================================================
  Future<void> scheduleWaterReminders({bool enabled = true, String lang = 'fr'}) async {
    await _ensureInit();
    print('🔔 scheduleWaterReminders - enabled: $enabled, lang: $lang');

    _waterTimer?.cancel();

    if (!enabled) {
      print('🔔 Rappels eau DÉSACTIVÉS');
      return;
    }

    String title = lang == 'ar' ? '💧 تذكير بشرب الماء' : lang == 'en' ? '💧 Hydration reminder' : '💧 Rappel hydratation';
    String body = lang == 'ar' ? 'لا تنس شرب الماء!' : lang == 'en' ? "Don't forget to drink water!" : "N'oubliez pas de boire de l'eau !";

    print('🔔 Démarrage des rappels d\'eau toutes les 1h...');

    int count = 0;
    _waterTimer = Timer.periodic(const Duration(hours: 1), (timer) {
      count++;
      if (count > 8) {
        timer.cancel();
        print('🔔 Rappels d\'eau terminés (8 envoyés)');
        return;
      }
      _plugin.show(
        waterBaseId + count,
        '$title (${count}/8)',
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails('water', 'Rappels eau', channelDescription: 'Hydratation', importance: Importance.high, priority: Priority.high),
        ),
      );
      print('🔔 Eau #$count envoyée à ${DateTime.now().hour}:${DateTime.now().minute}');
    });

    print('🔔 Première alerte eau dans 1 heure');
  }

  // =====================================================
  // 📊 RÉSUMÉ QUOTIDIEN (20h00)
  // =====================================================
  Future<void> scheduleDailySummary({bool enabled = true, String lang = 'fr'}) async {
    await _ensureInit();
    await _plugin.cancel(dailySummaryId);
    if (!enabled) return;

    final now = tz.TZDateTime.now(tz.local);
    var t = tz.TZDateTime(tz.local, now.year, now.month, now.day, 20, 0);
    if (t.isBefore(now)) t = t.add(const Duration(days: 1));

    String title = lang == 'ar' ? '📊 ملخص يومك' : lang == 'en' ? '📊 Your daily summary' : '📊 Résumé de votre journée';
    String body = lang == 'ar' ? 'راجع إحصائياتك الغذائية اليوم!' : lang == 'en' ? 'Check your daily nutrition stats!' : 'Consultez vos statistiques nutritionnelles du jour !';

    await _plugin.zonedSchedule(
      dailySummaryId, title, body, t,
      const NotificationDetails(android: AndroidNotificationDetails('summary', 'Résumé quotidien', channelDescription: 'Résumé', importance: Importance.high, priority: Priority.high)),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
    print('🔔 Résumé quotidien programmé à 20:00');
  }

  // =====================================================
  // ⚖️ RAPPEL PESÉE (tous les 4 jours)
  // =====================================================
  Future<void> scheduleWeightCheckReminder({bool enabled = true, String lang = 'fr'}) async {
    await _ensureInit();
    await _plugin.cancel(weightCheckId);
    if (!enabled) return;

    final t = tz.TZDateTime.now(tz.local).add(const Duration(days: 4));

    String title = lang == 'ar' ? '⚖️ تحديث الوزن' : lang == 'en' ? '⚖️ Weight update' : '⚖️ Mise à jour du poids';
    String body = lang == 'ar' ? 'حان وقت قياس وزنك!' : lang == 'en' ? 'Time to weigh yourself!' : 'Il est temps de vous peser !';

    await _plugin.zonedSchedule(
      weightCheckId, title, body, t,
      const NotificationDetails(android: AndroidNotificationDetails('weight', 'Suivi du poids', channelDescription: 'Poids', importance: Importance.defaultImportance, priority: Priority.defaultPriority)),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
    print('🔔 Rappel pesée programmé dans 4 jours');
  }

  // =====================================================
  // ⚡ NOTIFICATION INSTANTANÉE
  // =====================================================
  Future<void> showInstant({required int id, required String title, required String body}) async {
    await _ensureInit();
    await _plugin.show(
      id, title, body,
      const NotificationDetails(android: AndroidNotificationDetails('instant', 'Notifications', channelDescription: 'Notifications', importance: Importance.high, priority: Priority.high)),
    );
  }

  Future<void> cancelAll() async {
    _waterTimer?.cancel();
    await _plugin.cancelAll();
  }
}