// lib/features/profile/profile_page.dart

import 'package:flutter/material.dart';
import '../../models/user_profile.dart';
import '../../services/user_service.dart';
import '../../services/storage_service.dart';
import '../../services/sound_service.dart';

class ProfilePage extends StatefulWidget {
  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final UserService _userService = UserService();
  final StorageService _storage = StorageService();

  late TextEditingController _nameController;
  late TextEditingController _ageController;
  late TextEditingController _heightController;
  late TextEditingController _weightController;
  late TextEditingController _targetWeightController;

  String _selectedGender = "male";
  UserProfile? _profile;
  bool _isLoading = true;
  bool _isSaving = false;
  String _lang = 'fr';

  Map<String, Map<String, String>> _t = {
    'myProfile': {'fr': 'Mon Profil', 'en': 'My Profile', 'ar': 'ملفي الشخصي'},
    'createProfile': {'fr': 'Créer mon profil', 'en': 'Create my profile', 'ar': 'إنشاء ملفي'},
    'save': {'fr': 'Enregistrer', 'en': 'Save', 'ar': 'حفظ'},
    'fullName': {'fr': 'Nom complet', 'en': 'Full name', 'ar': 'الاسم الكامل'},
    'gender': {'fr': 'Genre', 'en': 'Gender', 'ar': 'الجنس'},
    'male': {'fr': 'Homme', 'en': 'Male', 'ar': 'ذكر'},
    'female': {'fr': 'Femme', 'en': 'Female', 'ar': 'أنثى'},
    'age': {'fr': 'Âge (ans)', 'en': 'Age (years)', 'ar': 'العمر (سنوات)'},
    'height': {'fr': 'Taille (cm)', 'en': 'Height (cm)', 'ar': 'الطول (سم)'},
    'currentWeight': {'fr': 'Poids actuel (kg)', 'en': 'Current weight (kg)', 'ar': 'الوزن الحالي (كغ)'},
    'targetWeight': {'fr': 'Poids objectif (kg)', 'en': 'Target weight (kg)', 'ar': 'الوزن المستهدف (كغ)'},
    'required': {'fr': 'Champ requis', 'en': 'Required field', 'ar': 'حقل مطلوب'},
    'update': {'fr': 'Mettre à jour', 'en': 'Update', 'ar': 'تحديث'},
    'createBtn': {'fr': 'Créer mon profil', 'en': 'Create my profile', 'ar': 'إنشاء ملفي الشخصي'},
    'saved': {'fr': '✅ Profil enregistré avec succès !', 'en': '✅ Profile saved successfully!', 'ar': '✅ تم حفظ الملف بنجاح!'},
    'loadError': {'fr': 'Erreur de chargement: ', 'en': 'Loading error: ', 'ar': 'خطأ في التحميل: '},
    'saveError': {'fr': '❌ Erreur: ', 'en': '❌ Error: ', 'ar': '❌ خطأ: '},
    'dataInfo': {'fr': 'Vos données sont sauvegardées en ligne et resteront disponibles même après fermeture de l\'application.', 'en': 'Your data is saved online and will remain available even after closing the application.', 'ar': 'بياناتك محفوظة على الإنترنت وستبقى متاحة حتى بعد إغلاق التطبيق.'},
  };

  // ✅ Couleurs PASTEL selon le genre
  Color get _genderColor {
    switch (_selectedGender) {
      case "male":   return const Color(0xFF90CAF9);  // 🔵 Bleu pastel (Blue 200)
      case "female": return const Color(0xFFF48FB1);  // 🩷 Rose pastel (Pink 200)
      default:       return const Color(0xFF90CAF9);  // 🔵 Bleu pastel par défaut
    }
  }

  Color get _genderLightColor {
    switch (_selectedGender) {
      case "male":   return const Color(0xFFE3F2FD);  // Bleu 50
      case "female": return const Color(0xFFFCE4EC);  // Pink 50
      default:       return const Color(0xFFE3F2FD);  // Bleu 50 par défaut
    }
  }

