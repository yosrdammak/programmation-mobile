// lib/features/home/home_page.dart

import 'package:flutter/material.dart';
import '../scanner/scanner_page.dart';
import '../history/history_page.dart';
import '../statistics/statistics_page.dart';
import '../profile/profile_page.dart';
import '../water/water_page.dart';
import '../sport/sport_page.dart';
import '../weight/weight_update_page.dart';
import '../meal_plan/meal_plan_page.dart';
import '../health/health_page.dart';
import '../settings/settings_page.dart';
import '../../models/health_profile.dart';
import '../../services/storage_service.dart';
import '../../services/sound_service.dart';

class HomePage extends StatefulWidget {
  final Function(AppSettings)? onSettingsChanged;
  const HomePage({Key? key, this.onSettingsChanged}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;
  String _lang = 'fr';
  HealthProfile? _healthProfile;  // ✅ Profil santé

  Map<String, Map<String, String>> _t = {
    'more': {'fr': 'Plus', 'en': 'More', 'ar': 'المزيد'},
    'sport': {'fr': '🏋️ Activité physique', 'en': '🏋️ Physical activity', 'ar': '🏋️ نشاط رياضي'},
    'sportSub': {'fr': 'Enregistrez votre sport et calories brûlées', 'en': 'Record your sport and burned calories', 'ar': 'سجل رياضتك والسعرات المحروقة'},
    'weight': {'fr': '⚖️ Suivi du poids', 'en': '⚖️ Weight tracking', 'ar': '⚖️ متابعة الوزن'},
    'weightSub': {'fr': 'Mettez à jour votre poids toutes les 4-5 jours', 'en': 'Update your weight every 4-5 days', 'ar': 'حدث وزنك كل 4-5 أيام'},
    'mealPlan': {'fr': '🥗 Plan nutritionnel', 'en': '🥗 Meal plan', 'ar': '🥗 خطة غذائية'},
    'mealPlanSub': {'fr': 'Planning hebdomadaire personnalisé', 'en': 'Personalized weekly plan', 'ar': 'خطة أسبوعية مخصصة'},
    'health': {'fr': '🏥 Profil Santé', 'en': '🏥 Health Profile', 'ar': '🏥 الملف الصحي'},
    'healthSub': {'fr': 'Diabète, thyroïde, allergies...', 'en': 'Diabetes, thyroid, allergies...', 'ar': 'السكري، الغدة، الحساسية...'},
    'profile': {'fr': '👤 Mon Profil', 'en': '👤 My Profile', 'ar': '👤 ملفي الشخصي'},
    'profileSub': {'fr': 'Modifiez vos informations personnelles', 'en': 'Edit your personal information', 'ar': 'عدل معلوماتك الشخصية'},
    'settings': {'fr': '⚙️ Paramètres', 'en': '⚙️ Settings', 'ar': '⚙️ الإعدادات'},
    'settingsSub': {'fr': 'Notifications, langue, thème...', 'en': 'Notifications, language, theme...', 'ar': 'إشعارات، لغة، سمة...'},
    'scanner': {'fr': 'Scanner', 'en': 'Scanner', 'ar': 'ماسح'},
    'history': {'fr': 'Historique', 'en': 'History', 'ar': 'السجل'},
    'stats': {'fr': 'Stats', 'en': 'Stats', 'ar': 'إحصائيات'},
    'water': {'fr': 'Eau', 'en': 'Water', 'ar': 'ماء'},
    'healthBanner': {'fr': '🩺 Profil santé configuré - Les recommandations sont adaptées', 'en': '🩺 Health profile configured - Recommendations are adapted', 'ar': '🩺 تم تكوين الملف الصحي - التوصيات مخصصة'},
  };

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _loadLang();
    _loadHealthProfile();
    _pages = [
      const ScannerPage(),
      const HistoryPage(),
      const StatisticsPage(),
      const WaterPage(),
      _buildMorePage(),
    ];
  }

