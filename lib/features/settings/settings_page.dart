// lib/features/settings/settings_page.dart
// ✅ Langue fonctionnelle avec callback
// ✅ Traduit en 3 langues (FR/EN/AR)

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/storage_service.dart';
import '../../services/notification_service.dart';
import '../../services/sound_service.dart';

class SettingsPage extends StatefulWidget {
  final Function(AppSettings)? onSettingsChanged;
  const SettingsPage({Key? key, this.onSettingsChanged}) : super(key: key);

  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final StorageService _storage = StorageService();
  AppSettings _settings = AppSettings();
  bool _isLoading = true;
  String _lang = 'fr';

  // ✅ Textes en 3 langues
  Map<String, Map<String, String>> _t = {
    'title': {'fr': '⚙️ Paramètres', 'en': '⚙️ Settings', 'ar': '⚙️ الإعدادات'},
    'appearance': {'fr': '🎨 Apparence', 'en': '🎨 Appearance', 'ar': '🎨 المظهر'},
    'darkMode': {'fr': 'Mode sombre', 'en': 'Dark mode', 'ar': 'الوضع الداكن'},
    'darkModeSub': {'fr': 'Interface en thème sombre', 'en': 'Dark theme interface', 'ar': 'واجهة بالسمة الداكنة'},
    'darkActivated': {'fr': '🌙 Mode sombre activé', 'en': '🌙 Dark mode activated', 'ar': '🌙 تم تفعيل الوضع الداكن'},
    'lightActivated': {'fr': '☀️ Mode clair activé', 'en': '☀️ Light mode activated', 'ar': '☀️ تم تفعيل الوضع الفاتح'},
    'language': {'fr': '🌍 Langue', 'en': '🌍 Language', 'ar': '🌍 اللغة'},
    'french': {'fr': '🇫🇷 Français', 'en': '🇫🇷 French', 'ar': '🇫🇷 الفرنسية'},
    'frenchSub': {'fr': 'Langue par défaut', 'en': 'Default language', 'ar': 'اللغة الافتراضية'},
    'english': {'fr': '🇬🇧 English', 'en': '🇬🇧 English', 'ar': '🇬🇧 الإنجليزية'},
    'englishSub': {'fr': 'Default language', 'en': 'Default language', 'ar': 'اللغة الافتراضية'},
    'arabic': {'fr': '🇸🇦 العربية', 'en': '🇸🇦 Arabic', 'ar': '🇸🇦 العربية'},
    'arabicSub': {'fr': 'اللغة الافتراضية', 'en': 'Default language', 'ar': 'اللغة الافتراضية'},
    'langInfo': {'fr': 'ℹ️ La langue sera appliquée immédiatement.', 'en': 'ℹ️ The language will be applied immediately.', 'ar': 'ℹ️ سيتم تطبيق اللغة فوراً.'},
    'langChanged': {'fr': '✅ Langue changée en ', 'en': '✅ Language changed to ', 'ar': '✅ تم تغيير اللغة إلى '},
    'notifications': {'fr': '🔔 Notifications', 'en': '🔔 Notifications', 'ar': '🔔 الإشعارات'},
    'waterReminder': {'fr': 'Rappels hydratation', 'en': 'Water reminders', 'ar': 'تذكير بشرب الماء'},
    'waterReminderSub': {'fr': 'Rappel toutes les 1h30', 'en': 'Reminder every 1h30', 'ar': 'تذكير كل 1س30د'},
    'dailySummary': {'fr': 'Résumé quotidien', 'en': 'Daily summary', 'ar': 'ملخص يومي'},
    'dailySummarySub': {'fr': 'Rapport à 20h chaque soir', 'en': 'Report at 8pm every evening', 'ar': 'تقرير عند 20:00 كل مساء'},
    'weightReminder': {'fr': 'Rappel pesée', 'en': 'Weight reminder', 'ar': 'تذكير بالوزن'},
    'weightReminderSub': {'fr': 'Rappel tous les 4-5 jours', 'en': 'Reminder every 4-5 days', 'ar': 'تذكير كل 4-5 أيام'},
    'sound': {'fr': '🔊 Son & Vibrations', 'en': '🔊 Sound & Vibration', 'ar': '🔊 الصوت والاهتزاز'},
    'soundEffects': {'fr': 'Effets sonores', 'en': 'Sound effects', 'ar': 'مؤثرات صوتية'},
    'soundEffectsSub': {'fr': 'Sons lors des scans et actions', 'en': 'Sounds during scans and actions', 'ar': 'أصوات أثناء المسح والإجراءات'},
    'vibration': {'fr': 'Vibration', 'en': 'Vibration', 'ar': 'اهتزاز'},
    'vibrationSub': {'fr': 'Retour haptique', 'en': 'Haptic feedback', 'ar': 'ردود فعل لمسية'},
    'soundGuide': {'fr': '🎵 Configuration des effets sonores', 'en': '🎵 Sound effects setup', 'ar': '🎵 إعداد المؤثرات الصوتية'},
    'soundGuideTitle': {'fr': 'Pour activer les effets sonores :', 'en': 'To enable sound effects:', 'ar': 'لتفعيل المؤثرات الصوتية:'},
    'about': {'fr': 'ℹ️ À propos', 'en': 'ℹ️ About', 'ar': 'ℹ️ حول'},
    'app': {'fr': 'Application', 'en': 'Application', 'ar': 'التطبيق'},
    'appName': {'fr': 'NutriTrack Pro v2.0 🇹🇳', 'en': 'NutriTrack Pro v2.0 🇹🇳', 'ar': 'NutriTrack Pro v2.0 🇹🇳'},
    'ai': {'fr': 'IA utilisée', 'en': 'AI used', 'ar': 'الذكاء الاصطناعي'},
    'aiDesc': {'fr': 'ML Kit (Google) + Algorithme nutritionnel', 'en': 'ML Kit (Google) + Nutritional algorithm', 'ar': 'ML Kit (Google) + خوارزمية غذائية'},
    'db': {'fr': 'Base de données', 'en': 'Database', 'ar': 'قاعدة البيانات'},
    'dbDesc': {'fr': 'Aliments tunisiens et internationaux', 'en': 'Tunisian and international foods', 'ar': 'أطعمة تونسية وعالمية'},
    'privacy': {'fr': 'Confidentialité', 'en': 'Privacy', 'ar': 'الخصوصية'},
    'privacyDesc': {'fr': 'Données locales + Firebase Realtime Database', 'en': 'Local data + Firebase Realtime Database', 'ar': 'بيانات محلية + Firebase'},
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await _storage.getSettings();
    setState(() { _settings = s; _lang = s.language; _isLoading = false; });
  }

