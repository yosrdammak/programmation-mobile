// lib/features/water/water_page.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/water_intake.dart';
import '../../services/storage_service.dart';
import '../../services/notification_service.dart';
import '../../services/sound_service.dart';

class WaterPage extends StatefulWidget {
  const WaterPage({Key? key}) : super(key: key);

  @override
  _WaterPageState createState() => _WaterPageState();
}

class _WaterPageState extends State<WaterPage> {
  final StorageService _storage = StorageService();
  List<WaterIntake> _todayIntakes = [];
  bool _isLoading = true;
  String _lang = 'fr';

  final TextEditingController _customAmountController = TextEditingController();
  final FocusNode _customAmountFocus = FocusNode();

  Map<String, Map<String, String>> _t = {
    'title': {
      'fr': '💧 Hydratation',
      'en': '💧 Hydration',
      'ar': '💧 شرب الماء',
    },
    'remindersSet': {
      'fr': "✅ Rappels d'hydratation programmés",
      'en': '✅ Hydration reminders scheduled',
      'ar': '✅ تم جدولة تذكيرات الشرب',
    },
    'liters': {'fr': 'litres', 'en': 'liters', 'ar': 'لتر'},
    'of': {'fr': 'sur', 'en': 'of', 'ar': 'من'},
    'glasses': {'fr': 'verres', 'en': 'glasses', 'ar': 'أكواب'},
    'perGlass': {'fr': '250ml/verre', 'en': '250ml/glass', 'ar': '250مل/كوب'},
    'target': {'fr': 'Objectif', 'en': 'Target', 'ar': 'الهدف'},
    'lastUpdate': {
      'fr': 'Dernière màj',
      'en': 'Last update',
      'ar': 'آخر تحديث',
    },
    'customAmount': {
      'fr': 'Quantité personnalisée',
      'en': 'Custom amount',
      'ar': 'كمية مخصصة',
    },
    'amountHint': {
      'fr': 'Quantité en ml',
      'en': 'Amount in ml',
      'ar': 'الكمية بالمل',
    },
    'ml': {'fr': 'ml', 'en': 'ml', 'ar': 'مل'},
    'add': {'fr': 'Ajouter', 'en': 'Add', 'ar': 'إضافة'},
    'quickAdd': {
      'fr': 'Ajouter rapidement',
      'en': 'Quick add',
      'ar': 'إضافة سريعة',
    },
    'todayHistory': {
      'fr': "Historique aujourd'hui",
      'en': "Today's history",
      'ar': 'سجل اليوم',
    },
    'deleted': {
      'fr': '🗑️ Entrée supprimée',
      'en': '🗑️ Entry deleted',
      'ar': '🗑️ تم الحذف',
    },
    'added': {'fr': '✅ +', 'en': '✅ +', 'ar': '✅ +'},
    'total': {'fr': 'Total:', 'en': 'Total:', 'ar': 'المجموع:'},
    'invalidAmount': {
      'fr': '⚠️ Veuillez entrer une quantité valide (ml)',
      'en': '⚠️ Please enter a valid amount (ml)',
      'ar': '⚠️ يرجى إدخال كمية صالحة (مل)',
    },
    'maxAmount': {
      'fr': '⚠️ La quantité maximale est de 2000ml par entrée',
      'en': '⚠️ Maximum amount is 2000ml per entry',
      'ar': '⚠️ الحد الأقصى 2000مل لكل إدخال',
    },
    'goalReached': {
      'fr': '🎉 Objectif atteint !',
      'en': '🎉 Goal reached!',
      'ar': '🎉 تم تحقيق الهدف!',
    },
    'goalReachedBody': {
      'fr': 'Vous avez bu',
      'en': 'You drank',
      'ar': 'لقد شربت',
    },
    'today': {
      'fr': "aujourd'hui. Bravo !",
      'en': 'today. Well done!',
      'ar': 'اليوم. أحسنت!',
    },
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    _todayIntakes = await _storage.getTodayWaterIntakes();
    final settings = await _storage.getSettings();
    _lang = settings.language;
    setState(() => _isLoading = false);
  }

  String _(String k) => _t[k]?[_lang] ?? _t[k]?['fr'] ?? k;

  @override
  void dispose() {
    _customAmountController.dispose();
    _customAmountFocus.dispose();
    super.dispose();
  }

