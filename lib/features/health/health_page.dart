// lib/features/health/health_page.dart

import 'package:flutter/material.dart';
import '../../models/health_profile.dart';
import '../../services/storage_service.dart';
import '../../services/sound_service.dart';

class HealthPage extends StatefulWidget {
  const HealthPage({Key? key}) : super(key: key);

  @override
  _HealthPageState createState() => _HealthPageState();
}

class _HealthPageState extends State<HealthPage> {
  final StorageService _storage = StorageService();
  HealthProfile _profile = HealthProfile(condition: 'none');
  bool _isLoading = true;
  bool _isSaving = false;
  String _lang = 'fr';

  // ✅ Liste des conditions sélectionnées (multiple)
  List<String> _selectedConditions = [];

  Map<String, Map<String, String>> _texts = {
    'title': {'fr': '🏥 Profil Santé', 'en': '🏥 Health Profile', 'ar': '🏥 الملف الصحي'},
    'save': {'fr': 'Enregistrer', 'en': 'Save', 'ar': 'حفظ'},
    'info': {'fr': 'Ces informations permettent d\'adapter vos recommandations nutritionnelles à votre santé.', 'en': 'This information helps adapt your nutritional recommendations to your health.', 'ar': 'هذه المعلومات تساعد في تكييف توصياتك الغذائية مع صحتك.'},
    'healthStatus': {'fr': 'Votre état de santé (choix multiple)', 'en': 'Your health condition (multiple choice)', 'ar': 'حالتك الصحية (اختيار متعدد)'},
    'diabetesType': {'fr': 'Type de diabète', 'en': 'Diabetes type', 'ar': 'نوع السكري'},
    'type1': {'fr': '🩸 Diabète de type 1', 'en': '🩸 Type 1 Diabetes', 'ar': '🩸 السكري نوع 1'},
    'type2': {'fr': '🩸 Diabète de type 2', 'en': '🩸 Type 2 Diabetes', 'ar': '🩸 السكري نوع 2'},
    'pre': {'fr': '⚠️ Pré-diabète', 'en': '⚠️ Pre-diabetes', 'ar': '⚠️ ما قبل السكري'},
    'thyroidType': {'fr': 'Type de trouble thyroïdien', 'en': 'Thyroid disorder type', 'ar': 'نوع اضطراب الغدة الدرقية'},
    'hypo': {'fr': '🔽 Hypothyroïdie', 'en': '🔽 Hypothyroidism', 'ar': '🔽 قصور الغدة الدرقية'},
    'hyper': {'fr': '🔼 Hyperthyroïdie', 'en': '🔼 Hyperthyroidism', 'ar': '🔼 فرط نشاط الغدة الدرقية'},
    'recommendations': {'fr': 'Recommandations alimentaires', 'en': 'Dietary recommendations', 'ar': 'توصيات غذائية'},
    'allergies': {'fr': 'Allergies alimentaires', 'en': 'Food allergies', 'ar': 'حساسية الطعام'},
    'allergyList': {'fr': 'Gluten,Lactose,Noix,Arachides,Oeufs,Soja,Fruits de mer,Poisson', 'en': 'Gluten,Lactose,Nuts,Peanuts,Eggs,Soy,Seafood,Fish', 'ar': 'غلوتين,لاكتوز,مكسرات,فول سوداني,بيض,صويا,مأكولات بحرية,سمك'},
    'saveProfile': {'fr': 'Enregistrer le profil santé', 'en': 'Save health profile', 'ar': 'حفظ الملف الصحي'},
    'profileSaved': {'fr': '✅ Profil santé enregistré', 'en': '✅ Health profile saved', 'ar': '✅ تم حفظ الملف الصحي'},
  };

