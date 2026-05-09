// lib/features/statistics/statistics_page.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../models/user_profile.dart';
import '../../models/sport_activity.dart';
import '../../services/user_service.dart';
import '../../services/storage_service.dart';
import '../../core/weight_advisor.dart';

class StatisticsPage extends StatefulWidget {
  const StatisticsPage({Key? key}) : super(key: key);

  @override
  _StatisticsPageState createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage>
    with TickerProviderStateMixin {
  UserProfile? _profile;
  int _todayCalories = 0;
  int _weeklyAverage = 0;
  int _todayScanCount = 0;
  int _totalScans = 0;
  int _streak = 0;
  Map<String, int> _weeklyData = {};
  Map<String, double> _todayMacros = {'proteins': 0, 'carbs': 0, 'fats': 0};
  List<Map<String, dynamic>> _recentMeals = [];
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';
  String _lang = 'fr';

  int _caloriesBurned = 0;
  double _estimatedWeight = 0;
  int _waterBurned = 0;

  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;

  static const Color _primary = Color(0xFF00897B);
  static const Color _primaryDark = Color(0xFF00695C);
  static const Color _accent = Color(0xFF6C63FF);
  static const Color _warn = Color(0xFFFF6B35);
  static const Color _burnColor = Color(0xFFFF7043);
  static const Color _surface = Color(0xFFF8FAFB);
  static const Color _cardBg = Color(0xFFFFFFFF);
  static const Color _textPrimary = Color(0xFF1A1D2E);
  static const Color _textSecondary = Color(0xFF8A94A6);

  Map<String, Map<String, String>> _t = {
    'loading': {
      'fr': 'Chargement...',
      'en': 'Loading...',
      'ar': 'جاري التحميل...',
    },
    'stats': {'fr': 'Statistiques', 'en': 'Statistics', 'ar': 'إحصائيات'},
    'error': {
      'fr': 'Une erreur est survenue',
      'en': 'An error occurred',
      'ar': 'حدث خطأ',
    },
    'retry': {'fr': 'Réessayer', 'en': 'Retry', 'ar': 'إعادة المحاولة'},
    'noProfile': {
      'fr': 'Configurez votre profil',
      'en': 'Configure your profile',
      'ar': 'أعد ضبط ملفك',
    },
    'noProfileDesc': {
      'fr': 'Créez votre profil pour accéder à votre tableau de bord.',
      'en': 'Create your profile to access your dashboard.',
      'ar': 'أنشئ ملفك للوصول إلى لوحة التحكم.',
    },
    'createProfile': {
      'fr': 'Créer mon profil',
      'en': 'Create my profile',
      'ar': 'إنشاء ملفي',
    },
    'mealsToday': {
      'fr': "Repas\naujourd'hui",
      'en': "Meals\ntoday",
      'ar': 'وجبات\nاليوم',
    },
    'streak': {
      'fr': 'Jours\nconsécutifs',
      'en': 'Streak\ndays',
      'ar': 'أيام\nمتتالية',
    },
    'avgKcal': {
      'fr': 'Moy.\nkcal/jour',
      'en': 'Avg\nkcal/day',
      'ar': 'متوسط\nسعرة/يوم',
    },
    'caloriesToday': {
      'fr': 'Calories du jour',
      'en': "Today's calories",
      'ar': 'سعرات اليوم',
    },
    'target': {'fr': 'Objectif', 'en': 'Target', 'ar': 'الهدف'},
    'remaining': {'fr': 'Restant', 'en': 'Remaining', 'ar': 'متبقي'},
    'exceeded': {'fr': 'Dépassé', 'en': 'Exceeded', 'ar': 'تجاوز'},
    'kcal': {'fr': 'kcal', 'en': 'kcal', 'ar': 'سعرة'},
    'ofTarget': {
      'fr': "% de l'objectif",
      'en': '% of target',
      'ar': '% من الهدف',
    },
    'macros': {'fr': 'Macros', 'en': 'Macros', 'ar': 'مغذيات'},
    'scanForMacros': {
      'fr': 'Scannez pour voir vos macros',
      'en': 'Scan to see your macros',
      'ar': 'امسح لرؤية المغذيات',
    },
    'proteins': {'fr': 'Protéines', 'en': 'Proteins', 'ar': 'بروتينات'},
    'carbs': {'fr': 'Glucides', 'en': 'Carbs', 'ar': 'كربوهيدرات'},
    'fats': {'fr': 'Lipides', 'en': 'Fats', 'ar': 'دهون'},
    'week': {'fr': '7 jours', 'en': '7 days', 'ar': '7 أيام'},
    'avg': {'fr': 'Moy:', 'en': 'Avg:', 'ar': 'متوسط:'},
    'noData': {'fr': 'Aucune donnée', 'en': 'No data', 'ar': 'لا توجد بيانات'},
    'bmi': {'fr': 'IMC', 'en': 'BMI', 'ar': 'مؤشر الكتلة'},
    'progress': {'fr': 'Progression', 'en': 'Progress', 'ar': 'التقدم'},
    'loss': {'fr': 'Perte de', 'en': 'Loss of', 'ar': 'خسارة'},
    'gain': {'fr': 'Prise de', 'en': 'Gain of', 'ar': 'زيادة'},
    'weeks': {'fr': 'sem.', 'en': 'wks', 'ar': 'أسابيع'},
    'recentMeals': {
      'fr': 'Repas récents',
      'en': 'Recent meals',
      'ar': 'وجبات حديثة',
    },
    'noMeals': {
      'fr': 'Aucun repas scanné',
      'en': 'No meals scanned',
      'ar': 'لا وجبات ممسوحة',
    },
    'coach': {'fr': 'Coach', 'en': 'Coach', 'ar': 'مدرب'},
    'unknown': {'fr': 'Inconnu', 'en': 'Unknown', 'ar': 'غير معروف'},
    'calBalance': {
      'fr': 'Bilan calorique',
      'en': 'Caloric balance',
      'ar': 'الميزان الحراري',
    },
    'consumed': {'fr': 'Consommé', 'en': 'Consumed', 'ar': 'مستهلك'},
    'burned': {'fr': 'Brûlé', 'en': 'Burned', 'ar': 'محروق'},
    'net': {'fr': 'Net', 'en': 'Net', 'ar': 'الصافي'},
    'estWeight': {
      'fr': 'Poids estimé',
      'en': 'Est. weight',
      'ar': 'الوزن المقدر',
    },
    'lastUpdate': {
      'fr': 'Dernière pesée',
      'en': 'Last weigh-in',
      'ar': 'آخر وزن',
    },
  };

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _loadData();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  String _(String k) => _t[k]?[_lang] ?? _t[k]?['fr'] ?? k;

  // ✅ CORRECTION : Objectif calorique adapté homme/femme
  int get _dailyTarget {
    if (_profile == null) return 2000;
    final base = _profile!.getDailyCalorieRecommendation();
    switch (_profile!.gender.toLowerCase()) {
      case 'male':
        return (base * 1.10).round(); // 🔵 Homme +10%
      case 'female':
        return (base * 0.90).round(); // 🩷 Femme -10%
      default:
        return base;
    }
  }

  double get _calorieProgress =>
      (_todayCalories / _dailyTarget).clamp(0.0, 1.0);
  int get _netCalories => _todayCalories - _caloriesBurned - _waterBurned;
  Color get _calorieColor {
    if (_calorieProgress >= 1.0) return _warn;
    if (_calorieProgress >= 0.8) return const Color(0xFFFFB800);
    return _primary;
  }

  Color _getBMIColor(double bmi) {
    if (bmi < 18.5) return const Color(0xFF64B5F6);
    if (bmi < 25) return _primary;
    if (bmi < 30) return const Color(0xFFFFB800);
    return _warn;
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
      _errorMessage = '';
    });
    try {
      final userService = UserService();
      final profile = await userService.getUserProfile();
      if (profile == null) {
        setState(() {
          _profile = null;
          _isLoading = false;
        });
        return;
      }
      final storageService = StorageService();
      final scans = await storageService.getScans();
      final sports = await storageService.getTodaySportActivities();
      final waterIntakes = await storageService.getTodayWaterIntakes();
      final settings = await storageService.getSettings();
      _lang = settings.language;
      final today = DateTime.now();

      int todayCal = 0, todayCount = 0;
      final weekAgo = today.subtract(const Duration(days: 7));
      int weekTotal = 0;
      final Map<String, int> weekMap = {};
      List<Map<String, dynamic>> recent = [];
      for (int i = 6; i >= 0; i--) {
        final day = today.subtract(Duration(days: i));
        weekMap['${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}'] =
            0;
      }
      scans.sort((a, b) {
        final aTs = (a['timestamp'] as num?)?.toInt() ?? 0;
        final bTs = (b['timestamp'] as num?)?.toInt() ?? 0;
        return bTs.compareTo(aTs);
      });
      for (var scan in scans) {
        final ds = scan['date'] as String?;
        if (ds == null) continue;
        final d = DateTime.tryParse(ds);
        if (d == null) continue;
        if (d.year == today.year &&
            d.month == today.month &&
            d.day == today.day) {
          todayCal += (scan['calories'] as num?)?.toInt() ?? 0;
          todayCount++;
        }
        if (d.isAfter(weekAgo)) {
          final k =
              '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
          if (weekMap.containsKey(k))
            weekMap[k] =
                (weekMap[k] ?? 0) + ((scan['calories'] as num?)?.toInt() ?? 0);
          weekTotal += (scan['calories'] as num?)?.toInt() ?? 0;
        }
        if (recent.length < 5) recent.add(scan);
      }

      int calBurned = sports.fold(0, (sum, s) => sum + (s.caloriesBurned ?? 0));
      int waterMl = waterIntakes.fold(0, (sum, w) => sum + w.amountMl);
      int waterBurn = (waterMl / 30).round();

      double estimatedWeight = profile.initialWeight;
      if (profile.weightHistory.isNotEmpty) {
        estimatedWeight = profile.weightHistory.last.weight;
      }
      int netWeekly = weekTotal - (calBurned * 7) - (waterBurn * 7);
      double weightChange = netWeekly / 7700.0;
      estimatedWeight += weightChange;

      if (mounted) {
        setState(() {
          _profile = profile;
          _todayCalories = todayCal;
          _todayScanCount = todayCount;
          _totalScans = scans.length;
          _weeklyAverage = (weekTotal / 7).round();
          _weeklyData = weekMap;
          _streak = _calculateStreak(scans);
          _recentMeals = recent;
          _caloriesBurned = calBurned;
          _waterBurned = waterBurn;
          _estimatedWeight = estimatedWeight;
          _isLoading = false;
        });
        _fadeCtrl.forward(from: 0);
      }
    } catch (e) {
      if (mounted)
        setState(() {
          _isLoading = false;
          _hasError = true;
          _errorMessage = e.toString();
        });
    }
  }

  int _calculateStreak(List<Map<String, dynamic>> scans) {
    if (scans.isEmpty) return 0;
    final Set<String> days = {};
    for (var s in scans) {
      final ds = s['date'] as String?;
      if (ds != null) {
        final d = DateTime.tryParse(ds);
        if (d != null)
          days.add(
            '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}',
          );
      }
    }
    final today = DateTime.now();
    int streak = 0;
    for (int i = 0; i < 30; i++) {
      final day = today.subtract(Duration(days: i));
      if (days.contains(
        '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}',
      ))
        streak++;
      else if (i > 0)
        break;
    }
    return streak;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return _buildLoading();
    if (_hasError) return _buildError();
    if (_profile == null) return _buildNoProfile();
    return Scaffold(
      backgroundColor: _surface,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: RefreshIndicator(
          onRefresh: _loadData,
          color: _primary,
          child: CustomScrollView(
            slivers: [
              _buildSliverAppBar(),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    const SizedBox(height: 16),
                    _buildTopKPIs(),
                    const SizedBox(height: 16),
                    _buildCalBalanceCard(),
                    const SizedBox(height: 16),
                    _buildCalorieCard(),
                    const SizedBox(height: 16),
                    _buildWeightEstimateCard(),
                    const SizedBox(height: 16),
                    _buildMacrosCard(),
                    const SizedBox(height: 16),
                    _buildWeeklyChart(),
                    const SizedBox(height: 16),
                    _buildBMICard(),
                    const SizedBox(height: 16),
                    _buildGoalProgressCard(),
                    const SizedBox(height: 16),
                    _buildRecentMealsCard(),
                    const SizedBox(height: 16),
                    _buildCoachCard(),
                    const SizedBox(height: 80),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCalBalanceCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardTitle(_('calBalance'), "⚖️"),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildBalanceItem(
                '🍽️',
                '$_todayCalories',
                _('consumed'),
                _primary,
              ),
              Container(height: 40, width: 1, color: Colors.grey[200]),
              _buildBalanceItem(
                '🔥',
                '${_caloriesBurned + _waterBurned}',
                _('burned'),
                _burnColor,
              ),
              Container(height: 40, width: 1, color: Colors.grey[200]),
              _buildBalanceItem(
                '📊',
                '$_netCalories',
                _('net'),
                _netCalories <= 0 ? Colors.green : Colors.orange,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceItem(
    String emoji,
    String value,
    String label,
    Color color,
  ) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 22)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(label, style: TextStyle(fontSize: 10, color: _textSecondary)),
      ],
    );
  }

  Widget _buildWeightEstimateCard() {
    final lastWeight = _profile!.weightHistory.isNotEmpty
        ? _profile!.weightHistory.last.weight
        : _profile!.initialWeight;
    final lastDate = _profile!.weightHistory.isNotEmpty
        ? DateFormat('dd/MM').format(_profile!.weightHistory.last.date)
        : DateFormat('dd/MM').format(_profile!.createdAt);
    return _card(
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: _primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.monitor_weight,
              color: _primaryDark,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _('estWeight'),
                  style: TextStyle(fontSize: 12, color: _textSecondary),
                ),
                const SizedBox(height: 2),
                Text(
                  "${_estimatedWeight.toStringAsFixed(1)} kg",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: _textPrimary,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _('lastUpdate'),
                style: TextStyle(fontSize: 10, color: _textSecondary),
              ),
              const SizedBox(height: 2),
              Text(
                "${lastWeight.toStringAsFixed(1)} kg",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: _primaryDark,
                ),
              ),
              Text(
                lastDate,
                style: TextStyle(fontSize: 10, color: Colors.grey[400]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLoading() => Scaffold(
    backgroundColor: _surface,
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 56,
            height: 56,
            child: CircularProgressIndicator(color: _primary, strokeWidth: 3),
          ),
          const SizedBox(height: 20),
          Text(
            _('loading'),
            style: TextStyle(color: _textSecondary, fontSize: 15),
          ),
        ],
      ),
    ),
  );

  Widget _buildError() => Scaffold(
    backgroundColor: _surface,
    appBar: AppBar(
      title: Text(_('stats')),
      backgroundColor: _primaryDark,
      foregroundColor: Colors.white,
    ),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: _warn),
            const SizedBox(height: 16),
            Text(
              _('error'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage,
              textAlign: TextAlign.center,
              style: TextStyle(color: _textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadData,
              icon: const Icon(Icons.refresh),
              label: Text(_('retry')),
              style: ElevatedButton.styleFrom(backgroundColor: _primary),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildNoProfile() => Scaffold(
    backgroundColor: _surface,
    appBar: AppBar(
      title: Text(_('stats')),
      backgroundColor: _primaryDark,
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: _primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.analytics_outlined, size: 50, color: _primary),
            ),
            const SizedBox(height: 24),
            Text(
              _('noProfile'),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: _textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _('noProfileDesc'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _textSecondary,
                fontSize: 15,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () async {
                final r = await Navigator.pushNamed(context, '/profile');
                if (r == true) _loadData();
              },
              icon: const Icon(Icons.person_add),
              label: Text(_('createProfile')),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildSliverAppBar() {
    final greeting = _getGreeting();
    return SliverAppBar(
      expandedHeight: 160,
      pinned: true,
      elevation: 0,
      backgroundColor: _primaryDark,
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh_rounded, color: Colors.white),
          onPressed: _loadData,
        ),
        const SizedBox(width: 8),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [_primaryDark, _primary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            _profile!.name.isNotEmpty
                                ? _profile!.name[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "$greeting, ${_profile!.name.split(' ')[0]} 👋",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              DateFormat(
                                'EEEE d MMMM yyyy',
                                'fr_FR',
                              ).format(DateTime.now()),
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.85),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopKPIs() => Row(
    children: [
      Expanded(
        child: _buildKpiTile(
          emoji: "🍽️",
          value: "$_todayScanCount",
          label: _('mealsToday'),
          color: _accent,
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: _buildKpiTile(
          emoji: "📅",
          value: "$_streak",
          label: _('streak'),
          color: _primary,
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: _buildKpiTile(
          emoji: "📊",
          value: "$_weeklyAverage",
          label: _('avgKcal'),
          color: const Color(0xFFFFB800),
        ),
      ),
    ],
  );

  Widget _buildKpiTile({
    required String emoji,
    required String value,
    required String label,
    required Color color,
  }) => Container(
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
    decoration: BoxDecoration(
      color: _cardBg,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: color.withOpacity(0.1),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 10, color: _textSecondary, height: 1.3),
        ),
      ],
    ),
  );

  Widget _buildCalorieCard() {
    final r = _dailyTarget - _todayCalories;
    return _card(
      child: Row(
        children: [
          SizedBox(
            width: 130,
            height: 130,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 120,
                  height: 120,
                  child: CircularProgressIndicator(
                    value: _calorieProgress,
                    strokeWidth: 11,
                    backgroundColor: Colors.grey[100],
                    valueColor: AlwaysStoppedAnimation<Color>(_calorieColor),
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "$_todayCalories",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: _textPrimary,
                      ),
                    ),
                    Text(
                      _('kcal'),
                      style: TextStyle(fontSize: 12, color: _textSecondary),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _('caloriesToday'),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: _textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                _buildCalorieLine(
                  _('target'),
                  "$_dailyTarget ${_('kcal')}",
                  Icons.flag_rounded,
                  Colors.grey[400]!,
                ),
                const SizedBox(height: 8),
                _buildCalorieLine(
                  r >= 0 ? _('remaining') : _('exceeded'),
                  "${r.abs()} ${_('kcal')}",
                  r >= 0 ? Icons.trending_down_rounded : Icons.warning_rounded,
                  r >= 0 ? _primary : _warn,
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: _calorieProgress,
                    backgroundColor: Colors.grey[100],
                    color: _calorieColor,
                    minHeight: 6,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "${(_calorieProgress * 100).toStringAsFixed(0)}% ${_('ofTarget')}",
                  style: TextStyle(fontSize: 11, color: _textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalorieLine(String l, String v, IconData i, Color c) => Row(
    children: [
      Icon(i, size: 15, color: c),
      const SizedBox(width: 6),
      Flexible(
        child: Text(
          "$l : $v",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
            color: _textPrimary,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );

  Widget _buildMacrosCard() {
    final p = _todayMacros['proteins'] ?? 0,
        c = _todayMacros['carbs'] ?? 0,
        f = _todayMacros['fats'] ?? 0;
    final t = p + c + f;
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardTitle(_('macros'), "🥗"),
          const SizedBox(height: 16),
          t == 0
              ? Center(
                  child: Text(
                    _('scanForMacros'),
                    style: TextStyle(color: _textSecondary, fontSize: 13),
                  ),
                )
              : Row(
                  children: [
                    _buildMacroCircle(
                      _('proteins'),
                      p,
                      t,
                      const Color(0xFF4FC3F7),
                    ),
                    const SizedBox(width: 12),
                    _buildMacroCircle(
                      _('carbs'),
                      c,
                      t,
                      const Color(0xFFFFB74D),
                    ),
                    const SizedBox(width: 12),
                    _buildMacroCircle(_('fats'), f, t, const Color(0xFFEF9A9A)),
                  ],
                ),
        ],
      ),
    );
  }

  Widget _buildMacroCircle(String l, double v, double t, Color c) {
    final pct = t > 0 ? (v / t * 100) : 0.0;
    return Expanded(
      child: Column(
        children: [
          SizedBox(
            width: 72,
            height: 72,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: t > 0 ? v / t : 0,
                  strokeWidth: 7,
                  backgroundColor: c.withOpacity(0.15),
                  valueColor: AlwaysStoppedAnimation<Color>(c),
                  strokeCap: StrokeCap.round,
                ),
                Text(
                  "${pct.toStringAsFixed(0)}%",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: _textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "${v.toStringAsFixed(1)}g",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: c,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 2),
          Text(l, style: TextStyle(fontSize: 11, color: _textSecondary)),
        ],
      ),
    );
  }

  Widget _buildWeeklyChart() {
    final days = _weeklyData.entries.toList();
    final today = DateTime.now();
    final todayKey =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final maxY = days.isEmpty
        ? 2000.0
        : (days.map((e) => e.value.toDouble()).reduce((a, b) => a > b ? a : b) *
                  1.25)
              .clamp(500.0, 5000.0);
    final List<String> dl = [];
    for (int i = 6; i >= 0; i--) {
      final d = today.subtract(Duration(days: i));
      switch (d.weekday) {
        case 1:
          dl.add('L');
          break;
        case 2:
          dl.add('M');
          break;
        case 3:
          dl.add('M');
          break;
        case 4:
          dl.add('J');
          break;
        case 5:
          dl.add('V');
          break;
        case 6:
          dl.add('S');
          break;
        case 7:
          dl.add('D');
          break;
      }
    }
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Row(
                  children: [
                    Text("📈", style: const TextStyle(fontSize: 18)),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        _('week'),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: _textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  "${_('avg')} $_weeklyAverage",
                  style: TextStyle(
                    color: _primaryDark,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 180,
            child: days.isEmpty
                ? Center(
                    child: Text(
                      _('noData'),
                      style: TextStyle(color: _textSecondary),
                    ),
                  )
                : BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: maxY,
                      minY: 0,
                      barTouchData: BarTouchData(
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipItem: (g, i, r, ri) => BarTooltipItem(
                            '${r.toY.round()} ${_("kcal")}',
                            const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (v, m) {
                              final idx = v.toInt();
                              if (idx < 0 || idx >= days.length)
                                return const SizedBox();
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  idx < dl.length ? dl[idx] : '',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: days[idx].key == todayKey
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    color: days[idx].key == todayKey
                                        ? _primaryDark
                                        : _textSecondary,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 36,
                            getTitlesWidget: (v, m) => v == 0
                                ? const SizedBox()
                                : Text(
                                    '${(v / 1000).toStringAsFixed(1)}k',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: _textSecondary,
                                    ),
                                  ),
                          ),
                        ),
                        topTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        getDrawingHorizontalLine: (v) =>
                            FlLine(color: Colors.grey[100]!, strokeWidth: 1),
                      ),
                      borderData: FlBorderData(show: false),
                      barGroups: days.asMap().entries.map((e) {
                        final isT = e.value.key == todayKey;
                        return BarChartGroupData(
                          x: e.key,
                          barRods: [
                            BarChartRodData(
                              toY: e.value.value.toDouble(),
                              width: 22,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(8),
                              ),
                              gradient: isT
                                  ? LinearGradient(
                                      colors: [_primaryDark, _primary],
                                      begin: Alignment.bottomCenter,
                                      end: Alignment.topCenter,
                                    )
                                  : LinearGradient(
                                      colors: [
                                        _primary.withOpacity(0.3),
                                        _primary.withOpacity(0.15),
                                      ],
                                      begin: Alignment.bottomCenter,
                                      end: Alignment.topCenter,
                                    ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildBMICard() {
    final bmi = _profile!.getBMI();
    final color = _getBMIColor(bmi);
    final isMale = _profile!.gender.toLowerCase() == 'male';

    // ✅ Seuils selon le genre
    final double uLimit = isMale ? 20 : 19;
    final double nLimit = isMale ? 25 : 24;
    final double oLimit = isMale ? 30 : 29;

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text("⚖️", style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Flexible(child: Text(_('bmi'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: _textPrimary))),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
                child: Text(_profile!.getBMICategoryLocalized(lang: _lang), style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 10)),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(bmi.toStringAsFixed(1), style: TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: color)),
              Padding(padding: const EdgeInsets.only(bottom: 8, left: 6), child: Text("kg/m²", style: TextStyle(color: _textSecondary, fontSize: 14))),
            ],
          ),
          const SizedBox(height: 14),
          // ✅ Barre divisée en 4 parties ÉGALES (25% chaque)
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 10,
              child: Row(
                children: [
                  Expanded(child: Container(color: const Color(0xFF64B5F6))),   // 🔵 Maigre
                  Expanded(child: Container(color: _primary)),                    // 🟢 Normal
                  Expanded(child: Container(color: const Color(0xFFFFB800))),    // 🟠 Surpoids
                  Expanded(child: Container(color: _warn)),                      // 🔴 Obèse
                ],
              ),
            ),
          ),
          // ✅ Flèche indiquant la position
          const SizedBox(height: 6),
          LayoutBuilder(
            builder: (context, constraints) {
              final position = (bmi / 40).clamp(0.0, 1.0) * constraints.maxWidth;
              return Stack(
                children: [
                  Container(height: 4, color: Colors.transparent),
                  Positioned(
                    left: position - 8,
                    child: Icon(Icons.arrow_drop_up, size: 20, color: color),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 4),
          // ✅ Labels adaptés au genre
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildBMILabel('Maigre\n<${uLimit.toStringAsFixed(0)}', const Color(0xFF64B5F6)),
              _buildBMILabel('Normal\n${uLimit.toStringAsFixed(0)}-${nLimit.toStringAsFixed(0)}', _primary),
              _buildBMILabel('Surpoids\n${nLimit.toStringAsFixed(0)}-${oLimit.toStringAsFixed(0)}', const Color(0xFFFFB800)),
              _buildBMILabel('Obèse\n>${oLimit.toStringAsFixed(0)}', _warn),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBMISegment(double f, Color c) => Expanded(
    flex: (f * 100).round(),
    child: Container(color: c),
  );
  Widget _buildBMILabel(String t, Color c) => Flexible(
    child: Text(
      t,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 9,
        color: c,
        fontWeight: FontWeight.w600,
        height: 1.3,
      ),
    ),
  );

  Widget _buildGoalProgressCard() {
    final progress = _profile!.getWeightProgress();
    final diff = _profile!.initialWeight - _profile!.targetWeight;
    final isLosing = diff > 0;
    final advisor = WeightAdvisor(_profile!);
    final weeks = advisor.getEstimatedWeeksToGoal();
    final cw = _profile!.weightHistory.isNotEmpty
        ? _profile!.weightHistory.last.weight
        : _profile!.initialWeight;
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardTitle(_('progress'), "🎯"),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Text(
                "${_profile!.initialWeight}kg",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                  fontSize: 13,
                ),
              ),
              Icon(Icons.arrow_forward, color: Colors.grey[300], size: 16),
              Text(
                "${cw.toStringAsFixed(1)}kg",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _primary,
                  fontSize: 16,
                ),
              ),
              Icon(Icons.arrow_forward, color: Colors.grey[300], size: 16),
              Text(
                "${_profile!.targetWeight}kg",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _accent,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.grey[100],
                    color: _primary,
                    minHeight: 8,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                "${(progress * 100).toStringAsFixed(0)}%",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _primaryDark,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _primary.withOpacity(0.06),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Text(
                  isLosing ? "📉" : "📈",
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    isLosing
                        ? "${_('loss')} ${diff.abs().toStringAsFixed(1)} kg (~$weeks ${_('weeks')})"
                        : "${_('gain')} ${diff.abs().toStringAsFixed(1)} kg (~$weeks ${_('weeks')})",
                    style: TextStyle(fontSize: 12, color: _textPrimary),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentMealsCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _cardTitle(_('recentMeals'), "🕐"),
        const SizedBox(height: 14),
        if (_recentMeals.isEmpty)
          Center(
            child: Text(
              _('noMeals'),
              style: TextStyle(color: _textSecondary, fontSize: 13),
            ),
          )
        else
          ..._recentMeals.map((m) => _buildMealRow(m)),
      ],
    ),
  );

  Widget _buildMealRow(Map<String, dynamic> m) {
    final cal = m['calories'] as int? ?? 0;
    final Color cc = cal > 500
        ? _warn
        : cal < 100
        ? const Color(0xFFFFB800)
        : _primary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: cc.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                _getFoodEmoji(m['food'] as String? ?? ''),
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              m['food'] as String? ?? _('unknown'),
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: _textPrimary,
                fontSize: 13,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: cc.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              "$cal ${_('kcal')}",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: cc,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoachCard() {
    final advisor = WeightAdvisor(_profile!);
    final advice = advisor.getPersonalizedAdvice().take(3).toList();
    final pd = advisor.checkProgress(_todayCalories);
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardTitle(_('coach'), "🤖"),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: (pd['color'] as Color).withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: (pd['color'] as Color).withOpacity(0.2),
              ),
            ),
            child: Text(
              pd['message'] as String,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: _textPrimary,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 16),
          ...advice.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    margin: const EdgeInsets.only(top: 1),
                    decoration: BoxDecoration(
                      color: _primary.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      size: 13,
                      color: _primaryDark,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      item,
                      style: TextStyle(
                        fontSize: 13,
                        color: _textPrimary,
                        height: 1.45,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: _cardBg,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: child,
  );
  Widget _cardTitle(String t, String e) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(e, style: const TextStyle(fontSize: 18)),
      const SizedBox(width: 8),
      Flexible(
        child: Text(
          t,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: _textPrimary,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );

  String _getGreeting() {
    final h = DateTime.now().hour;
    if (h < 12) return "Bonjour";
    if (h < 18) return "Bon après-midi";
    return "Bonsoir";
  }

  String _getFoodEmoji(String food) {
    final f = food.toLowerCase();
    if (f.contains('pizza')) return '🍕';
    if (f.contains('burger') || f.contains('sandwich')) return '🍔';
    if (f.contains('salade') || f.contains('légume')) return '🥗';
    if (f.contains('poulet') || f.contains('viande')) return '🍗';
    if (f.contains('poisson') || f.contains('thon')) return '🐟';
    if (f.contains('riz') || f.contains('pâtes')) return '🍚';
    if (f.contains('couscous')) return '🍲';
    if (f.contains('brik')) return '🥟';
    if (f.contains('ojja') || f.contains('œuf')) return '🍳';
    if (f.contains('chorba') || f.contains('soupe')) return '🍜';
    if (f.contains('fruit') || f.contains('pomme') || f.contains('orange'))
      return '🍎';
    if (f.contains('yaourt') || f.contains('lben') || f.contains('lait'))
      return '🥛';
    if (f.contains('pain')) return '🍞';
    if (f.contains('soda') || f.contains('coca')) return '🥤';
    if (f.contains('eau')) return '💧';
    return '🍽️';
  }
}
