// lib/features/meal_plan/meal_plan_page.dart
// ✅ Régénération avec variation garantie à chaque appel
// ✅ Système de coche pour suivre les repas consommés
// ✅ Traduit en 3 langues (FR/EN/AR)

import 'dart:math';
import 'package:flutter/material.dart';
import '../../models/meal_plan.dart';
import '../../services/storage_service.dart';
import '../../services/static_meal_plan_service.dart';
import '../../services/sound_service.dart';

class MealPlanPage extends StatefulWidget {
  const MealPlanPage({Key? key}) : super(key: key);

  @override
  _MealPlanPageState createState() => _MealPlanPageState();
}

class _MealPlanPageState extends State<MealPlanPage> {
  final StorageService _storage = StorageService();
  MealPlan? _plan;
  bool _isLoading = true;
  bool _isGenerating = false;
  int _selectedDay = 0;
  int _generationCount = 0;
  String _lang = 'fr';

  Set<String> _checkedMeals = {};

  // ✅ Noms des jours en 3 langues
  static const Map<String, List<String>> _dayNames = {
    'fr': ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'],
    'en': ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'],
    'ar': ['الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'],
  };

  // ✅ Textes en 3 langues
  Map<String, Map<String, String>> _t = {
    'title': {'fr': '🥗 Plan Nutritionnel', 'en': '🥗 Meal Plan', 'ar': '🥗 خطة غذائية'},
    'regenerate': {'fr': 'Régénérer le plan', 'en': 'Regenerate plan', 'ar': 'تجديد الخطة'},
    'noPlan': {'fr': 'Aucun plan nutritionnel', 'en': 'No meal plan', 'ar': 'لا توجد خطة غذائية'},
    'generateDesc': {'fr': 'Générez un plan personnalisé adapté\nà la cuisine tunisienne 🇹🇳', 'en': 'Generate a personalized plan adapted\nto Tunisian cuisine 🇹🇳', 'ar': 'قم بإنشاء خطة مخصصة\nللطبخ التونسي 🇹🇳'},
    'generating': {'fr': 'Génération en cours...', 'en': 'Generating...', 'ar': 'جاري الإنشاء...'},
    'generateBtn': {'fr': 'Générer mon plan 🇹🇳', 'en': 'Generate my plan 🇹🇳', 'ar': 'إنشاء خطتي 🇹🇳'},
    'meals': {'fr': 'repas', 'en': 'meals', 'ar': 'وجبات'},
    'calories': {'fr': 'kcal', 'en': 'kcal', 'ar': 'سعرة'},
    'target': {'fr': 'objectif', 'en': 'target', 'ar': 'الهدف'},
    'consumed': {'fr': 'kcal consommées', 'en': 'kcal consumed', 'ar': 'سعرة مستهلكة'},
    'tunisianBadge': {'fr': 'Plan adapté à la cuisine tunisienne', 'en': 'Plan adapted to Tunisian cuisine', 'ar': 'خطة مخصصة للطبخ التونسي'},
    'checkAll': {'fr': 'Tout cocher', 'en': 'Check all', 'ar': 'تحديد الكل'},
    'uncheckAll': {'fr': 'Tout décocher', 'en': 'Uncheck all', 'ar': 'إلغاء الكل'},
    'breakfast': {'fr': '🌅 Petit-déjeuner', 'en': '🌅 Breakfast', 'ar': '🌅 فطور الصباح'},
    'lunch': {'fr': '☀️ Déjeuner', 'en': '☀️ Lunch', 'ar': '☀️ الغداء'},
    'dinner': {'fr': '🌙 Dîner', 'en': '🌙 Dinner', 'ar': '🌙 العشاء'},
    'snack': {'fr': '🍎 Collation', 'en': '🍎 Snack', 'ar': '🍎 لمجة'},
    'newPlan': {'fr': 'Nouveau plan (repas différents)', 'en': 'New plan (different meals)', 'ar': 'خطة جديدة (وجبات مختلفة)'},
    'planRegenerated': {'fr': '✅ Plan régénéré avec de nouveaux repas !', 'en': '✅ Plan regenerated with new meals!', 'ar': '✅ تم تجديد الخطة بوجبات جديدة !'},
    'planGenerated': {'fr': '✅ Plan nutritionnel tunisien généré !', 'en': '✅ Tunisian meal plan generated!', 'ar': '✅ تم إنشاء خطة غذائية تونسية !'},
    'error': {'fr': '❌ Erreur: ', 'en': '❌ Error: ', 'ar': '❌ خطأ: '},
    'configProfile': {'fr': '⚠️ Configurez votre profil d\'abord', 'en': '⚠️ Configure your profile first', 'ar': '⚠️ أعد ضبط ملفك الشخصي أولاً'},
    'generatingShort': {'fr': 'Génération...', 'en': 'Generating...', 'ar': 'جاري...'},
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    _plan = await _storage.getMealPlan();
    _checkedMeals = await _storage.getCheckedMeals();
    final settings = await _storage.getSettings();
    setState(() {
      _lang = settings.language;
      _isLoading = false;
    });
  }

