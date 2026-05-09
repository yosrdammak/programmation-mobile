// lib/features/history/history_page.dart

import 'package:flutter/material.dart';
import '../../services/storage_service.dart';
import '../../services/sound_service.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({Key? key}) : super(key: key);

  @override
  _HistoryPageState createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final StorageService _storage = StorageService();
  List<Map<String, dynamic>> _localScans = [];
  bool _isLoading = true;
  String _lang = 'fr';

  final TextEditingController _editFoodController = TextEditingController();
  final TextEditingController _editCaloriesController = TextEditingController();

  // ✅ Cache pour les vérifications santé (évite de re-vérifier à chaque rebuild)
  final Map<String, bool> _healthCache = {};

  Map<String, Map<String, String>> _t = {
    'title': {'fr': 'Historique', 'en': 'History', 'ar': 'السجل'},
    'noScans': {'fr': 'Aucun scan pour le moment', 'en': 'No scans yet', 'ar': 'لا توجد فحوصات بعد'},
    'scanFirst': {'fr': 'Scannez votre premier aliment ! 📸', 'en': 'Scan your first food! 📸', 'ar': 'امسح طعامك الأول! 📸'},
    'swipeHint': {'fr': 'Glisser vers la gauche pour supprimer', 'en': 'Swipe left to delete', 'ar': 'اسحب لليسار للحذف'},
    'delete': {'fr': 'Supprimer', 'en': 'Delete', 'ar': 'حذف'},
    'deleteTitle': {'fr': '🗑️ Supprimer ?', 'en': '🗑️ Delete?', 'ar': '🗑️ حذف؟'},
    'deleteConfirm': {'fr': 'Supprimer', 'en': 'Delete', 'ar': 'حذف'},
    'cancel': {'fr': 'Annuler', 'en': 'Cancel', 'ar': 'إلغاء'},
    'deleted': {'fr': ' supprimé', 'en': ' deleted', 'ar': ' تم حذفه'},
    'undo': {'fr': 'Annuler', 'en': 'Undo', 'ar': 'تراجع'},
    'edit': {'fr': '✏️ Modifier', 'en': '✏️ Edit', 'ar': '✏️ تعديل'},
    'editTitle': {'fr': 'Modifier', 'en': 'Edit', 'ar': 'تعديل'},
    'food': {'fr': 'Aliment', 'en': 'Food', 'ar': 'طعام'},
    'calories': {'fr': 'Calories', 'en': 'Calories', 'ar': 'سعرات'},
    'save': {'fr': 'Enregistrer', 'en': 'Save', 'ar': 'حفظ'},
    'modified': {'fr': '✅ Entrée modifiée', 'en': '✅ Entry modified', 'ar': '✅ تم التعديل'},
    'today': {'fr': 'Aujourd\'hui', 'en': 'Today', 'ar': 'اليوم'},
    'yesterday': {'fr': 'Hier', 'en': 'Yesterday', 'ar': 'أمس'},
    'caloric': {'fr': '⚠️ Calorique', 'en': '⚠️ High cal', 'ar': '⚠️ عالي'},
    'light': {'fr': '🥗 Léger', 'en': '🥗 Light', 'ar': '🥗 خفيف'},
    'ok': {'fr': '✅ OK', 'en': '✅ OK', 'ar': '✅ جيد'},
    'dangerous': {'fr': '⚠️ Aliment à risque pour votre santé', 'en': '⚠️ Food risky for your health', 'ar': '⚠️ طعام خطر لصحتك'},
  };

  @override
  void initState() {
    super.initState();
    _loadLang();
    _loadLocalScans();
  }

  Future<void> _loadLang() async {
    try {
      final settings = await _storage.getSettings();
      if (mounted) setState(() => _lang = settings.language);
    } catch (e) { _lang = 'fr'; }
  }

  String _(String key) => _t[key]?[_lang] ?? _t[key]?['fr'] ?? key;

  @override
  void dispose() {
    _editFoodController.dispose();
    _editCaloriesController.dispose();
    super.dispose();
  }

  Future<void> _loadLocalScans() async {
    setState(() => _isLoading = true);
    try {
      final scans = await _storage.getScans();
      scans.sort((a, b) {
        final aDate = _parseDate(a['date'] ?? a['timestamp']);
        final bDate = _parseDate(b['date'] ?? b['timestamp']);
        return bDate.compareTo(aDate);
      });
      // ✅ Vider le cache pour re-vérifier
      _healthCache.clear();
      if (mounted) setState(() { _localScans = scans; _isLoading = false; });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  DateTime _parseDate(dynamic dateVal) {
    if (dateVal is String) return DateTime.tryParse(dateVal) ?? DateTime.now();
    if (dateVal is int) return DateTime.fromMillisecondsSinceEpoch(dateVal);
    return DateTime.now();
  }

  // ✅ Vérifier si un aliment est dangereux (avec cache)
  Future<bool> _isFoodDangerous(String foodName) async {
    if (_healthCache.containsKey(foodName)) return _healthCache[foodName]!;
    try {
      final healthProfile = await _storage.getHealthProfile();
      if (healthProfile == null) {
        _healthCache[foodName] = false;
        return false;
      }
      final allergies = healthProfile.allergies;
      final condition = healthProfile.condition;
      final name = foodName.toLowerCase();
      bool dangerous = false;
      for (var allergy in allergies) {
        if (_doesFoodContainAllergen(name, allergy)) { dangerous = true; break; }
      }
      if (!dangerous && condition == 'diabetes' && _isHighSugar(name)) dangerous = true;
      if (!dangerous && condition == 'hypertension' && _isHighSalt(name)) dangerous = true;
      _healthCache[foodName] = dangerous;
      return dangerous;
    } catch (e) {
      _healthCache[foodName] = false;
      return false;
    }
  }

  bool _doesFoodContainAllergen(String food, String allergy) {
    Map<String, List<String>> allergenFoods = {
      'Lactose': ['lait', 'fromage', 'beurre', 'yaourt', 'crème', 'lben', 'حليب', 'جبن', 'لبن', 'milk', 'cheese', 'butter', 'cream'],
      'Gluten': ['pain', 'pâtes', 'couscous', 'semoule', 'biscuit', 'gâteau', 'pizza', 'خبز', 'مقرونة', 'كسكسي', 'bread', 'pasta'],
      'Oeufs': ['oeuf', 'œuf', 'omelette', 'ojja', 'عجة', 'بيض', 'egg'],
      'Arachides': ['arachide', 'cacahuète', 'peanut', 'فول سوداني'],
      'Noix': ['noix', 'amande', 'noisette', 'pistache', 'مكسرات', 'لوز', 'nut', 'almond'],
      'Fruits de mer': ['crevette', 'calamar', 'poulpe', 'crabe', 'moule', 'قمرون', 'shrimp', 'seafood'],
      'Poisson': ['poisson', 'thon', 'saumon', 'sardine', 'حوت', 'سمك', 'fish', 'tuna', 'salmon'],
      'Soja': ['soja', 'tofu', 'soy', 'صويا'],
    };
    final foods = allergenFoods[allergy] ?? [];
    return foods.any((f) => food.contains(f));
  }

  bool _isHighSugar(String food) {
    final sugary = ['sucre', 'bonbon', 'gâteau', 'chocolat', 'miel', 'confiture', 'soda', 'coca', 'baklava', 'makroud', 'سكر', 'شوكولاطة', 'عسل'];
    return sugary.any((s) => food.contains(s));
  }

  bool _isHighSalt(String food) {
    final salty = ['sel', 'salé', 'merguez', 'harissa', 'frites', 'chips', 'olive', 'مرقاز', 'هريسة', 'ملح'];
    return salty.any((s) => food.contains(s));
  }

  Future<void> _deleteEntry(int index) async {
    final entry = _localScans[index];
    setState(() => _localScans.removeAt(index));
    await _storage.replaceAllScans(_localScans);
    if (mounted) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('🗑️ "${entry['food'] ?? 'Entrée'}" supprimé'),
          backgroundColor: Colors.red, duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          action: SnackBarAction(label: 'Annuler', textColor: Colors.yellow, onPressed: () async {
            setState(() => _localScans.insert(index, entry));
            await _storage.replaceAllScans(_localScans);
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            if (mounted) ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('✅ Restauré'), backgroundColor: Colors.green, duration: Duration(seconds: 1)),
            );
          }),
        ),
      );
    }
  }

  Future<void> _editEntry(int index) async {
    final entry = _localScans[index];
    _editFoodController.text = entry['food'] ?? '';
    _editCaloriesController.text = (entry['calories'] ?? '').toString();
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(_('edit')),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: _editFoodController, decoration: InputDecoration(labelText: _('food'), prefixIcon: const Icon(Icons.restaurant), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
          const SizedBox(height: 12),
          TextField(controller: _editCaloriesController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: _('calories'), suffixText: 'kcal', prefixIcon: const Icon(Icons.local_fire_department), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(_('cancel'))),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), style: ElevatedButton.styleFrom(backgroundColor: Colors.teal[300], shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))), child: Text(_('save'), style: const TextStyle(color: Colors.white))),
        ],
      ),
    );
    if (result == true && mounted) {
      final newFood = _editFoodController.text.trim();
      final newCal = int.tryParse(_editCaloriesController.text.trim()) ?? 0;
      if (newFood.isNotEmpty && newCal > 0) {
        setState(() { _localScans[index]['food'] = newFood; _localScans[index]['calories'] = newCal; });
        await _storage.replaceAllScans(_localScans);
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_('modified')), backgroundColor: Colors.teal[300]));
      }
    }
    _editFoodController.clear();
    _editCaloriesController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_('title')), centerTitle: true, elevation: 0,
        flexibleSpace: Container(decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.teal[300]!, Colors.teal[200]!], begin: Alignment.topLeft, end: Alignment.bottomRight))),
        actions: [IconButton(icon: const Icon(Icons.refresh, color: Colors.white), onPressed: _loadLocalScans)],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const Center(child: CircularProgressIndicator(color: Colors.teal));
    if (_localScans.isEmpty) {
      return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(width: 100, height: 100, decoration: BoxDecoration(color: Colors.teal.shade50, shape: BoxShape.circle), child: Icon(Icons.history, size: 50, color: Colors.teal[300])),
        const SizedBox(height: 16),
        Text(_('noScans'), style: TextStyle(fontSize: 18, color: Colors.grey[600], fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(_('scanFirst'), style: TextStyle(color: Colors.grey[500])),
      ]));
    }
    return Column(children: [
      Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), color: Colors.grey[50],
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.swipe_left, size: 16, color: Colors.grey[400]), const SizedBox(width: 6),
            Text(_('swipeHint'), style: TextStyle(fontSize: 11, color: Colors.grey[400])),
          ])),
      Expanded(child: RefreshIndicator(onRefresh: _loadLocalScans, color: Colors.teal,
        child: ListView.builder(padding: const EdgeInsets.all(16), itemCount: _localScans.length, itemBuilder: (context, index) {
          final doc = _localScans[index];
          final food = doc['food'] as String? ?? 'Aliment inconnu';
          final calories = (doc['calories'] as num?)?.toInt() ?? 0;
          final mealType = doc['mealType'] as String?;
          final date = _parseDate(doc['date'] ?? doc['timestamp']);
          return Dismissible(
            key: Key('${food}_${date.millisecondsSinceEpoch}_$index'),
            direction: DismissDirection.endToStart,
            background: Container(alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 20), margin: const EdgeInsets.only(bottom: 8), decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(12)),
                child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [const Icon(Icons.delete, color: Colors.white), const SizedBox(width: 8), Text(_('delete'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))])),
            confirmDismiss: (direction) async => await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), title: Text(_('deleteTitle')), content: Text('${_('deleteConfirm')} "$food" ?'), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(_('cancel'))), ElevatedButton(onPressed: () => Navigator.pop(ctx, true), style: ElevatedButton.styleFrom(backgroundColor: Colors.red), child: Text(_('deleteConfirm'), style: const TextStyle(color: Colors.white)))])),
            onDismissed: (_) => _deleteEntry(index),
            child: Card(margin: const EdgeInsets.only(bottom: 8), elevation: 1, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: CircleAvatar(backgroundColor: _getCalorieColor(calories).withOpacity(0.15), radius: 22, child: Text(_getFoodEmoji(food), style: const TextStyle(fontSize: 18))),
                // ✅ Titre avec badge ⚠️ si dangereux
                title: Row(children: [
                  Flexible(child: Text(food, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), overflow: TextOverflow.ellipsis)),
                  FutureBuilder<bool>(
                    future: _isFoodDangerous(food),
                    initialData: false,
                    builder: (context, snapshot) {
                      if (snapshot.data == true) {
                        return Container(
                          margin: const EdgeInsets.only(left: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                          decoration: BoxDecoration(color: Colors.red.shade100, borderRadius: BorderRadius.circular(4)),
                          child: const Tooltip(
                            message: 'Aliment à risque pour votre santé',
                            child: Text('⚠️', style: TextStyle(fontSize: 12)),
                          ),
                        );
                      }
                      return const SizedBox();
                    },
                  ),
                ]),
                subtitle: Text(_buildSubtitle(mealType, date), style: TextStyle(fontSize: 11, color: Colors.grey[500]), overflow: TextOverflow.ellipsis),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(icon: Icon(Icons.edit, color: Colors.blue[400], size: 18), onPressed: () => _editEntry(index), tooltip: _('editTitle'), padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 30, minHeight: 30)),
                  Text("$calories", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: _getCalorieColor(calories))),
                ]),
              ),
            ),
          );
        }),
      )),
    ]);
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now(); final diff = now.difference(date);
    if (diff.inDays == 0) return "${_('today')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}";
    if (diff.inDays == 1) return "${_('yesterday')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}";
    return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}";
  }

  String _buildSubtitle(String? mealType, DateTime date) {
    String text = "";
    if (mealType != null && mealType.isNotEmpty && mealType != 'Autre') text += "${_getMealTypeEmoji(mealType)} ";
    return text + _formatDate(date);
  }

  Color _getCalorieColor(int calories) {
    if (calories > 500) return Colors.red;
    if (calories < 100) return Colors.orange;
    return Colors.teal[300]!;
  }

  Color _getMealTypeColor(String type) {
    switch (type) {
      case 'Petit-déjeuner': return Colors.orange;
      case 'Déjeuner': return Colors.teal[300]!;
      case 'Dîner': return Colors.indigo;
      case 'Collation': return Colors.pink;
      default: return Colors.grey;
    }
  }

  String _getMealTypeEmoji(String type) {
    switch (type) {
      case 'Petit-déjeuner': return '🌅';
      case 'Déjeuner': return '☀️';
      case 'Dîner': return '🌙';
      case 'Collation': return '🍎';
      default: return '';
    }
  }

  String _getFoodEmoji(String food) {
    final f = food.toLowerCase();
    if (f.contains('pizza')) return '🍕';
    if (f.contains('burger')) return '🍔';
    if (f.contains('salade')||f.contains('légumes')||f.contains('legumes')) return '🥗';
    if (f.contains('poulet')) return '🍗';
    if (f.contains('poisson')||f.contains('thon')) return '🐟';
    if (f.contains('riz')||f.contains('pâtes')) return '🍚';
    if (f.contains('couscous')) return '🍲';
    if (f.contains('brik')) return '🥟';
    if (f.contains('ojja')||f.contains('œuf')) return '🍳';
    if (f.contains('chorba')||f.contains('soupe')) return '🍜';
    if (f.contains('fruit')||f.contains('pomme')||f.contains('orange')) return '🍎';
    if (f.contains('yaourt')||f.contains('lben')) return '🥛';
    if (f.contains('pain')) return '🍞';
    if (f.contains('soda')||f.contains('coca')) return '🥤';
    if (f.contains('eau')) return '💧';
    if (f.contains('viande')) return '🥩';
    if (f.contains('sandwich')) return '🥪';
    return '🍽️';
  }
}