  String _(String key) => _t[key]?[_lang] ?? _t[key]?['fr'] ?? key;

  Future<void> _save(AppSettings newSettings) async {
    setState(() => _settings = newSettings);
    await _storage.saveSettings(newSettings);
    widget.onSettingsChanged?.call(newSettings);

    try {
      final notifService = NotificationService();
      await notifService.scheduleWaterReminders(enabled: newSettings.waterReminders);
      await notifService.scheduleDailySummary(enabled: newSettings.dailySummaryNotification);
      await notifService.scheduleWeightCheckReminder(enabled: newSettings.weightReminder);
    } catch (e) { debugPrint('⚠️ Notifications: $e'); }

    if (newSettings.vibration) HapticFeedback.lightImpact();
    SoundService.playClick();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(
        title: Text(_('title')), centerTitle: true, elevation: 0,
        flexibleSpace: Container(decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.blueGrey.shade700, Colors.blueGrey.shade400], begin: Alignment.topLeft, end: Alignment.bottomRight))),
      ),
      body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _sectionHeader(_('appearance')),
        _buildCard([_buildSwitch(icon: Icons.dark_mode, title: _('darkMode'), subtitle: _('darkModeSub'), value: _settings.darkMode, onChanged: (v) { _save(_settings.copyWith(darkMode: v)); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(v ? _('darkActivated') : _('lightActivated')), backgroundColor: Colors.green[700], duration: const Duration(seconds: 2))); })]),
        const SizedBox(height: 16),

        _sectionHeader(_('language')),
        _buildCard([
          _buildLanguageTile(_('french'), 'fr', _('frenchSub')),
          const Divider(height: 1),
          _buildLanguageTile(_('english'), 'en', _('englishSub')),
          const Divider(height: 1),
          _buildLanguageTile(_('arabic'), 'ar', _('arabicSub')),
        ]),
        Padding(padding: const EdgeInsets.only(top: 8, left: 4), child: Text(_('langInfo'), style: TextStyle(fontSize: 11, color: Colors.grey.shade500, fontStyle: FontStyle.italic))),
        const SizedBox(height: 16),

        _sectionHeader(_('notifications')),
        _buildCard([
          _buildSwitch(icon: Icons.water_drop, iconColor: Colors.blue, title: _('waterReminder'), subtitle: _('waterReminderSub'), value: _settings.waterReminders, onChanged: (v) => _save(_settings.copyWith(waterReminders: v))),
          const Divider(height: 1),
          _buildSwitch(icon: Icons.bar_chart, iconColor: Colors.green, title: _('dailySummary'), subtitle: _('dailySummarySub'), value: _settings.dailySummaryNotification, onChanged: (v) => _save(_settings.copyWith(dailySummaryNotification: v))),
          const Divider(height: 1),
          _buildSwitch(icon: Icons.monitor_weight, iconColor: Colors.indigo, title: _('weightReminder'), subtitle: _('weightReminderSub'), value: _settings.weightReminder, onChanged: (v) => _save(_settings.copyWith(weightReminder: v))),
        ]),
        const SizedBox(height: 16),

        _sectionHeader(_('sound')),
        _buildCard([
          _buildSwitch(icon: Icons.volume_up, iconColor: Colors.purple, title: _('soundEffects'), subtitle: _('soundEffectsSub'), value: _settings.soundEffects, onChanged: (v) => _save(_settings.copyWith(soundEffects: v))),
          const Divider(height: 1),
          _buildSwitch(icon: Icons.vibration, iconColor: Colors.orange, title: _('vibration'), subtitle: _('vibrationSub'), value: _settings.vibration, onChanged: (v) => _save(_settings.copyWith(vibration: v))),
        ]),
        const SizedBox(height: 16),

        _sectionHeader(_('soundGuide')),
        _buildCard([Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_('soundGuideTitle'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)), const SizedBox(height: 12),
          _buildGuideStep('1', 'Ajoutez audioplayers à pubspec.yaml :', 'audioplayers: ^5.2.0', Colors.blue),
          _buildGuideStep('2', 'Créez le dossier assets/sounds/', 'Ajoutez vos fichiers .mp3 ou .wav', Colors.green),
          _buildGuideStep('3', 'Déclarez les assets dans pubspec.yaml :', 'assets:\n  - assets/sounds/', Colors.orange),
          _buildGuideStep('4', 'Sons recommandés :', '• scan_success.mp3\n• scan_error.mp3\n• water_drop.mp3\n• achievement.mp3', Colors.purple),
        ]))]),
        const SizedBox(height: 16),

        _sectionHeader(_('about')),
        _buildCard([
          _buildInfoTile(Icons.apps, _('app'), _('appName')),
          const Divider(height: 1),
          _buildInfoTile(Icons.psychology, _('ai'), _('aiDesc')),
          const Divider(height: 1),
          _buildInfoTile(Icons.restaurant, _('db'), _('dbDesc')),
          const Divider(height: 1),
          _buildInfoTile(Icons.privacy_tip, _('privacy'), _('privacyDesc')),
        ]),
        const SizedBox(height: 32),
      ])),
    );
  }

  Widget _buildGuideStep(String num, String title, String code, Color color) {
    return Padding(padding: const EdgeInsets.only(bottom: 12), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(width: 24, height: 24, decoration: BoxDecoration(color: color, shape: BoxShape.circle), child: Center(child: Text(num, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)))),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)), const SizedBox(height: 2),
        Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(6)), child: Text(code, style: const TextStyle(fontSize: 11, fontFamily: 'monospace', color: Colors.black87))),
      ])),
    ]));
  }

  Widget _sectionHeader(String title) => Padding(padding: const EdgeInsets.only(bottom: 8, left: 4), child: Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.grey.shade600, letterSpacing: 0.5)));
  Widget _buildCard(List<Widget> children) => Card(elevation: 2, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), child: Column(children: children));

  Widget _buildSwitch({required IconData icon, Color? iconColor, required String title, required String subtitle, required bool value, required ValueChanged<bool> onChanged}) {
    final color = iconColor ?? Colors.grey;
    return SwitchListTile(
      secondary: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)), child: Icon(icon, color: color, size: 20)),
      title: Text(title, style: const TextStyle(fontSize: 14)), subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)), value: value, onChanged: onChanged, activeColor: Colors.green,
    );
  }

  Widget _buildLanguageTile(String label, String code, String subtitle) {
    final isSelected = _settings.language == code;
    return ListTile(
      title: Text(label, style: const TextStyle(fontSize: 14)), subtitle: Text(subtitle, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
      trailing: isSelected ? const Icon(Icons.check_circle, color: Colors.green) : const Icon(Icons.radio_button_unchecked, color: Colors.grey),
      selected: isSelected, selectedTileColor: Colors.green.shade50, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onTap: () {
        if (!isSelected) {
          _save(_settings.copyWith(language: code));
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${_('langChanged')}$label'), backgroundColor: Colors.green[700], duration: const Duration(seconds: 2), behavior: SnackBarBehavior.floating));
        }
      },
    );
  }

  Widget _buildInfoTile(IconData icon, String title, String subtitle) {
    return ListTile(
      leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)), child: Icon(icon, color: Colors.grey.shade600, size: 20)),
      title: Text(title, style: const TextStyle(fontSize: 14)), subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}