  Future<void> _loadLang() async {
    try {
      final settings = await StorageService().getSettings();
      if (mounted) setState(() => _lang = settings.language);
    } catch (e) { _lang = 'fr'; }
  }

  Future<void> _loadHealthProfile() async {
    try {
      final profile = await StorageService().getHealthProfile();
      if (mounted) setState(() => _healthProfile = profile);
    } catch (e) {}
  }

  String _(String key) => _t[key]?[_lang] ?? _t[key]?['fr'] ?? key;

  Widget _buildMorePage() {
    return Scaffold(
      appBar: AppBar(
        title: Text(_('more')),
        elevation: 0, centerTitle: true,
        flexibleSpace: Container(decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.teal[300]!, Colors.teal[200]!], begin: Alignment.topLeft, end: Alignment.bottomRight))),
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // ✅ Bannière santé
        if (_healthProfile != null && _healthProfile!.condition != 'none')
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.teal.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.teal.shade200)),
            child: Row(children: [
              const Icon(Icons.health_and_safety, color: Colors.teal, size: 22),
              const SizedBox(width: 10),
              Expanded(child: Text(_('healthBanner'), style: TextStyle(color: Colors.teal[700], fontSize: 12))),
            ]),
          ),

        _buildMenuCard(icon: Icons.fitness_center, color: Colors.orange, title: _('sport'), subtitle: _('sportSub'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SportPage()))),
        const SizedBox(height: 12),
        _buildMenuCard(icon: Icons.monitor_weight, color: Colors.indigo, title: _('weight'), subtitle: _('weightSub'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WeightUpdatePage()))),
        const SizedBox(height: 12),
        _buildMenuCard(icon: Icons.restaurant_menu, color: Colors.deepPurple, title: _('mealPlan'), subtitle: _('mealPlanSub'), badge: 'IA', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MealPlanPage()))),
        const SizedBox(height: 12),
        _buildMenuCard(icon: Icons.health_and_safety, color: Colors.teal, title: _('health'), subtitle: _('healthSub'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HealthPage()))),
        const SizedBox(height: 12),
        _buildMenuCard(icon: Icons.person, color: const Color(0xFF9575CD), title: _('profile'), subtitle: _('profileSub'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProfilePage()))),
        const SizedBox(height: 12),
        _buildMenuCard(icon: Icons.settings, color: Colors.blueGrey, title: _('settings'), subtitle: _('settingsSub'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SettingsPage(onSettingsChanged: widget.onSettingsChanged)))),
      ]),
    );
  }

  Widget _buildMenuCard({
    required IconData icon, required Color color, required String title,
    required String subtitle, required VoidCallback onTap, String? badge,
  }) {
    return Card(
      elevation: 2, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        onTap: () { SoundService.playClick(); onTap(); },
        borderRadius: BorderRadius.circular(14),
        child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [
          Container(width: 52, height: 52, decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: color, size: 26)),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(child: Text(title, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))),
              if (badge != null) ...[const SizedBox(width: 8), Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: Colors.teal[300], borderRadius: BorderRadius.circular(8)), child: Text(badge, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)))],
            ]),
            const SizedBox(height: 4),
            Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
          ])),
          Icon(Icons.chevron_right, color: Colors.grey[400]),
        ])),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, -5))]),
        child: BottomNavigationBar(
          currentIndex: _index,
          onTap: (i) { SoundService.playClick(); setState(() => _index = i); },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: Colors.teal[300],
          unselectedItemColor: Colors.grey[500],
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
          items: [
            BottomNavigationBarItem(icon: const Icon(Icons.camera_alt), label: _('scanner')),
            BottomNavigationBarItem(icon: const Icon(Icons.history), label: _('history')),
            BottomNavigationBarItem(icon: const Icon(Icons.analytics), label: _('stats')),
            BottomNavigationBarItem(icon: const Icon(Icons.water_drop), label: _('water')),
            BottomNavigationBarItem(icon: const Icon(Icons.more_horiz), label: _('more')),
          ],
        ),
      ),
    );
  }
}