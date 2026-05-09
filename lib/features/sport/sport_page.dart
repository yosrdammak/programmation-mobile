// lib/features/sport/sport_page.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/sport_activity.dart';
import '../../models/user_profile.dart';
import '../../services/storage_service.dart';
import '../../services/sound_service.dart';

class SportPage extends StatefulWidget {
  const SportPage({Key? key}) : super(key: key);

  @override
  _SportPageState createState() => _SportPageState();
}

class _SportPageState extends State<SportPage> {
  final StorageService _storage = StorageService();
  List<SportActivity> _todayActivities = [];
  UserProfile? _profile;
  bool _isLoading = true;
  String _lang = 'fr';

  Map<String, Map<String, String>> _t = {
    'title': {'fr': '🏋️ Activité physique', 'en': '🏋️ Physical activity', 'ar': '🏋️ نشاط رياضي'},
    'add': {'fr': 'Ajouter', 'en': 'Add', 'ar': 'إضافة'},
    'addActivity': {'fr': '🏋️ Ajouter une activité', 'en': '🏋️ Add an activity', 'ar': '🏋️ إضافة نشاط'},
    'activityType': {'fr': "Type d'activité", 'en': 'Activity type', 'ar': 'نوع النشاط'},
    'duration': {'fr': 'Durée (minutes)', 'en': 'Duration (minutes)', 'ar': 'المدة (دقائق)'},
    'min': {'fr': 'min', 'en': 'min', 'ar': 'دق'},
    'save': {'fr': 'Enregistrer', 'en': 'Save', 'ar': 'حفظ'},
    'calBurned': {'fr': 'kcal brûlées', 'en': 'kcal burned', 'ar': 'سعرة محروقة'},
    'activeMin': {'fr': 'minutes actives', 'en': 'active minutes', 'ar': 'دقائق نشاط'},
    'activities': {'fr': 'activités', 'en': 'activities', 'ar': 'أنشطة'},
    'noSport': {'fr': "Vous n'avez pas encore fait de sport aujourd'hui.", 'en': "You haven't done any sport today.", 'ar': 'لم تقم بأي رياضة اليوم.'},
    'todayActivities': {'fr': "Activités d'aujourd'hui", 'en': "Today's activities", 'ar': 'أنشطة اليوم'},
    'noActivity': {'fr': 'Aucune activité enregistrée', 'en': 'No activity recorded', 'ar': 'لا توجد أنشطة مسجلة'},
    'tapToAdd': {'fr': 'Appuyez sur "+" pour enregistrer votre sport', 'en': 'Tap "+" to record your sport', 'ar': 'اضغط "+" لتسجيل رياضتك'},
    'added': {'fr': '✅ Activité ajoutée : ~', 'en': '✅ Activity added: ~', 'ar': '✅ تمت الإضافة: ~'},
    'kcal': {'fr': 'kcal', 'en': 'kcal', 'ar': 'سعرة'},
    'delete': {'fr': 'Supprimer ?', 'en': 'Delete?', 'ar': 'حذف؟'},
    'deleteConfirm': {'fr': 'Supprimer ', 'en': 'Delete ', 'ar': 'حذف '},
    'cancel': {'fr': 'Annuler', 'en': 'Cancel', 'ar': 'إلغاء'},
    'deleteBtn': {'fr': 'Supprimer', 'en': 'Delete', 'ar': 'حذف'},
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    _todayActivities = await _storage.getTodaySportActivities();
    _profile = await _storage.getProfile();
    try { final s = await _storage.getSettings(); _lang = s.language; } catch (e) { _lang = 'fr'; }
    setState(() => _isLoading = false);
  }

  String _(String key) => _t[key]?[_lang] ?? _t[key]?['fr'] ?? key;

  int get _totalCaloriesBurned => _todayActivities.fold(0, (sum, a) => sum + (a.caloriesBurned ?? 0));
  int get _totalMinutes => _todayActivities.fold(0, (sum, a) => sum + a.durationMinutes);