  // ✅ Conditions disponibles (sans 'none')
  static const List<Map<String, dynamic>> _allConditions = [
    {'value': 'diabetes', 'icon': '🩸', 'color': Colors.red},
    {'value': 'thyroid', 'icon': '🦋', 'color': Colors.purple},
    {'value': 'hypertension', 'icon': '💓', 'color': Colors.orange},
    {'value': 'lactose', 'icon': '🥛', 'color': Colors.blue},
    {'value': 'celiac', 'icon': '🌾', 'color': Colors.amber},
    {'value': 'gout', 'icon': '🦶', 'color': Colors.deepOrange},
    {'value': 'cholesterol', 'icon': '🫀', 'color': Colors.red},
    {'value': 'osteoporosis', 'icon': '🦴', 'color': Colors.grey},
    {'value': 'pregnancy', 'icon': '🤰', 'color': Colors.pink},
    {'value': 'athlete', 'icon': '🏋️', 'color': Colors.indigo},
  ];

  // ✅ Labels multilingues
  static Map<String, Map<String, String>> _conditionLabels = {
    'diabetes': {'fr': 'Diabète', 'en': 'Diabetes', 'ar': 'السكري'},
    'thyroid': {'fr': 'Thyroïde', 'en': 'Thyroid', 'ar': 'الغدة الدرقية'},
    'hypertension': {'fr': 'Hypertension', 'en': 'Hypertension', 'ar': 'ارتفاع ضغط الدم'},
    'lactose': {'fr': 'Intolérance au lactose', 'en': 'Lactose intolerant', 'ar': 'حساسية اللاكتوز'},
    'celiac': {'fr': 'Maladie cœliaque', 'en': 'Celiac disease', 'ar': 'الداء البطني'},
    'gout': {'fr': 'Goutte', 'en': 'Gout', 'ar': 'النقرس'},
    'cholesterol': {'fr': 'Cholestérol', 'en': 'Cholesterol', 'ar': 'الكولسترول'},
    'osteoporosis': {'fr': 'Ostéoporose', 'en': 'Osteoporosis', 'ar': 'هشاشة العظام'},
    'pregnancy': {'fr': 'Grossesse', 'en': 'Pregnancy', 'ar': 'حمل'},
    'athlete': {'fr': 'Sportif', 'en': 'Athlete', 'ar': 'رياضي'},
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final p = await _storage.getHealthProfile();
    final settings = await _storage.getSettings();
    setState(() {
      _profile = p ?? HealthProfile(condition: 'none');
      // ✅ Convertir la condition en liste (si plusieurs séparées par des virgules)
      if (_profile.condition != null && _profile.condition != 'none' && _profile.condition != 'other') {
        _selectedConditions = _profile.condition!.split(',');
      } else {
        _selectedConditions = [];
      }
      _lang = settings.language;
      _isLoading = false;
    });
  }

  String _t(String key) => _texts[key]?[_lang] ?? _texts[key]?['fr'] ?? key;
  String _getLabel(String condition) => _conditionLabels[condition]?[_lang] ?? condition;

