// lib/widgets/result_card.dart

import 'package:flutter/material.dart';
import '../core/utils.dart';
import '../services/storage_service.dart';

class ResultCard extends StatefulWidget {
  final int calories;
  final String advice;
  final String foodName;
  final Map<String, dynamic>? nutrition;
  final String? mealType;

  const ResultCard({
    Key? key,
    required this.calories,
    required this.advice,
    this.foodName = "",
    this.nutrition,
    this.mealType,
  }) : super(key: key);

  @override
  _ResultCardState createState() => _ResultCardState();
}

class _ResultCardState extends State<ResultCard> {
  String _lang = 'fr';

  @override
  void initState() {
    super.initState();
    _loadLang();
  }

  Future<void> _loadLang() async {
    try {
      final settings = await StorageService().getSettings();
      if (mounted) setState(() => _lang = settings.language);
    } catch (e) { _lang = 'fr'; }
  }

  // ✅ Textes en 3 langues
  static const Map<String, Map<String, String>> _t = {
    'nutritionalValues': {'fr': 'Valeurs nutritionnelles', 'en': 'Nutritional values', 'ar': 'قيم غذائية'},
    'proteins': {'fr': 'Protéines', 'en': 'Proteins', 'ar': 'بروتينات'},
    'carbs': {'fr': 'Glucides', 'en': 'Carbs', 'ar': 'كربوهيدرات'},
    'fats': {'fr': 'Lipides', 'en': 'Fats', 'ar': 'دهون'},
    'breakfast': {'fr': '🌅 Petit-déjeuner', 'en': '🌅 Breakfast', 'ar': '🌅 فطور'},
    'lunch': {'fr': '☀️ Déjeuner', 'en': '☀️ Lunch', 'ar': '☀️ غداء'},
    'dinner': {'fr': '🌙 Dîner', 'en': '🌙 Dinner', 'ar': '🌙 عشاء'},
    'snack': {'fr': '🍎 Collation', 'en': '🍎 Snack', 'ar': '🍎 لمجة'},
    'meal': {'fr': '🍽️ Repas', 'en': '🍽️ Meal', 'ar': '🍽️ وجبة'},
    'kcal': {'fr': 'kcal', 'en': 'kcal', 'ar': 'سعرة'},
  };

  String _(String k) => _t[k]?[_lang] ?? _t[k]?['fr'] ?? k;
  String _mealTypeEmoji(String type) {
    switch (type) {
      case 'Petit-déjeuner': return _('breakfast');
      case 'Déjeuner': return _('lunch');
      case 'Dîner': return _('dinner');
      case 'Collation': return _('snack');
      default: return _('meal');
    }
  }

  Color _getMealTypeColor(String type) {
    switch (type) {
      case 'Petit-déjeuner': return Colors.orange;
      case 'Déjeuner': return Colors.green;
      case 'Dîner': return Colors.indigo;
      case 'Collation': return Colors.pink;
      default: return Colors.grey;
    }
  }

  IconData _getAdviceIcon() {
    if (widget.advice.contains("Trop calorique") || widget.advice.contains("Too caloric") || widget.advice.contains("عالي")) return Icons.warning;
    if (widget.advice.contains("Très léger") || widget.advice.contains("Very light") || widget.advice.contains("خفيف")) return Icons.fitness_center;
    return Icons.check_circle;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16), elevation: 4, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          if (widget.mealType != null) ...[
            Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: _getMealTypeColor(widget.mealType!).withOpacity(0.15), borderRadius: BorderRadius.circular(8), border: Border.all(color: _getMealTypeColor(widget.mealType!).withOpacity(0.3))), child: Text(_mealTypeEmoji(widget.mealType!), style: const TextStyle(fontSize: 14))),
            const SizedBox(width: 8),
          ],
          if (widget.foodName.isNotEmpty) Expanded(child: Text(widget.foodName, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green[800]), overflow: TextOverflow.ellipsis)),
        ]),
        if (widget.foodName.isNotEmpty) const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          Text("${widget.calories}", style: TextStyle(fontSize: 56, fontWeight: FontWeight.bold, color: Utils.getCalorieColor(widget.calories))),
          Text(" ${_('kcal')}", style: TextStyle(fontSize: 24, color: Colors.grey[600])),
        ]),
        const SizedBox(height: 8),
        Center(child: Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), decoration: BoxDecoration(color: Utils.getCalorieColor(widget.calories).withOpacity(0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: Utils.getCalorieColor(widget.calories).withOpacity(0.3))), child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(_getAdviceIcon(), size: 18, color: Utils.getCalorieColor(widget.calories)), const SizedBox(width: 8),
          Flexible(child: Text(widget.advice, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Utils.getCalorieColor(widget.calories)))),
        ]))),
        if (widget.nutrition != null && widget.nutrition!.isNotEmpty) ...[
          const SizedBox(height: 20), const Divider(), const SizedBox(height: 12),
          Text(_('nutritionalValues'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(children: [
            _buildMacroItem(_('proteins'), "${widget.nutrition!['proteins'] ?? 0}g", Colors.blue),
            _buildMacroItem(_('carbs'), "${widget.nutrition!['carbs'] ?? 0}g", Colors.orange),
            _buildMacroItem(_('fats'), "${widget.nutrition!['fats'] ?? 0}g", Colors.red),
          ]),
        ],
      ])),
    );
  }

  Widget _buildMacroItem(String label, String value, Color color) {
    return Expanded(child: Column(children: [
      Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
      const SizedBox(height: 4),
      Flexible(child: Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600]), textAlign: TextAlign.center)),
    ]));
  }
}