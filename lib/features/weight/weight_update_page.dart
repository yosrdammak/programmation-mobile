// lib/features/weight/weight_update_page.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../models/user_profile.dart';
import '../../services/storage_service.dart';
import '../../services/sound_service.dart';

class WeightUpdatePage extends StatefulWidget {
  const WeightUpdatePage({Key? key}) : super(key: key);
  @override
  _WeightUpdatePageState createState() => _WeightUpdatePageState();
}

class _WeightUpdatePageState extends State<WeightUpdatePage> {
  final StorageService _storage = StorageService();
  final _weightCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  UserProfile? _profile;
  bool _isLoading = true;
  bool _isSaving = false;
  String _lang = 'fr';

  // ✅ Textes en 3 langues
  Map<String, Map<String, String>> _t = {
    'title': {
      'fr': '⚖️ Suivi du poids',
      'en': '⚖️ Weight tracking',
      'ar': '⚖️ متابعة الوزن',
    },
    'weight': {'fr': 'Poids', 'en': 'Weight', 'ar': 'وزن'},
    'configFirst': {
      'fr': "Configurez votre profil d'abord",
      'en': 'Configure your profile first',
      'ar': 'أعد ضبط ملفك أولاً',
    },
    'start': {'fr': 'Départ', 'en': 'Start', 'ar': 'البداية'},
    'current': {'fr': 'Actuel', 'en': 'Current', 'ar': 'الحالي'},
    'target': {'fr': 'Objectif', 'en': 'Target', 'ar': 'الهدف'},
    'kg': {'fr': 'kg', 'en': 'kg', 'ar': 'كغ'},
    'towardsGoal': {
      'fr': "% vers l'objectif",
      'en': '% towards goal',
      'ar': '% نحو الهدف',
    },
    'sinceStart': {
      'fr': 'depuis le début',
      'en': 'since start',
      'ar': 'منذ البداية',
    },
    'addMeasure': {
      'fr': '+ Ajouter une mesure',
      'en': '+ Add measurement',
      'ar': '+ إضافة قياس',
    },
    'currentWeight': {
      'fr': 'Poids actuel (kg)',
      'en': 'Current weight (kg)',
      'ar': 'الوزن الحالي (كغ)',
    },
    'note': {
      'fr': 'Note (optionnel)',
      'en': 'Note (optional)',
      'ar': 'ملاحظة (اختياري)',
    },
    'save': {'fr': 'Enregistrer', 'en': 'Save', 'ar': 'حفظ'},
    'saved': {
      'fr': 'Poids enregistré :',
      'en': 'Weight saved:',
      'ar': 'تم حفظ الوزن:',
    },
    'evolution': {
      'fr': '📈 Évolution du poids',
      'en': '📈 Weight evolution',
      'ar': '📈 تطور الوزن',
    },
    'realWeight': {
      'fr': 'Poids réel',
      'en': 'Real weight',
      'ar': 'الوزن الفعلي',
    },
    'targetLine': {'fr': 'Objectif', 'en': 'Target', 'ar': 'الهدف'},
    'history': {'fr': 'Historique', 'en': 'History', 'ar': 'السجل'},
    'entries': {'fr': 'entrée(s)', 'en': 'entries', 'ar': 'إدخالات'},
    'edit': {
      'fr': '✏️ Modifier l\'entrée',
      'en': '✏️ Edit entry',
      'ar': '✏️ تعديل الإدخال',
    },
    'editTitle': {'fr': 'Modifier', 'en': 'Edit', 'ar': 'تعديل'},
    'delete': {'fr': 'Supprimer', 'en': 'Delete', 'ar': 'حذف'},
    'deleteTitle': {
      'fr': '🗑️ Supprimer ?',
      'en': '🗑️ Delete?',
      'ar': '🗑️ حذف؟',
    },
    'deleteConfirm': {
      'fr': "Supprimer l'entrée du",
      'en': 'Delete entry from',
      'ar': 'حذف إدخال',
    },
    'irreversible': {
      'fr': 'Cette action est irréversible.',
      'en': 'This action is irreversible.',
      'ar': 'هذا الإجراء لا رجعة فيه.',
    },
    'cancel': {'fr': 'Annuler', 'en': 'Cancel', 'ar': 'إلغاء'},
    'modified': {
      'fr': '✅ Entrée modifiée avec succès',
      'en': '✅ Entry modified successfully',
      'ar': '✅ تم تعديل الإدخال بنجاح',
    },
    'deleted': {
      'fr': '🗑️ Entrée supprimée',
      'en': '🗑️ Entry deleted',
      'ar': '🗑️ تم حذف الإدخال',
    },
    'deleteAll': {
      'fr': '⚠️ Tout supprimer ?',
      'en': '⚠️ Delete all?',
      'ar': '⚠️ حذف الكل؟',
    },
    'deleteAllConfirm': {
      'fr': "Voulez-vous vraiment supprimer TOUT l'historique de poids ?",
      'en': 'Do you really want to delete ALL weight history?',
      'ar': 'هل تريد حقاً حذف كل سجل الوزن؟',
    },
    'deleteAllBtn': {
      'fr': 'Tout supprimer',
      'en': 'Delete all',
      'ar': 'حذف الكل',
    },
    'allDeleted': {
      'fr': "🗑️ Tout l'historique a été supprimé",
      'en': '🗑️ All history has been deleted',
      'ar': '🗑️ تم حذف كل السجل',
    },
    'date': {'fr': 'Date :', 'en': 'Date:', 'ar': 'التاريخ:'},
    'weightLabel': {
      'fr': 'Poids (kg)',
      'en': 'Weight (kg)',
      'ar': 'الوزن (كغ)',
    },
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    _profile = await _storage.getProfile();
    final settings = await _storage.getSettings();
    _lang = settings.language;
    setState(() => _isLoading = false);
  }