  String _(String key) => _t[key]?[_lang] ?? _t[key]?['fr'] ?? key;
  List<String> _dayLabels() => _dayNames[_lang] ?? _dayNames['fr']!;

  Future<void> _toggleMealCheck(String mealId) async {

    setState(() {
      if (_checkedMeals.contains(mealId)) { _checkedMeals.remove(mealId); }
      else { _checkedMeals.add(mealId); }
    });
    await _storage.saveCheckedMeals(_checkedMeals);
  }

  Future<void> _generatePlan({bool isRegenerate = false}) async {
    final profile = await _storage.getProfile();
    final healthProfile = await _storage.getHealthProfile();

    if (profile == null) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_('configProfile')), backgroundColor: Colors.orange));
      return;
    }

    setState(() => _isGenerating = true);

    try {
      _generationCount++;
      final seed = DateTime.now().millisecondsSinceEpoch + _generationCount * 1000 + Random().nextInt(9999);
      final plan = await StaticMealPlanService.generateMealPlan(profile: profile, healthProfile: healthProfile, seed: seed);
      await _storage.saveMealPlan(plan);
      _checkedMeals = {};
      await _storage.saveCheckedMeals(_checkedMeals);
      setState(() { _plan = plan; _selectedDay = 0; });
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isRegenerate ? _('planRegenerated') : _('planGenerated')), backgroundColor: Colors.green));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${_('error')}$e'), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  int _getCheckedCountForDay(int dayIndex) { int c = 0; for (final k in _checkedMeals) { if (k.startsWith('$dayIndex-')) c++; } return c; }
  int _getTotalMealsForDay(int dayIndex) { if (_plan == null) return 0; final d = _plan!.days[dayIndex]; return d.breakfast.length + d.lunch.length + d.dinner.length + d.snacks.length; }
  int _getConsumedCalories(int dayIndex) {
    if (_plan == null) return 0;
    final d = _plan!.days[dayIndex]; int c = 0;
    for (int i=0;i<d.breakfast.length;i++) if(_checkedMeals.contains('$dayIndex-breakfast-$i')) c+=d.breakfast[i].calories;
    for (int i=0;i<d.lunch.length;i++) if(_checkedMeals.contains('$dayIndex-lunch-$i')) c+=d.lunch[i].calories;
    for (int i=0;i<d.dinner.length;i++) if(_checkedMeals.contains('$dayIndex-dinner-$i')) c+=d.dinner[i].calories;
    for (int i=0;i<d.snacks.length;i++) if(_checkedMeals.contains('$dayIndex-snacks-$i')) c+=d.snacks[i].calories;
    return c;
  }
  double _getDayProgress(int dayIndex) { final t = _getTotalMealsForDay(dayIndex); return t == 0 ? 0 : _getCheckedCountForDay(dayIndex) / t; }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(
        title: Text(_('title')), centerTitle: true, elevation: 0,
        flexibleSpace: Container(decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.deepPurple.shade700, Colors.deepPurple.shade400], begin: Alignment.topLeft, end: Alignment.bottomRight))),
        actions: [
          if (_plan != null) IconButton(
            icon: _isGenerating ? const SizedBox(width:20,height:20,child:CircularProgressIndicator(strokeWidth:2,color:Colors.white)) : const Icon(Icons.refresh),
            tooltip: _('regenerate'), onPressed: _isGenerating ? null : () => _generatePlan(isRegenerate: true),
          ),
        ],
      ),
      body: _plan == null ? _buildEmptyState() : _buildPlanView(),
    );
  }

  Widget _buildEmptyState() {
    return Center(child: Padding(padding: const EdgeInsets.all(32), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.restaurant_menu, size: 80, color: Colors.grey.shade300),
      const SizedBox(height: 24),
      Text(_('noPlan'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      Text(_('generateDesc'), textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade600)),
      const SizedBox(height: 32),
      ElevatedButton.icon(
        onPressed: _isGenerating ? null : () => _generatePlan(),
        icon: _isGenerating ? const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2,color:Colors.white)) : const Icon(Icons.auto_awesome),
        label: Text(_isGenerating ? _('generating') : _('generateBtn')),
        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16), backgroundColor: Colors.deepPurple, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
      ),
    ])));
  }

  Widget _buildPlanView() {
    final dayChecked = _getCheckedCountForDay(_selectedDay);
    final dayTotal = _getTotalMealsForDay(_selectedDay);
    final consumedCal = _getConsumedCalories(_selectedDay);
    final progress = _getDayProgress(_selectedDay);
    final days = _dayLabels();

    return Column(children: [
      Container(
        decoration: BoxDecoration(color: Colors.deepPurple.shade50, border: Border(bottom: BorderSide(color: Colors.deepPurple.shade100))),
        child: Column(children: [
          SizedBox(height: 50, child: ListView.builder(
            scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), itemCount: _plan!.days.length,
            itemBuilder: (ctx, i) {
              final isSelected = i == _selectedDay; final dp = _getDayProgress(i);
              return GestureDetector(
                onTap: () => setState(() => _selectedDay = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200), margin: const EdgeInsets.only(right: 8), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(color: isSelected ? Colors.deepPurple : Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: isSelected ? Colors.deepPurple : Colors.grey.shade300)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    if (dp >= 1.0) const Padding(padding: EdgeInsets.only(right: 4), child: Icon(Icons.check_circle, size: 14, color: Colors.green)),
                    Text(i < days.length ? days[i] : _plan!.days[i].dayName, style: TextStyle(color: isSelected ? Colors.white : Colors.grey.shade700, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, fontSize: 13)),
                  ]),
                ),
              );
            },
          )),
          if (dayTotal > 0) Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 8), child: Row(children: [
            Text('$dayChecked/$dayTotal ${_("meals")}', style: TextStyle(fontSize: 11, color: Colors.deepPurple.shade600, fontWeight: FontWeight.w500)),
            const SizedBox(width: 8),
            Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(3), child: LinearProgressIndicator(value: progress, backgroundColor: Colors.deepPurple.shade100, color: progress >= 1.0 ? Colors.green : Colors.deepPurple, minHeight: 4))),
          ])),
        ]),
      ),
      Expanded(child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          padding: const EdgeInsets.all(12), decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.deepPurple.shade100, Colors.deepPurple.shade50], begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: BorderRadius.circular(12)),
          child: Column(children: [
            Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, runSpacing: 4, children: [
              const Icon(Icons.local_fire_department, color: Colors.orange, size: 20),
              Text('${_plan!.days[_selectedDay].totalCalories} ${_("calories")}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              if (_plan!.targetCalories != null) Text('/ ${_plan!.targetCalories} ${_("target")}', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
            ]),
            if (consumedCal > 0) Padding(padding: const EdgeInsets.only(top: 4), child: Text('✅ $consumedCal ${_("consumed")}', style: TextStyle(color: Colors.green.shade700, fontSize: 12, fontWeight: FontWeight.w600))),
          ]),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.red.shade200)),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Text('🇹🇳', style: TextStyle(fontSize: 16)), const SizedBox(width: 8),
            Flexible(child: Text(_('tunisianBadge'), style: const TextStyle(color: Color(0xFFB71C1C), fontSize: 12, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
          ]),
        ),
        if (dayTotal > 0) Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          TextButton.icon(
            onPressed: () {
              setState(() {
                final day = _plan!.days[_selectedDay];
                if (_getCheckedCountForDay(_selectedDay) == dayTotal) {
                  _checkedMeals.removeWhere((key) => key.startsWith('$_selectedDay-'));
                } else {
                  for (int i=0;i<day.breakfast.length;i++) _checkedMeals.add('$_selectedDay-breakfast-$i');
                  for (int i=0;i<day.lunch.length;i++) _checkedMeals.add('$_selectedDay-lunch-$i');
                  for (int i=0;i<day.dinner.length;i++) _checkedMeals.add('$_selectedDay-dinner-$i');
                  for (int i=0;i<day.snacks.length;i++) _checkedMeals.add('$_selectedDay-snacks-$i');
                }
              });
              _storage.saveCheckedMeals(_checkedMeals);
            },
            icon: Icon(dayChecked == dayTotal ? Icons.check_box : Icons.check_box_outline_blank, size: 18, color: Colors.deepPurple),
            label: Text(dayChecked == dayTotal ? _('uncheckAll') : _('checkAll'), style: TextStyle(fontSize: 12, color: Colors.deepPurple)),
          ),
        ])),
        const SizedBox(height: 8),
        _buildMealSection(_('breakfast'), _plan!.days[_selectedDay].breakfast, Colors.yellow.shade700, 'breakfast'),
        _buildMealSection(_('lunch'), _plan!.days[_selectedDay].lunch, Colors.orange, 'lunch'),
        _buildMealSection(_('dinner'), _plan!.days[_selectedDay].dinner, Colors.indigo, 'dinner'),
        if (_plan!.days[_selectedDay].snacks.isNotEmpty) _buildMealSection(_('snack'), _plan!.days[_selectedDay].snacks, Colors.green, 'snacks'),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: _isGenerating ? null : () => _generatePlan(isRegenerate: true),
          icon: _isGenerating ? const SizedBox(width:16,height:16,child:CircularProgressIndicator(strokeWidth:2)) : const Icon(Icons.shuffle_rounded),
          label: Text(_isGenerating ? _('generatingShort') : _('newPlan')),
          style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 48), side: const BorderSide(color: Colors.deepPurple), foregroundColor: Colors.deepPurple, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        ),
        const SizedBox(height: 24),
      ]))),
    ]);
  }

  Widget _buildMealSection(String title, List<MealItem> items, Color color, String sectionKey) {
    if (items.isEmpty) return const SizedBox();
    return Card(
      elevation: 3, margin: const EdgeInsets.only(bottom: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: color)), const Spacer(),
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(10)), child: Text('${_countCheckedInSection(sectionKey)}/${items.length}', style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600))),
        ]),
        const SizedBox(height: 12),
        ...items.asMap().entries.map((entry) {
          final index = entry.key; final item = entry.value;
          final mealId = '$_selectedDay-$sectionKey-$index'; final isChecked = _checkedMeals.contains(mealId);
          return Padding(padding: const EdgeInsets.only(bottom: 8), child: InkWell(
            onTap: () => _toggleMealCheck(mealId), borderRadius: BorderRadius.circular(12),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200), padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: isChecked ? color.withOpacity(0.08) : Colors.transparent, borderRadius: BorderRadius.circular(12), border: isChecked ? Border.all(color: color.withOpacity(0.3)) : Border.all(color: Colors.transparent)),
              child: Row(children: [
                GestureDetector(
                  onTap: () => _toggleMealCheck(mealId),
                  child: AnimatedContainer(duration: const Duration(milliseconds: 200), width: 24, height: 24, decoration: BoxDecoration(color: isChecked ? Colors.green : Colors.transparent, borderRadius: BorderRadius.circular(6), border: Border.all(color: isChecked ? Colors.green : Colors.grey.shade300, width: 2)), child: isChecked ? const Icon(Icons.check, size: 16, color: Colors.white) : null),
                ),
                const SizedBox(width: 12),
                Flexible(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(item.name, style: TextStyle(fontWeight: FontWeight.w500, decoration: isChecked ? TextDecoration.lineThrough : null, color: isChecked ? Colors.grey : null), overflow: TextOverflow.ellipsis, maxLines: 1),
                  if (item.portion != null) Text(item.portion!, style: TextStyle(fontSize: 12, color: isChecked ? Colors.grey.shade400 : Colors.grey.shade500, decoration: isChecked ? TextDecoration.lineThrough : null), overflow: TextOverflow.ellipsis),
                  if (item.proteins != null) Text('P: ${item.proteins?.toStringAsFixed(0)}g  G: ${item.carbs?.toStringAsFixed(0)}g  L: ${item.fats?.toStringAsFixed(0)}g', style: TextStyle(fontSize: 11, color: Colors.grey.shade400), overflow: TextOverflow.ellipsis),
                ])),
                const SizedBox(width: 8),
                Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: isChecked ? Colors.green.shade50 : color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)), child: Text('${item.calories} ${_("calories")}', style: TextStyle(fontWeight: FontWeight.bold, color: isChecked ? Colors.green.shade700 : color, fontSize: 13, decoration: isChecked ? TextDecoration.lineThrough : null))),
              ]),
            ),
          ));
        }),
      ])),
    );
  }

  int _countCheckedInSection(String sectionKey) { int c = 0; for (final k in _checkedMeals) { if (k.startsWith('$_selectedDay-$sectionKey-')) c++; } return c; }
}