  Future<void> _addWater(int ml) async {
    HapticFeedback.lightImpact();
    SoundService.playWaterDrop();
    final intake = WaterIntake(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      amountMl: ml,
      timestamp: DateTime.now(),
    );
    await _storage.addWaterIntake(intake);
    await _load();
    final totalToday = WaterTracker.getTodayIntake(_todayIntakes);
    if (totalToday >= WaterTracker.dailyGoalMl) {
      SoundService.playAchievement();
      await NotificationService().showInstant(
        id: 99,
        title: _('goalReached'),
        body:
            '${_('goalReachedBody')} ${(totalToday / 1000).toStringAsFixed(1)}L ${_('today')}',
      );
    }
    if (mounted)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${_("added")}${ml}${_("ml")} ${_("total")} ${(totalToday / 1000).toStringAsFixed(1)}L',
          ),
          backgroundColor: Colors.blue[600],
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _addCustomWater() async {
    final amount = int.tryParse(_customAmountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_('invalidAmount')),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    if (amount > 2000) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_('maxAmount')), backgroundColor: Colors.orange),
      );
      return;
    }
    await _addWater(amount);
    _customAmountController.clear();
    _customAmountFocus.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final totalMl = WaterTracker.getTodayIntake(_todayIntakes);
    final progress = WaterTracker.getProgress(_todayIntakes);
    final glasses = WaterTracker.getGlassesCount(_todayIntakes);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(_('title')),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.blue[800],
        actions: [
          // ✅ Bouton reprogrammer les rappels (SEUL bouton)
          IconButton(
            icon: const Icon(Icons.timer),
            tooltip: 'Reprogrammer rappels',
            onPressed: () {
              NotificationService().scheduleWaterReminders(lang: _lang);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(_('remindersSet')),
                  backgroundColor: Colors.blue[600],
                ),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        color: Colors.blue[600],
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 180,
                          height: 180,
                          child: CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 16,
                            backgroundColor: Colors.blue.shade50,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              progress >= 1.0
                                  ? Colors.green
                                  : Colors.blue.shade400,
                            ),
                            strokeCap: StrokeCap.round,
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${(totalMl / 1000).toStringAsFixed(1)}',
                              style: TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                color: progress >= 1.0
                                    ? Colors.green[700]
                                    : Colors.blue[700],
                              ),
                            ),
                            Text(
                              _('liters'),
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_("of")} 2.0L',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[400],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildStat(
                          '🥛',
                          '$glasses ${_("glasses")}',
                          _('perGlass'),
                        ),
                        _buildStat(
                          '📊',
                          '${(progress * 100).toInt()}%',
                          _('target'),
                        ),
                        _buildStat(
                          '⏰',
                          '${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
                          _('lastUpdate'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.edit, size: 18, color: Colors.blue[600]),
                        const SizedBox(width: 8),
                        Text(
                          _('customAmount'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _customAmountController,
                            focusNode: _customAmountFocus,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              hintText: _('amountHint'),
                              suffixText: _('ml'),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: Colors.blue[400]!,
                                  width: 2,
                                ),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              filled: true,
                              fillColor: Colors.blue.shade50,
                            ),
                            onSubmitted: (_) => _addCustomWater(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton.icon(
                          onPressed: _addCustomWater,
                          icon: const Icon(Icons.add, size: 20),
                          label: Text(_('add')),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue[600],
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 14,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.water_drop,
                          size: 18,
                          color: Colors.blue[600],
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _('quickAdd'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _quickAddButton('🍵', '150ml', 150),
                        const SizedBox(width: 8),
                        _quickAddButton('🥛', '250ml', 250),
                        const SizedBox(width: 8),
                        _quickAddButton('🍶', '330ml', 330),
                        const SizedBox(width: 8),
                        _quickAddButton('🧴', '500ml', 500),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              if (_todayIntakes.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.history,
                            size: 18,
                            color: Colors.blue[600],
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _('todayHistory'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ..._todayIntakes.reversed
                          .take(10)
                          .map(
                            (w) => ListTile(
                              dense: true,
                              leading: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  Icons.water_drop,
                                  color: Colors.blue[400],
                                  size: 20,
                                ),
                              ),
                              title: Text(
                                '+${w.amountMl}${_("ml")}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              subtitle: Text(
                                '${w.timestamp.hour.toString().padLeft(2, '0')}:${w.timestamp.minute.toString().padLeft(2, '0')}',
                                style: TextStyle(
                                  color: Colors.grey[400],
                                  fontSize: 11,
                                ),
                              ),
                              trailing: IconButton(
                                icon: Icon(
                                  Icons.delete_outline,
                                  color: Colors.red[300],
                                  size: 20,
                                ),
                                onPressed: () async {
                                  final list = await _storage.getWaterIntakes();
                                  list.removeWhere((item) => item.id == w.id);
                                  await _storage.replaceAllWaterIntakes(list);
                                  await _load();
                                  if (mounted)
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(_('deleted')),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                },
                              ),
                            ),
                          ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _quickAddButton(String e, String l, int ml) => Expanded(
    child: GestureDetector(
      onTap: () => _addWater(ml),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.blue[50],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.blue[100]!),
        ),
        child: Column(
          children: [
            Text(e, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 4),
            Text(
              l,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.blue[700],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildStat(String e, String v, String s) => Flexible(
    child: Column(
      children: [
        Text(e, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 4),
        Text(
          v,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        Text(s, style: TextStyle(fontSize: 10, color: Colors.grey[500])),
      ],
    ),
  );
}