  Future<void> _addActivity() async {
    String selectedType = 'walking';
    final durationCtrl = TextEditingController();

    await showModalBottomSheet(
      context: context, isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: EdgeInsets.only(left: 24, right: 24, top: 28, bottom: MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: StatefulBuilder(
          builder: (ctx, setModal) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(child: Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(3)))),
            const SizedBox(height: 20),
            Text(_('addActivity'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Text(_('activityType'), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey[700])),
            const SizedBox(height: 10),
            Wrap(spacing: 10, runSpacing: 10, children: SportActivity.typeLabels.entries.map((e) {
              final isSelected = selectedType == e.key;
              final label = e.value[_lang] ?? e.value['fr'] ?? e.key;
              final icon = SportActivity.typeIcons[e.key] ?? '⚡';
              return GestureDetector(
                onTap: () => setModal(() => selectedType = e.key),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.orange[50] : Colors.grey[50],
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: isSelected ? Colors.orange : Colors.grey[200]!, width: isSelected ? 2 : 1),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(icon, style: const TextStyle(fontSize: 18)),
                    const SizedBox(width: 6),
                    Text(label, style: TextStyle(fontSize: 13, color: isSelected ? Colors.orange[800] : Colors.grey[700], fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                  ]),
                ),
              );
            }).toList()),
            const SizedBox(height: 20),
            TextField(
              controller: durationCtrl, keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                labelText: _('duration'), suffixText: _('min'), suffixStyle: TextStyle(color: Colors.orange[700], fontWeight: FontWeight.bold),
                prefixIcon: Icon(Icons.timer, color: Colors.orange[400]),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.orange[400]!, width: 2)),
                filled: true, fillColor: Colors.orange[50],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                final duration = int.tryParse(durationCtrl.text) ?? 0;
                if (duration <= 0) return;
                final weight = _profile?.initialWeight ?? 70.0;
                final calories = SportActivity.calculateCaloriesBurned(activityType: selectedType, durationMinutes: duration, weightKg: weight);
                final activity = SportActivity(id: DateTime.now().millisecondsSinceEpoch.toString(), type: selectedType, durationMinutes: duration, caloriesBurned: calories, date: DateTime.now());
                await _storage.addSportActivity(activity);
                SoundService.playClick();
                HapticFeedback.mediumImpact();
                Navigator.pop(ctx);
                await _load();
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${_("added")}$calories ${_("kcal")}'), backgroundColor: Colors.green));
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 55), backgroundColor: Colors.orange[700],
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 3,
              ),
              child: Text(_('save'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 8),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(_('title')), centerTitle: true, elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.orange[700]!, Colors.orange[400]!], begin: Alignment.topLeft, end: Alignment.bottomRight))),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addActivity, icon: const Icon(Icons.add, color: Colors.white),
        label: Text(_('add'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.orange[700], elevation: 4,
      ),
      body: Column(children: [
        // ✅ Header dégradé
        Container(
          height: 180, // ✅ Était 200, réduit à 180
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.orange[700]!, Colors.orange[400]!],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0), // ✅ Réduit
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildHeaderStat('🔥', '$_totalCaloriesBurned', _('calBurned')),
                  _buildHeaderStat('⏱️', '$_totalMinutes', _('activeMin')),
                  _buildHeaderStat('🏅', '${_todayActivities.length}', _('activities')),
                ],
              ),
            ),
          ),
        ),

        // ✅ Contenu scrollable
        Expanded(
          child: _todayActivities.isEmpty
              ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(width: 100, height: 100, decoration: BoxDecoration(color: Colors.orange[50], shape: BoxShape.circle), child: Icon(Icons.directions_run, size: 50, color: Colors.orange[300])),
            const SizedBox(height: 20),
            Text(_('noActivity'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[600])),
            const SizedBox(height: 8),
            Text(_('tapToAdd'), textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: Colors.grey[400])),
          ]))
              : SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_('todayActivities'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              ..._todayActivities.reversed.map((a) => _buildActivityCard(a)),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _buildHeaderStat(String emoji, String value, String label) {
    return Flexible(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 24)),
            Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            Text(label, style: TextStyle(color: Colors.white70, fontSize: 9)),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityCard(SportActivity activity) {
    final calColor = (activity.caloriesBurned ?? 0) > 300 ? Colors.red : Colors.orange[700]!;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        minLeadingWidth: 0,  // ✅ ajouter
        minVerticalPadding: 0,  // ✅ ajouter
        leading: Container(width: 52, height: 52, decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.orange[400]!, Colors.orange[200]!]), borderRadius: BorderRadius.circular(14)), child: Center(child: Text(activity.typeIcon, style: const TextStyle(fontSize: 26)))),
        title: Text(activity.getTypeLabel(_lang), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        subtitle: Row(children: [
          Icon(Icons.timer, size: 14, color: Colors.grey[400]), const SizedBox(width: 4),
          Text('${activity.durationMinutes} ${_("min")}', style: TextStyle(color: Colors.grey[500], fontSize: 12)),
          const SizedBox(width: 12),
          Icon(Icons.access_time, size: 14, color: Colors.grey[400]), const SizedBox(width: 4),
          Text('${activity.date.hour}:${activity.date.minute.toString().padLeft(2, '0')}', style: TextStyle(color: Colors.grey[500], fontSize: 12)),
        ]),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),  // ✅ réduit
          decoration: BoxDecoration(
            color: calColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: FittedBox(  // ✅ Ajouter FittedBox
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('${activity.caloriesBurned ?? 0}', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: calColor)),
              Text(_('kcal'), style: TextStyle(fontSize: 9, color: calColor.withOpacity(0.7))),
            ]),
          ),
        ),
        onLongPress: () async {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Text(_('delete')),
              content: Text('${_("deleteConfirm")}${activity.getTypeLabel(_lang)} ?', overflow: TextOverflow.ellipsis, maxLines: 2),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(_('cancel'))),
                ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                  child: Text(_('deleteBtn'), style: const TextStyle(color: Colors.white)),
                ),
              ],
            ),
          );
          if (confirm == true) {
            await _storage.deleteSportActivity(activity.id);
            await _load();
          }
        },
      ),
    );
  }
}