  Color get _genderDarkColor {
    switch (_selectedGender) {
      case "male":   return const Color(0xFF64B5F6);  // Bleu 300
      case "female": return const Color(0xFFF06292);  // Pink 300
      default:       return const Color(0xFF64B5F6);  // Bleu 300 par défaut
    }
  }

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _ageController = TextEditingController();
    _heightController = TextEditingController();
    _weightController = TextEditingController();
    _targetWeightController = TextEditingController();
    _loadProfile();
  }

  Future<void> _loadLang() async {
    try {
      final settings = await _storage.getSettings();
      if (mounted) setState(() => _lang = settings.language);
    } catch (e) { _lang = 'fr'; }
  }

  String _(String key) => _t[key]?[_lang] ?? _t[key]?['fr'] ?? key;

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);
    try {
      final profile = await _userService.getUserProfile();
      await _loadLang();
      setState(() {
        _profile = profile;
        if (profile != null) {
          _nameController.text = profile.name;
          _ageController.text = profile.age.toString();
          _heightController.text = profile.height.toString();
          _weightController.text = profile.initialWeight.toString();
          _targetWeightController.text = profile.targetWeight.toString();
          _selectedGender = profile.gender;
        }
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${_('loadError')}$e")));
    }
  }

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaving = true);
      try {
        final profile = UserProfile(
          name: _nameController.text, gender: _selectedGender,
          age: int.parse(_ageController.text), height: double.parse(_heightController.text),
          initialWeight: double.parse(_weightController.text), targetWeight: double.parse(_targetWeightController.text),
          createdAt: DateTime.now(), weightHistory: _profile?.weightHistory ?? [],
        );
        await _userService.saveUserProfile(profile);
        SoundService.playClick();
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_('saved')), backgroundColor: _genderDarkColor, duration: const Duration(seconds: 2)));
        Navigator.pop(context, true);
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${_('saveError')}$e"), backgroundColor: Colors.red));
      } finally {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(appBar: AppBar(title: Text(_('myProfile')), backgroundColor: _genderDarkColor), body: const Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_profile != null ? _('myProfile') : _('createProfile')), centerTitle: true, elevation: 0,
        flexibleSpace: Container(decoration: BoxDecoration(gradient: LinearGradient(colors: [_genderDarkColor, _genderColor], begin: Alignment.topLeft, end: Alignment.bottomRight))),
        actions: [
          TextButton(onPressed: _isSaving ? null : _saveProfile, child: Text(_('save'), style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold))),
        ],
      ),
      body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Center(child: Container(
          width: 100, height: 100,
          decoration: BoxDecoration(color: _genderLightColor, shape: BoxShape.circle, border: Border.all(color: _genderColor, width: 3)),
          child: Icon(_selectedGender == "male" ? Icons.face : Icons.face_3, size: 55, color: _genderDarkColor),
        )),
        const SizedBox(height: 24),

        TextFormField(
          controller: _nameController,
          decoration: InputDecoration(labelText: _('fullName'), prefixIcon: const Icon(Icons.person), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: Colors.grey[50]),
          validator: (value) => value!.isEmpty ? _('required') : null,
        ),
        const SizedBox(height: 16),

        // ✅ Seulement 2 options : Homme / Femme
        DropdownButtonFormField<String>(
          value: _selectedGender,
          decoration: InputDecoration(labelText: _('gender'), prefixIcon: const Icon(Icons.transgender), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: Colors.grey[50]),
          items: [
            DropdownMenuItem(value: "male", child: Row(children: [Icon(Icons.male, color: const Color(0xFF64B5F6), size: 22), const SizedBox(width: 8), Text(_('male'))])),
            DropdownMenuItem(value: "female", child: Row(children: [Icon(Icons.female, color: const Color(0xFFF06292), size: 22), const SizedBox(width: 8), Text(_('female'))])),
          ],
          onChanged: (value) => setState(() => _selectedGender = value!),
        ),
        const SizedBox(height: 16),

        TextFormField(controller: _ageController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: _('age'), prefixIcon: const Icon(Icons.cake), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: Colors.grey[50]), validator: (value) => value!.isEmpty ? _('required') : null),
        const SizedBox(height: 16),
        TextFormField(controller: _heightController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: _('height'), prefixIcon: const Icon(Icons.height), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: Colors.grey[50]), validator: (value) => value!.isEmpty ? _('required') : null),
        const SizedBox(height: 16),
        TextFormField(controller: _weightController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: _('currentWeight'), prefixIcon: const Icon(Icons.monitor_weight), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: Colors.grey[50]), validator: (value) => value!.isEmpty ? _('required') : null),
        const SizedBox(height: 16),
        TextFormField(controller: _targetWeightController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: _('targetWeight'), prefixIcon: const Icon(Icons.flag), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: Colors.grey[50]), validator: (value) => value!.isEmpty ? _('required') : null),
        const SizedBox(height: 24),

        ElevatedButton(
          onPressed: _isSaving ? null : _saveProfile,
          style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), backgroundColor: _genderDarkColor, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 2),
          child: _isSaving ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Text(_profile != null ? _('update') : _('createBtn'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 16),

        Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: _genderLightColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: _genderColor.withOpacity(0.5))), child: Row(children: [
          Icon(Icons.cloud_done, color: _genderDarkColor, size: 22), const SizedBox(width: 12),
          Expanded(child: Text(_('dataInfo'), style: TextStyle(fontSize: 12, color: _genderDarkColor.withOpacity(0.8)))),
        ])),
      ]))),
    );
  }

  @override
  void dispose() {
    _nameController.dispose(); _ageController.dispose(); _heightController.dispose();
    _weightController.dispose(); _targetWeightController.dispose();
    super.dispose();
  }
}