  String _(String k) => _t[k]?[_lang] ?? _t[k]?['fr'] ?? k;

  @override
  void dispose() {
    _weightCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveWeight() async {
    final weight = double.tryParse(_weightCtrl.text);
    if (weight == null || weight <= 0 || _profile == null) return;
    setState(() => _isSaving = true);
    HapticFeedback.mediumImpact();
    final record = WeightRecord(
      date: DateTime.now(),
      weight: weight,
      note: _noteCtrl.text.isNotEmpty ? _noteCtrl.text : null,
    );
    _profile!.weightHistory.add(record);
    await _storage.saveProfile(_profile!);
    _weightCtrl.clear();
    _noteCtrl.clear();
    setState(() => _isSaving = false);
    if (mounted) {
      final diff = weight - _profile!.initialWeight;
      final emoji = diff < 0
          ? '📉'
          : diff > 0
          ? '📈'
          : '➡️';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '$emoji ${_("saved")} ${weight}${_("kg")} (${diff >= 0 ? '+' : ''}${diff.toStringAsFixed(1)}${_("kg")})',
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _editWeightEntry(int index) async {
    final record = _profile!.weightHistory[index];
    final ew = TextEditingController(text: record.weight.toString());
    final en = TextEditingController(text: record.note ?? '');
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_('edit')),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: ew,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: _('weightLabel'),
                suffixText: _('kg'),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: en,
              decoration: InputDecoration(
                labelText: _('note'),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${_("date")} ${DateFormat('dd/MM/yyyy').format(record.date)}',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(_('cancel')),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(ctx, {'weight': ew.text, 'note': en.text}),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(_('save')),
          ),
        ],
      ),
    );
    if (result != null && mounted) {
      final nw = double.tryParse(result['weight'] ?? '');
      if (nw != null && nw > 0) {
        setState(() {
          _profile!.weightHistory[index].weight = nw;
          _profile!.weightHistory[index].note =
              result['note']?.isNotEmpty == true ? result['note'] : null;
        });
        await _storage.saveProfile(_profile!);
        if (mounted)
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_('modified')),
              backgroundColor: Colors.green,
            ),
          );
      }
    }
  }

  Future<void> _deleteWeightEntry(int index) async {
    final record = _profile!.weightHistory[index];
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_('deleteTitle')),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Text(
          "${_("deleteConfirm")} ${DateFormat('dd/MM/yyyy').format(record.date)} (${record.weight}${_("kg")}) ?\n\n${_("irreversible")}",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(_('cancel')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text(
              _('delete'),
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      HapticFeedback.heavyImpact();
      setState(() => _profile!.weightHistory.removeAt(index));
      await _storage.saveProfile(_profile!);
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_('deleted')), backgroundColor: Colors.red),
        );
    }
  }

  List<FlSpot> get _chartSpots {
    if (_profile == null) return [];
    final h = [
      WeightRecord(date: _profile!.createdAt, weight: _profile!.initialWeight),
      ..._profile!.weightHistory,
    ];
    return h
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), e.value.weight))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_profile == null)
      return Scaffold(
        appBar: AppBar(title: Text(_('weight'))),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.monitor_weight, size: 80, color: Colors.grey[300]),
              const SizedBox(height: 16),
              Text(_('configFirst'), style: const TextStyle(fontSize: 16)),
            ],
          ),
        ),
      );

    final lw = _profile!.weightHistory.isNotEmpty
        ? _profile!.weightHistory.last.weight
        : _profile!.initialWeight;
    final diff = lw - _profile!.initialWeight;
    final progress = _profile!.getWeightProgress();

    return Scaffold(
      appBar: AppBar(
        title: Text(_('title')),
        centerTitle: true,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.indigo[700]!, Colors.indigo[400]!],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceEvenly,
                      runSpacing: 12,
                      spacing: 8,
                      children: [
                        _statItem(
                          _('start'),
                          '${_profile!.initialWeight}${_("kg")}',
                          Colors.grey,
                        ),
                        _statItem(
                          _('current'),
                          '${lw.toStringAsFixed(1)}${_("kg")}',
                          Colors.indigo,
                          large: true,
                        ),
                        _statItem(
                          _('target'),
                          '${_profile!.targetWeight}${_("kg")}',
                          Colors.green,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Colors.grey[200],
                      color: Colors.indigo,
                      minHeight: 8,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${(progress * 100).toStringAsFixed(0)}% ${_("towardsGoal")}  •  ${diff >= 0 ? '+' : ''}${diff.toStringAsFixed(1)}${_("kg")} ${_("sinceStart")}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _('addMeasure'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _weightCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: _('currentWeight'),
                        prefixIcon: const Icon(Icons.monitor_weight),
                        suffixText: _('kg'),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.grey[50],
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _noteCtrl,
                      decoration: InputDecoration(
                        labelText: _('note'),
                        prefixIcon: const Icon(Icons.note_alt),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.grey[50],
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _isSaving ? null : _saveWeight,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.save),
                      label: Text(_('save')),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                        backgroundColor: Colors.indigo[700],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_profile!.weightHistory.isNotEmpty) ...[
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _('evolution'),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 200,
                        child: LineChart(
                          LineChartData(
                            gridData: FlGridData(
                              show: true,
                              getDrawingHorizontalLine: (v) => FlLine(
                                color: Colors.grey[200]!,
                                strokeWidth: 1,
                              ),
                              getDrawingVerticalLine: (v) => FlLine(
                                color: Colors.grey[200]!,
                                strokeWidth: 1,
                              ),
                            ),
                            titlesData: FlTitlesData(
                              show: true,
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (v, m) => Text(
                                    v.toStringAsFixed(0),
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                  reservedSize: 36,
                                ),
                              ),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              topTitles: AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              rightTitles: AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                            ),
                            borderData: FlBorderData(show: false),
                            lineBarsData: [
                              LineChartBarData(
                                spots: _chartSpots,
                                isCurved: true,
                                color: Colors.indigo,
                                barWidth: 3,
                                dotData: const FlDotData(show: true),
                                belowBarData: BarAreaData(
                                  show: true,
                                  color: Colors.indigo.withOpacity(0.1),
                                ),
                              ),
                              LineChartBarData(
                                spots: [
                                  FlSpot(0, _profile!.targetWeight),
                                  FlSpot(
                                    _chartSpots.length.toDouble() - 1,
                                    _profile!.targetWeight,
                                  ),
                                ],
                                isCurved: false,
                                color: Colors.green.withOpacity(0.5),
                                barWidth: 2,
                                dashArray: [5, 5],
                                dotData: const FlDotData(show: false),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 20,
                        children: [
                          _legendItem(Colors.indigo, _('realWeight')),
                          _legendItem(
                            Colors.green.withOpacity(0.5),
                            _('targetLine'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (_profile!.weightHistory.isNotEmpty)
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _('history'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${_profile!.weightHistory.length} ${_("entries")}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...(_profile!.weightHistory.reversed
                          .take(10)
                          .toList()
                          .asMap()
                          .entries
                          .map((entry) {
                            final oi =
                                _profile!.weightHistory.length - 1 - entry.key;
                            final r = entry.value;
                            return Dismissible(
                              key: Key(
                                'w_${oi}_${r.date.millisecondsSinceEpoch}',
                              ),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.delete,
                                  color: Colors.white,
                                ),
                              ),
                              confirmDismiss: (d) async => await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: Text(_('deleteTitle')),
                                  content: Text(
                                    "${_("deleteConfirm")} ${DateFormat('dd/MM/yyyy').format(r.date)} (${r.weight}${_("kg")}) ?",
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(ctx, false),
                                      child: Text(_('cancel')),
                                    ),
                                    ElevatedButton(
                                      onPressed: () => Navigator.pop(ctx, true),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red,
                                      ),
                                      child: Text(
                                        _('delete'),
                                        style: const TextStyle(
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              onDismissed: (_) => _deleteWeightEntry(oi),
                              child: Card(
                                elevation: 1,
                                margin: const EdgeInsets.only(bottom: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ListTile(
                                  dense: true,
                                  leading: Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: Colors.indigo[50],
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      Icons.monitor_weight,
                                      size: 20,
                                      color: Colors.indigo[400],
                                    ),
                                  ),
                                  title: Text(
                                    '${r.weight.toStringAsFixed(1)} ${_("kg")}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (r.note != null && r.note!.isNotEmpty)
                                        Text(
                                          r.note!,
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      Text(
                                        DateFormat(
                                          'dd/MM/yyyy à HH:mm',
                                        ).format(r.date),
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey[400],
                                        ),
                                      ),
                                    ],
                                  ),
                                  trailing: PopupMenuButton<String>(
                                    icon: Icon(
                                      Icons.more_vert,
                                      color: Colors.grey[500],
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    onSelected: (v) {
                                      if (v == 'edit')
                                        _editWeightEntry(oi);
                                      else if (v == 'delete')
                                        _deleteWeightEntry(oi);
                                    },
                                    itemBuilder: (ctx) => [
                                      PopupMenuItem(
                                        value: 'edit',
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.edit,
                                              color: Colors.indigo,
                                              size: 20,
                                            ),
                                            const SizedBox(width: 12),
                                            Text(_('editTitle')),
                                          ],
                                        ),
                                      ),
                                      PopupMenuItem(
                                        value: 'delete',
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.delete,
                                              color: Colors.red,
                                              size: 20,
                                            ),
                                            const SizedBox(width: 12),
                                            Text(_('delete')),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          })),
                      if (_profile!.weightHistory.length > 1)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: TextButton.icon(
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: Text(_('deleteAll')),
                                  content: Text(_('deleteAllConfirm')),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(ctx, false),
                                      child: Text(_('cancel')),
                                    ),
                                    ElevatedButton(
                                      onPressed: () => Navigator.pop(ctx, true),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red,
                                      ),
                                      child: Text(
                                        _('deleteAllBtn'),
                                        style: const TextStyle(
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                              if (confirm == true && mounted) {
                                HapticFeedback.heavyImpact();
                                setState(() => _profile!.weightHistory.clear());
                                await _storage.saveProfile(_profile!);
                                if (mounted)
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(_('allDeleted')),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                              }
                            },
                            icon: const Icon(
                              Icons.delete_sweep,
                              color: Colors.red,
                              size: 18,
                            ),
                            label: Text(
                              _('deleteAllBtn'),
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _statItem(String l, String v, Color c, {bool large = false}) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Flexible(
        child: Text(
          v,
          style: TextStyle(
            fontSize: large ? 26 : 18,
            fontWeight: FontWeight.bold,
            color: c,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ),
      const SizedBox(height: 4),
      Text(l, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
    ],
  );
  Widget _legendItem(Color c, String l) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 20,
        height: 3,
        decoration: BoxDecoration(
          color: c,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
      const SizedBox(width: 6),
      Flexible(
        child: Text(
          l,
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );
}