  List<String> _tList(String key) {
    final text = _texts[key]?[_lang] ?? _texts[key]?['fr'] ?? '';
    if (text.isEmpty) return [];
    return text.split(',');
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    // ✅ Sauvegarder les conditions comme une chaîne séparée par des virgules
    _profile.condition = _selectedConditions.isEmpty ? 'none' : _selectedConditions.join(',');
    await _storage.saveHealthProfile(_profile);
    setState(() => _isSaving = false);
    if (mounted) {
      SoundService.playClick();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_t('profileSaved')), backgroundColor: Colors.green),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_t('title')), centerTitle: true, elevation: 0,
        flexibleSpace: Container(decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.teal[700]!, Colors.teal[400]!], begin: Alignment.topLeft, end: Alignment.bottomRight))),
        actions: [
          TextButton(onPressed: _isSaving ? null : _save, child: Text(_t('save'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
        ],
      ),
      body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // Info Banner
        Container(
          padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.teal[50], borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.teal[200]!)),
          child: Row(children: [
            Icon(Icons.info_outline, color: Colors.teal[700]), const SizedBox(width: 12),
            Expanded(child: Text(_t('info'), style: TextStyle(fontSize: 13, color: Colors.teal[700]))),
          ]),
        ),
        const SizedBox(height: 20),

        // ✅ Titre
        Text(_t('healthStatus'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),

        // ✅ Conditions multiples (FilterChip)
        Wrap(spacing: 8, runSpacing: 8, children: _allConditions.map((c) {
          final isSelected = _selectedConditions.contains(c['value']);
          return FilterChip(
            avatar: Text(c['icon'], style: const TextStyle(fontSize: 18)),
            label: Text(_getLabel(c['value']), style: TextStyle(fontSize: 13, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
            selected: isSelected,
            onSelected: (v) {
              setState(() {
                if (v) {
                  _selectedConditions.add(c['value']);
                } else {
                  _selectedConditions.remove(c['value']);
                }
              });
            },
            selectedColor: (c['color'] as Color).withOpacity(0.2),
            checkmarkColor: c['color'] as Color,
            backgroundColor: Colors.grey[100],
            side: BorderSide(color: isSelected ? (c['color'] as Color) : Colors.grey[300]!, width: isSelected ? 2 : 1),
          );
        }).toList()),

        // ✅ Afficher si aucune condition sélectionnée
        if (_selectedConditions.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text('✅ Aucune condition sélectionnée', style: TextStyle(color: Colors.grey[500], fontSize: 13)),
          ),

        const SizedBox(height: 20),

        // ✅ Sub-options diabetes (si sélectionné)
        if (_selectedConditions.contains('diabetes')) ...[
          Text(_t('diabetesType'), style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          _buildRadioGroup(value: _profile.diabetesType, options: {'type1': _t('type1'), 'type2': _t('type2'), 'pre': _t('pre')}, onChanged: (v) => setState(() => _profile.diabetesType = v!)),
          const SizedBox(height: 16),
        ],

        // ✅ Sub-options thyroid (si sélectionné)
        if (_selectedConditions.contains('thyroid')) ...[
          Text(_t('thyroidType'), style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          _buildRadioGroup(value: _profile.thyroidType, options: {'hypo': _t('hypo'), 'hyper': _t('hyper')}, onChanged: (v) => setState(() => _profile.thyroidType = v!)),
          const SizedBox(height: 16),
        ],

        // Dietary Restrictions
        if (_selectedConditions.isNotEmpty) ...[
          const SizedBox(height: 8),
          Card(elevation: 3, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Icon(Icons.restaurant_menu, color: Colors.teal[700]), const SizedBox(width: 8), Text(_t('recommendations'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))]),
            const SizedBox(height: 12),
            ..._profile.getDietaryRestrictions(lang: _lang).map((r) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(r, style: const TextStyle(fontSize: 13)))),
          ]))),
        ],

        const SizedBox(height: 24),

        // Allergies
        Card(elevation: 3, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(_t('allergies'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            Switch(value: _profile.hasAllergies, onChanged: (v) => setState(() => _profile.hasAllergies = v), activeColor: Colors.teal),
          ]),
          if (_profile.hasAllergies) ...[
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: _tList('allergyList').map((a) {
              final selected = _profile.allergies.contains(a.trim());
              return FilterChip(
                label: Text(a.trim()), selected: selected,
                onSelected: (v) {
                  setState(() {
                    if (v) { _profile.allergies = [..._profile.allergies, a.trim()]; }
                    else { _profile.allergies = _profile.allergies.where((x) => x != a.trim()).toList(); }
                  });
                },
                selectedColor: Colors.teal[100], checkmarkColor: Colors.teal[700],
              );
            }).toList()),
          ],
        ]))),

        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: _isSaving ? null : _save,
          style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), backgroundColor: Colors.teal[700], shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          child: _isSaving ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Text(_t('saveProfile'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 24),
      ])),
    );
  }

  Widget _buildRadioGroup({required String value, required Map<String, String> options, required ValueChanged<String?> onChanged}) {
    return Column(children: options.entries.map((e) => RadioListTile<String>(value: e.key, groupValue: value, onChanged: onChanged, title: Text(e.value), activeColor: Colors.teal, contentPadding: EdgeInsets.zero)).toList());
  }
}