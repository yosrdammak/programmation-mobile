// lib/features/scanner/scanner_page.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import '../../services/storage_service.dart';
import '../../services/mlkit_service.dart';
import '../../services/barcode_service.dart';
import '../../services/text_recognition_service.dart';
import '../../services/firebase_service.dart';
import '../../services/sound_service.dart';
import 'calorie_estimator.dart';
import 'product_database.dart';
import 'nutrition_parser.dart';
import '../../widgets/result_card.dart';
import '../../core/utils.dart';

enum ScanMode { image, barcode, text }

enum MealType { breakfast, lunch, dinner, snack, other }

class ScannerPage extends StatefulWidget {
  const ScannerPage({Key? key}) : super(key: key);
  @override
  _ScannerPageState createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  File? _image;
  int _calories = 0;
  String _foodName = "";
  ScanMode _mode = ScanMode.image;
  bool _isLoading = false;
  bool _hasScanned = false;
  Map<String, dynamic>? _nutritionInfo;
  List<String> _detectedLabels = [];
  String? _barcodeResult;
  MealType _selectedMealType = MealType.other;
  int _todayTotalCalories = 0;
  String _lang = 'fr';

  final ImagePicker _picker = ImagePicker();
  final MLKitService _mlkit = MLKitService();
  final BarcodeService _barcodeService = BarcodeService();
  final TextRecognitionService _textService = TextRecognitionService();
  final FirebaseService _firebaseService = FirebaseService();

  final TextEditingController _foodNameController = TextEditingController();
  final TextEditingController _ingredientsController = TextEditingController();
  final TextEditingController _caloriesController = TextEditingController();
  bool _showIngredientsField = false;
  List<String> _foodSuggestions = [];
  List<String> _ingredientSuggestions = [];

  Map<String, Map<String, String>> _t = {
    'caloriesToday': {
      'fr': "Calories aujourd'hui",
      'en': "Today's calories",
      'ar': 'سعرات اليوم',
    },
    'kcal': {'fr': 'kcal', 'en': 'kcal', 'ar': 'سعرة'},
    'mealType': {'fr': 'Type de repas', 'en': 'Meal type', 'ar': 'نوع الوجبة'},
    'autoHour': {
      'fr': "Auto selon l'heure",
      'en': 'Auto by time',
      'ar': 'تلقائي حسب الوقت',
    },
    'breakfast': {'fr': 'P. déj', 'en': 'Breakfast', 'ar': 'فطور'},
    'lunch': {'fr': 'Déjeuner', 'en': 'Lunch', 'ar': 'غداء'},
    'dinner': {'fr': 'Dîner', 'en': 'Dinner', 'ar': 'عشاء'},
    'snack': {'fr': 'Collation', 'en': 'Snack', 'ar': 'لمجة'},
    'image': {'fr': 'Image', 'en': 'Image', 'ar': 'صورة'},
    'barcode': {'fr': 'Code-barres', 'en': 'Barcode', 'ar': 'باركود'},
    'text': {'fr': 'Texte', 'en': 'Text', 'ar': 'نص'},
    'takePhoto': {
      'fr': 'Prenez une photo de votre aliment',
      'en': 'Take a photo of your food',
      'ar': 'التقط صورة لطعامك',
    },
    'scanBarcode': {
      'fr': "Scannez le code-barres d'un produit",
      'en': 'Scan a product barcode',
      'ar': 'امسح الباركود للمنتج',
    },
    'scanLabel': {
      'fr': 'Scannez une étiquette nutritionnelle',
      'en': 'Scan a nutrition label',
      'ar': 'امسح ملصق المعلومات الغذائية',
    },
    'photoPlaceholder': {
      'fr': 'Prenez une photo\nde votre aliment',
      'en': 'Take a photo\nof your food',
      'ar': 'التقط صورة\nلطعامك',
    },
    'analyzing': {
      'fr': 'Analyse en cours... 🔍',
      'en': 'Analyzing... 🔍',
      'ar': 'جاري التحليل... 🔍',
    },
    'takePhotoBtn': {
      'fr': 'Prendre une photo',
      'en': 'Take a photo',
      'ar': 'التقاط صورة',
    },
    'gallery': {'fr': 'Galerie', 'en': 'Gallery', 'ar': 'معرض'},
    'describe': {
      'fr': 'Décrivez votre aliment :',
      'en': 'Describe your food:',
      'ar': 'صف طعامك:',
    },
    'mlKitSaw': {
      'fr': 'ML Kit a vu :',
      'en': 'ML Kit saw:',
      'ar': 'ML Kit رأى:',
    },
    'hideIngredients': {
      'fr': 'Masquer ingrédients',
      'en': 'Hide ingredients',
      'ar': 'إخفاء المكونات',
    },
    'addIngredients': {
      'fr': 'Ajouter des ingrédients',
      'en': 'Add ingredients',
      'ar': 'إضافة مكونات',
    },
    'ingredientsHint': {
      'fr': 'Ex: tomate, oignon, thon, olive',
      'en': 'Ex: tomato, onion, tuna, olive',
      'ar': 'مثال: طماطم، بصل، تون، زيتون',
    },
    'separateByComma': {
      'fr': 'Séparez les ingrédients par des virgules',
      'en': 'Separate ingredients by commas',
      'ar': 'افصل المكونات بفواصل',
    },
    'kcalHint': {
      'fr': 'kcal (auto si vide)',
      'en': 'kcal (auto if empty)',
      'ar': 'سعرة (تلقائي)',
    },
    'notFound': {
      'fr': '⚠️ Non trouvés:',
      'en': '⚠️ Not found:',
      'ar': '⚠️ غير موجود:',
    },
    'total': {'fr': 'Total:', 'en': 'Total:', 'ar': 'المجموع:'},
    'enterName': {
      'fr': '⚠️ Entrez le nom',
      'en': '⚠️ Enter the name',
      'ar': '⚠️ أدخل الاسم',
    },
    'added': {'fr': '✅', 'en': '✅', 'ar': '✅'},
    'notRecognized': {
      'fr': '⚠️ Aliment non reconnu',
      'en': '⚠️ Food not recognized',
      'ar': '⚠️ طعام غير معروف',
    },
    'light': {'fr': 'léger !', 'en': 'light!', 'ar': 'خفيف!'},
    'balanced': {'fr': 'équilibré', 'en': 'balanced', 'ar': 'متوازن'},
    'caloric': {'fr': 'calorique', 'en': 'high cal', 'ar': 'عالي السعرات'},
    'veryCaloric': {
      'fr': 'très calorique',
      'en': 'very high cal',
      'ar': 'عالي جداً',
    },
  };

  @override
  void initState() {
    super.initState();
    _updateMealTypeBasedOnTime();
    _loadTodayCalories();
    _loadLang();
  }

  Future<void> _loadLang() async {
    try {
      final s = await StorageService().getSettings();
      if (mounted) setState(() => _lang = s.language);
    } catch (e) {
      _lang = 'fr';
    }
  }

  String _(String k) => _t[k]?[_lang] ?? _t[k]?['fr'] ?? k;

  @override
  void dispose() {
    _mlkit.dispose();
    _barcodeService.dispose();
    _textService.dispose();
    _foodNameController.dispose();
    _ingredientsController.dispose();
    _caloriesController.dispose();
    super.dispose();
  }

  void _updateMealTypeBasedOnTime() {
    final h = DateTime.now().hour;
    if (h >= 6 && h < 10)
      _selectedMealType = MealType.breakfast;
    else if (h >= 10 && h < 14)
      _selectedMealType = MealType.lunch;
    else if (h >= 14 && h < 18)
      _selectedMealType = MealType.snack;
    else if (h >= 18 && h < 22)
      _selectedMealType = MealType.dinner;
    else
      _selectedMealType = MealType.other;
  }

  Future<void> _loadTodayCalories() async {
    try {
      final scans = await StorageService().getScans();
      final today = DateTime.now();
      int localCal = 0;
      for (var s in scans) {
        final d = s['date'] as String?;
        if (d != null) {
          final dt = DateTime.tryParse(d);
          if (dt != null &&
              dt.year == today.year &&
              dt.month == today.month &&
              dt.day == today.day)
            localCal += (s['calories'] as num?)?.toInt() ?? 0;
        }
      }
      if (mounted) setState(() => _todayTotalCalories = localCal);
    } catch (e) {}
  }

  Future<void> _scan() async {
    final p = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );
    if (p == null) return;
    await _processImage(File(p.path));
  }

  Future<void> _pickImageFromGallery() async {
    final p = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (p != null) await _processImage(File(p.path));
  }

  Future<void> _processImage(File file) async {
    setState(() {
      _isLoading = true;
      _hasScanned = true;
      _image = file;
      _barcodeResult = null;
      _calories = 0;
      _foodName = "";
    });
    final ii = InputImage.fromFile(file);
    int cal = 0;
    String name = "";
    List<String> labels = [];
    try {
      if (_mode == ScanMode.image) {
        final ml = await _mlkit.processImage(ii);
        labels = ml.map((e) => e.label).toList();
        _detectedLabels = labels;
        cal = CalorieEstimator.estimateCalories(labels);
        if (cal == 0 && labels.isNotEmpty) cal = _estimateFromKeywords(labels);
        name = labels.isNotEmpty ? _extractMainFood(labels) : "Aliment";
        if (cal < 50) {
          if (name.contains("Salade"))
            cal = 120;
          else if (name.contains("Légumes"))
            cal = 80;
          else if (name.contains("Fruits"))
            cal = 70;
          else if (name.contains("Plat"))
            cal = 350;
          else if (name.contains("Sandwich"))
            cal = 300;
          else if (name.contains("Repas"))
            cal = 400;
        }
      } else if (_mode == ScanMode.barcode) {
        final c = await _barcodeService.scanBarcode(ii);
        if (c != null) {
          _barcodeResult = c;
          final p = ProductDatabase.getProduct(c);
          cal = p?.calories ?? 200;
          name = p?.name ?? "Produit";
        }
      } else if (_mode == ScanMode.text) {
        final t = await _textService.extractText(ii);
        if (t.isNotEmpty) {
          cal = NutritionParser.extractCalories(t);
          name = _extractFoodName(t);
        }
      }
      if (cal > 0 && name.isNotEmpty) {
        _checkHealthWarnings(name);
        final scan = {
          'food': name,
          'calories': cal,
          'mealType': _mealTypeLabel(_selectedMealType),
          'date': DateTime.now().toIso8601String(),
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        };
        StorageService().addScan(scan).then((_) => _loadTodayCalories());
      }
      if (mounted) {
        setState(() {
          _calories = cal;
          _foodName = name;
          _isLoading = false;
        });
        _showResultMessage(cal, name);
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  int _calculateCaloriesFromIngredients(String t) {
    if (t.isEmpty) return 0;
    List<String> ings = t
        .toLowerCase()
        .split(RegExp(r'[,;.\n]+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    int total = 0;
    List<String> nf = [];
    for (var i in ings) {
      int c = _findIngredientCalories(i);
      if (c > 0)
        total += c;
      else
        nf.add(i);
    }
    if (nf.isNotEmpty && mounted)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${_("notFound")} ${nf.join(", ")}. ${_("total")} $total ${_("kcal")}',
          ),
          backgroundColor: Colors.orange,
        ),
      );
    return total;
  }

  int _findIngredientCalories(String ing) {
    int c = CalorieEstimator.estimateCalories([ing]);
    if (c > 0) return c;
    c = _estimateFromKeywords([ing]);
    if (c > 0) return c;
    Map<String, int> db = {
      "tomate": 18,
      "tomato": 18,
      "طماطم": 18,
      "oignon": 40,
      "onion": 40,
      "بصل": 40,
      "salade": 15,
      "salad": 15,
      "سلطة": 15,
      "concombre": 15,
      "cucumber": 15,
      "خيار": 15,
      "poivron": 31,
      "pepper": 31,
      "فلفل": 31,
      "carotte": 41,
      "carrot": 41,
      "جزر": 41,
      "olive": 115,
      "زيتون": 115,
      "pomme de terre": 77,
      "potato": 77,
      "بطاطا": 77,
      "ail": 149,
      "ثوم": 149,
      "persil": 36,
      "معدنوس": 36,
      "brocoli": 34,
      "بروكلي": 34,
      "épinard": 23,
      "سبانخ": 23,
      "aubergine": 25,
      "باذنجان": 25,
      "courgette": 17,
      "قرعة": 17,
      "champignon": 22,
      "فطر": 22,
      "maïs": 86,
      "ذرة": 86,
      "petit pois": 81,
      "جلبانة": 81,
      "haricot": 31,
      "فاصوليا": 31,
      "thon": 184,
      "tuna": 184,
      "تون": 184,
      "poulet": 165,
      "chicken": 165,
      "دجاج": 165,
      "oeuf": 70,
      "egg": 70,
      "بيض": 70,
      "viande": 250,
      "meat": 250,
      "لحم": 250,
      "merguez": 280,
      "مرقاز": 280,
      "kefta": 250,
      "كفتة": 250,
      "poisson": 120,
      "fish": 120,
      "حوت": 120,
      "sardine": 208,
      "سردين": 208,
      "crevette": 99,
      "قمرون": 99,
      "fromage": 300,
      "cheese": 300,
      "جبن": 300,
      "yaourt": 59,
      "ياغورت": 59,
      "lait": 42,
      "حليب": 42,
      "lben": 35,
      "لبن": 35,
      "beurre": 717,
      "زبدة": 717,
      "pain": 265,
      "bread": 265,
      "خبز": 265,
      "pâtes": 131,
      "pasta": 131,
      "مقرونة": 131,
      "riz": 130,
      "rice": 130,
      "روز": 130,
      "couscous": 250,
      "كسكسي": 250,
      "frites": 320,
      "بطاطا مقلية": 320,
      "pomme": 52,
      "apple": 52,
      "تفاح": 52,
      "banane": 89,
      "banana": 89,
      "موز": 89,
      "orange": 47,
      "برتقال": 47,
      "fraise": 32,
      "فراولة": 32,
      "avocat": 160,
      "أفوكادو": 160,
      "datte": 282,
      "تمر": 282,
      "figue": 74,
      "تين": 74,
      "citron": 29,
      "ليمون": 29,
      "grenade": 63,
      "رمان": 63,
      "noix": 654,
      "مكسرات": 654,
      "amande": 579,
      "لوز": 579,
      "miel": 304,
      "عسل": 304,
      "huile d'olive": 884,
      "زيت زيتون": 884,
      "huile": 884,
      "زيت": 884,
      "harissa": 40,
      "هريسة": 40,
      "sucre": 387,
      "سكر": 387,
      "vinaigre": 21,
      "خل": 21,
      "mayonnaise": 680,
      "مايونيز": 680,
      "chocolat": 546,
      "شوكولاطة": 546,
      "gâteau": 350,
      "كعك": 350,
    };
    for (var e in db.entries) {
      if (ing.contains(e.key) || e.key.contains(ing)) return e.value;
    }
    return 0;
  }


  Future<void> _checkHealthWarnings(String foodName) async {
    try {
      final healthProfile = await StorageService().getHealthProfile();
      if (healthProfile == null) return;

      final allergies = healthProfile.allergies;
      final conditionsString = healthProfile.condition;
      final name = foodName.toLowerCase();
      List<String> warnings = [];

      // =============================================
      // ✅ VÉRIFIER LES ALLERGIES
      // =============================================

      // Allergie au lactose (produits laitiers)
      if (allergies.contains('Lactose')) {
        if (name.contains('fromage') || name.contains('lait') ||
            name.contains('beurre') || name.contains('yaourt') ||
            name.contains('yaourt') || name.contains('crème') ||
            name.contains('lben') || name.contains('لبن') ||
            name.contains('جبن') || name.contains('حليب') ||
            name.contains('cheese') || name.contains('milk') ||
            name.contains('butter') || name.contains('cream')) {
          warnings.add('🥛 Contient des produits laitiers - Risque d\'allergie au lactose !');
        }
      }

      // Allergie au gluten
      if (allergies.contains('Gluten')) {
        if (name.contains('pain') || name.contains('pâtes') ||
            name.contains('couscous') || name.contains('semoule') ||
            name.contains('biscuit') || name.contains('gâteau') ||
            name.contains('cake') || name.contains('pizza') ||
            name.contains('خبز') || name.contains('مقرونة') ||
            name.contains('كسكسي') || name.contains('bread') ||
            name.contains('pasta')) {
          warnings.add('🌾 Contient du gluten - Risque d\'allergie au gluten !');
        }
      }

      // Allergie aux œufs
      if (allergies.contains('Oeufs')) {
        if (name.contains('oeuf') || name.contains('œuf') ||
            name.contains('omelette') || name.contains('egg') ||
            name.contains('بيض') || name.contains('عجة') ||
            name.contains('ojja')) {
          warnings.add('🥚 Contient des œufs - Risque d\'allergie aux œufs !');
        }
      }

      // Allergie aux arachides
      if (allergies.contains('Arachides')) {
        if (name.contains('arachide') || name.contains('cacahuète') ||
            name.contains('peanut') || name.contains('فول سوداني')) {
          warnings.add('🥜 Contient des arachides - Risque d\'allergie !');
        }
      }

      // Allergie aux noix
      if (allergies.contains('Noix')) {
        if (name.contains('noix') || name.contains('amande') ||
            name.contains('noisette') || name.contains('pistache') ||
            name.contains('nut') || name.contains('almond') ||
            name.contains('مكسرات') || name.contains('لوز')) {
          warnings.add('🌰 Contient des fruits à coque - Risque d\'allergie !');
        }
      }

      // Allergie aux fruits de mer
      if (allergies.contains('Fruits de mer')) {
        if (name.contains('crevette') || name.contains('calamar') ||
            name.contains('poulpe') || name.contains('crabe') ||
            name.contains('homard') || name.contains('moule') ||
            name.contains('shrimp') || name.contains('seafood') ||
            name.contains('قمرون') || name.contains('fruit de mer')) {
          warnings.add('🦐 Contient des fruits de mer - Risque d\'allergie !');
        }
      }

      // Allergie au poisson
      if (allergies.contains('Poisson')) {
        if (name.contains('poisson') || name.contains('thon') ||
            name.contains('saumon') || name.contains('sardine') ||
            name.contains('fish') || name.contains('tuna') ||
            name.contains('salmon') || name.contains('حوت') ||
            name.contains('سمك')) {
          warnings.add('🐟 Contient du poisson - Risque d\'allergie !');
        }
      }

      // Allergie au soja
      if (allergies.contains('Soja')) {
        if (name.contains('soja') || name.contains('soy') ||
            name.contains('tofu') || name.contains('صويا')) {
          warnings.add('🫘 Contient du soja - Risque d\'allergie !');
        }
      }

      // =============================================
      // ✅ VÉRIFIER LES CONDITIONS MÉDICALES (MULTIPLES)
      // =============================================
      if (conditionsString != null && conditionsString.isNotEmpty) {
        final conditions = conditionsString.split(',').map((c) => c.trim().toLowerCase()).toList();

        for (var cond in conditions) {
          // Diabète
          if (cond == 'diabetes' || cond == 'diabète' || cond == 'diabete') {
            if (name.contains('sucre') || name.contains('bonbon') ||
                name.contains('gâteau') || name.contains('chocolat') ||
                name.contains('miel') || name.contains('confiture') ||
                name.contains('soda') || name.contains('coca') ||
                name.contains('baklava') || name.contains('makroud') ||
                name.contains('سكر') || name.contains('حلويات') ||
                name.contains('شوكولاطة') || name.contains('عسل')) {
              warnings.add('🩸 Aliment riche en sucres - Attention au diabète !');
            }
          }

          // Hypertension
          if (cond == 'hypertension' || cond == 'hta') {
            if (name.contains('sel') || name.contains('salé') ||
                name.contains('merguez') || name.contains('harissa') ||
                name.contains('frites') || name.contains('chips') ||
                name.contains('olive') || name.contains('ملح') ||
                name.contains('مرقاز') || name.contains('هريسة')) {
              warnings.add('❤️ Aliment riche en sel - Attention à l\'hypertension !');
            }
          }

          // Thyroïde
          if (cond == 'thyroid' || cond == 'thyroïde' || cond == 'thyroide') {
            if (name.contains('chou') || name.contains('brocoli') ||
                name.contains('soja') || name.contains('café') ||
                name.contains('بروكلي') || name.contains('قهوة')) {
              warnings.add('🦋 Aliment déconseillé pour la thyroïde !');
            }
          }

          // Intolérance au lactose
          if (cond == 'lactose') {
            if (name.contains('lait') || name.contains('fromage') ||
                name.contains('beurre') || name.contains('yaourt') ||
                name.contains('crème') || name.contains('lben') ||
                name.contains('حليب') || name.contains('جبن') ||
                name.contains('لبن') || name.contains('milk') ||
                name.contains('cheese') || name.contains('butter') ||
                name.contains('cream')) {
              warnings.add('🥛 Contient du lactose - Risque de troubles digestifs !');
            }
          }

          // Maladie cœliaque
          if (cond == 'celiac' || cond == 'coeliaque' || cond == 'cœliaque') {
            if (name.contains('pain') || name.contains('pâtes') ||
                name.contains('couscous') || name.contains('semoule') ||
                name.contains('biscuit') || name.contains('gâteau') ||
                name.contains('pizza') || name.contains('bière') ||
                name.contains('خبز') || name.contains('مقرونة') ||
                name.contains('كسكسي') || name.contains('bread') ||
                name.contains('pasta')) {
              warnings.add('🌾 Contient du gluten - Strictement interdit (maladie cœliaque) !');
            }
          }

          // Goutte
          if (cond == 'gout' || cond == 'goutte') {
            if (name.contains('viande rouge') || name.contains('abats') ||
                name.contains('foie') || name.contains('rognon') ||
                name.contains('charcuterie') || name.contains('saucisse') ||
                name.contains('bière') || name.contains('alcool') ||
                name.contains('fruit de mer') || name.contains('anchois') ||
                name.contains('sardine') || name.contains('لحم') ||
                name.contains('سردين') || name.contains('meat')) {
              warnings.add('🦶 Aliment riche en purines - Risque de crise de goutte !');
            }
          }

          // Cholestérol
          if (cond == 'cholesterol' || cond == 'cholestérol') {
            if (name.contains('friture') || name.contains('charcuterie') ||
                name.contains('beurre') || name.contains('fromage') ||
                name.contains('crème') || name.contains('jaune d\'œuf') ||
                name.contains('saucisse') || name.contains('bacon') ||
                name.contains('frites') || name.contains('chips') ||
                name.contains('viennoiserie') || name.contains('croissant') ||
                name.contains('زبدة') || name.contains('جبن') ||
                name.contains('بطاطا مقلية')) {
              warnings.add('🫀 Aliment riche en graisses saturées - Attention au cholestérol !');
            }
          }

          // Ostéoporose
          if (cond == 'osteoporosis' || cond == 'ostéoporose' || cond == 'osteoporose') {
            if (!name.contains('lait') && !name.contains('fromage') &&
                !name.contains('yaourt') && !name.contains('sardine') &&
                !name.contains('saumon') && !name.contains('brocoli') &&
                !name.contains('amande') && !name.contains('حليب') &&
                !name.contains('جبن') && !name.contains('لوز') &&
                !name.contains('بروكلي') && !name.contains('سردين')) {
              warnings.add('🦴 Pensez aux aliments riches en calcium pour vos os !');
            }
          }

          // Grossesse
          if (cond == 'pregnancy' || cond == 'grossesse') {
            if (name.contains('alcool') || name.contains('vin') ||
                name.contains('bière') || name.contains('sushi') ||
                name.contains('poisson cru') || name.contains('fromage au lait cru') ||
                name.contains('charcuterie') || name.contains('foie') ||
                name.contains('caféine') || name.contains('café')) {
              warnings.add('🤰 Aliment déconseillé pendant la grossesse !');
            }
          }

          // Sportif
          if (cond == 'athlete' || cond == 'sportif') {
            // Pas d'alerte négative, juste un conseil positif
            if (name.contains('poulet') || name.contains('œuf') ||
                name.contains('poisson') || name.contains('viande') ||
                name.contains('légumineuse') || name.contains('quinoa') ||
                name.contains('riz') || name.contains('pâtes') ||
                name.contains('banane') || name.contains('دجاج') ||
                name.contains('بيض') || name.contains('موز')) {
              // Bons aliments - pas d'alerte
            }
          }

          // Obésité
          if (cond == 'obesity' || cond == 'obésité' || cond == 'obesite') {
            if (name.contains('friture') || name.contains('frites') ||
                name.contains('chips') || name.contains('gâteau') ||
                name.contains('chocolat') || name.contains('bonbon') ||
                name.contains('soda') || name.contains('fast food') ||
                name.contains('burger') || name.contains('pizza') ||
                name.contains('mayonnaise') || name.contains('beurre') ||
                name.contains('بطاطا مقلية') || name.contains('شوكولاطة') ||
                name.contains('مايونيز') || name.contains('زبدة')) {
              warnings.add('⚖️ Aliment très calorique - Attention au contrôle du poids !');
            }
          }

          // Insuffisance rénale
          if (cond == 'kidney' || cond == 'renal' || cond == 'rénal' || cond == 'rein') {
            if (name.contains('banane') || name.contains('avocat') ||
                name.contains('pomme de terre') || name.contains('tomate') ||
                name.contains('sel') || name.contains('charcuterie') ||
                name.contains('fromage') || name.contains('lait') ||
                name.contains('موز') || name.contains('أفوكادو') ||
                name.contains('بطاطا') || name.contains('طماطم') ||
                name.contains('ملح') || name.contains('جبن')) {
              warnings.add('🫘 Aliment riche en potassium/phosphore - Attention aux reins !');
            }
          }
        }
      }

      // =============================================
      // ✅ AFFICHER LES AVERTISSEMENTS
      // =============================================
      if (warnings.isNotEmpty) {
        String alertMessage = warnings.join('\n');
        if (mounted) {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 28),
                  SizedBox(width: 8),
                  Text('⚠️ Attention !', style: TextStyle(fontSize: 18)),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$foodName peut ne pas convenir à votre santé :',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 12),
                  Text(alertMessage, style: const TextStyle(fontSize: 13, height: 1.5)),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Compris', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          );
        }
      }
    } catch (e) {
      print('⚠️ Erreur vérification santé: $e');
    }
  }

  Future<void> _saveManually() async {
    final name = _foodNameController.text.trim();
    final ings = _ingredientsController.text.trim();
    final calText = _caloriesController.text.trim();
    _checkHealthWarnings(name);
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_('enterName')), backgroundColor: Colors.orange),
      );
      return;
    }
    int cal = ings.isNotEmpty ? _calculateCaloriesFromIngredients(ings) : 0;
    if (cal == 0) {
      cal = int.tryParse(calText) ?? 0;
      if (cal <= 0) cal = _estimateFromKeywords([name]);
      if (cal <= 0) cal = 200;
    }
    final scan = {
      'food': name,
      'calories': cal,
      'ingredients': ings,
      'mealType': _mealTypeLabel(_selectedMealType),
      'date': DateTime.now().toIso8601String(),
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
    await StorageService().addScan(scan);
    await _loadTodayCalories();
    SoundService.playScanSuccess();
    setState(() {
      _foodName = name;
      _calories = cal;
      _hasScanned = true;
      _foodSuggestions.clear();
      _ingredientSuggestions.clear();
    });
    _foodNameController.clear();
    _ingredientsController.clear();
    _caloriesController.clear();
    _showIngredientsField = false;
    _showResultMessage(cal, name);
    if (mounted)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${_("added")} $name - $cal ${_("kcal")}'),
          backgroundColor: Colors.teal[400],
        ),
      );
  }

  int _estimateFromKeywords(List<String> l) {
    Map<String, int> kw = {
      "food": 200,
      "meal": 300,
      "dish": 250,
      "vegetable": 50,
      "fruit": 60,
      "salad": 120,
      "salade": 120,
      "meat": 250,
      "viande": 250,
      "fish": 120,
      "poisson": 120,
      "chicken": 165,
      "poulet": 165,
      "rice": 130,
      "riz": 130,
      "pasta": 131,
      "pizza": 266,
      "burger": 295,
      "sandwich": 250,
      "egg": 155,
      "oeuf": 155,
      "cheese": 402,
      "fromage": 402,
      "chocolate": 546,
      "chocolat": 546,
      "cake": 350,
      "soup": 80,
      "couscous": 350,
      "ojja": 280,
      "brik": 200,
      "اكل": 300,
      "خضرة": 50,
      "فواكه": 60,
      "لحم": 250,
      "حوت": 120,
      "دجاج": 165,
      "بيض": 155,
      "جبن": 402,
      "خبز": 265,
      "كسكسي": 350,
    };
    for (var x in l) {
      String w = x.toLowerCase().trim();
      if (kw.containsKey(w)) return kw[w]!;
      for (var e in kw.entries) {
        if (w.contains(e.key) || e.key.contains(w)) return e.value;
      }
    }
    return 0;
  }

  String _extractMainFood(List<String> l) {
    List<String> ll = l.map((x) => x.toLowerCase()).toList();
    List<String> sf = [
      "couscous",
      "ojja",
      "brik",
      "chorba",
      "lablabi",
      "kafteji",
      "tajine",
      "merguez",
      "kefta",
      "pizza",
      "burger",
      "chicken",
      "poulet",
      "fish",
      "poisson",
      "chocolate",
      "chocolat",
      "salad",
      "salade",
      "rice",
      "riz",
      "pasta",
      "bread",
      "pain",
      "cake",
      "كسكسي",
      "عجة",
      "بريك",
      "شربة",
    ];
    for (var f in sf) {
      for (var x in ll) {
        if (x.contains(f)) return f;
      }
    }
    bool v = ll.any((x) => x.contains('vegetable') || x.contains('خضرة')),
        fr = ll.any((x) => x.contains('fruit') || x.contains('فواكه')),
        s = ll.any((x) => x.contains('salad') || x.contains('سلطة')),
        m = ll.any(
              (x) =>
          x.contains('meat') || x.contains('viande') || x.contains('لحم'),
        );
    if (s || (v && ll.any((x) => x.contains('flower'))))
      return "Salade composée";
    if (fr && s) return "Salade de fruits";
    if (v && !fr) return "Légumes";
    if (fr && !v) return "Fruits";
    if (v && m) return "Plat viande-légumes";
    for (var x in ll) {
      if (x == "food" || x == "cuisine" || x == "اكل") return "Repas";
    }
    if (v && fr) return "Salade mixte";
    return l.isNotEmpty ? l[0] : "Aliment";
  }

  String _extractFoodName(String t) {
    final x = t.split('\n');
    return (x.isNotEmpty && x[0].trim().isNotEmpty) ? x[0].trim() : "Aliment";
  }

  void _showResultMessage(int c, String n) {
    String m;
    Color cl;
    if (c == 0) {
      m = _('notRecognized');
      cl = Colors.orange;
    } else if (c < 100) {
      m = '🥗 $n - ${_("light")}';
      cl = Colors.teal[400]!;
    } else if (c < 300) {
      m = '✅ $n - ${_("balanced")}';
      cl = Colors.teal[400]!;
    } else if (c < 500) {
      m = '⚠️ $n - ${_("caloric")}';
      cl = Colors.orange;
    } else {
      m = '🔴 $n - ${_("veryCaloric")}';
      cl = Colors.red;
    }
    HapticFeedback.lightImpact();
    if (mounted)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(m),
          backgroundColor: cl,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  String _mealTypeLabel(MealType t) {
    switch (t) {
      case MealType.breakfast:
        return 'Petit-déjeuner';
      case MealType.lunch:
        return 'Déjeuner';
      case MealType.dinner:
        return 'Dîner';
      case MealType.snack:
        return 'Collation';
      default:
        return 'Autre';
    }
  }

  Color _mealTypeColor(MealType t) {
    switch (t) {
      case MealType.breakfast:
        return Colors.orange;
      case MealType.lunch:
        return Colors.teal[300]!;
      case MealType.dinner:
        return Colors.indigo;
      case MealType.snack:
        return Colors.pink;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _foodSuggestions.clear();
          _ingredientSuggestions.clear();
        });
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text("NutriTrack Pro 🇹🇳"),
          centerTitle: true,
          elevation: 0,
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.teal[500]!, Colors.teal[300]!],
              ),
            ),
          ),
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTodayCaloriesBar(),
              const SizedBox(height: 12),
              _buildMealTypeSelector(),
              const SizedBox(height: 12),
              _buildModeSelector(),
              const SizedBox(height: 8),
              _buildModeDescription(),
              _buildImagePreview(),
              _buildActionButtons(),
              const SizedBox(height: 16),
              if (_hasScanned && !_isLoading && _calories > 0)
                ResultCard(
                  calories: _calories,
                  advice: Utils.getAdvice(_calories),
                  foodName: _foodName,
                  nutrition: _nutritionInfo,
                  mealType: _mealTypeLabel(_selectedMealType),
                ),
              _buildManualInput(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTodayCaloriesBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.teal.shade400, Colors.teal.shade200],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.local_fire_department,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _('caloriesToday'),
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      "$_todayTotalCalories",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(bottom: 3, left: 4),
                      child: Text(
                        _('kcal'),
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMealTypeSelector() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 12, bottom: 8),
            child: Row(
              children: [
                Icon(Icons.restaurant_menu, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 6),
                Text(
                  _('mealType'),
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                const Spacer(),
                Text(
                  _('autoHour'),
                  style: TextStyle(fontSize: 10, color: Colors.grey[400]),
                ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildMealTypeChip(MealType.breakfast, '🌅', _('breakfast')),
              _buildMealTypeChip(MealType.lunch, '☀️', _('lunch')),
              _buildMealTypeChip(MealType.dinner, '🌙', _('dinner')),
              _buildMealTypeChip(MealType.snack, '🍎', _('snack')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMealTypeChip(MealType t, String e, String l) {
    final sel = _selectedMealType == t;
    return GestureDetector(
      onTap: () => setState(() => _selectedMealType = t),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: sel ? _mealTypeColor(t).withOpacity(0.15) : Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: sel ? _mealTypeColor(t) : Colors.grey[200]!,
            width: sel ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(e, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 2),
            Text(
              l,
              style: TextStyle(
                fontSize: 11,
                color: sel ? _mealTypeColor(t) : Colors.grey[500],
                fontWeight: sel ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModeSelector() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _buildModeButton(ScanMode.image, Icons.photo_camera, _('image')),
          _buildModeButton(
            ScanMode.barcode,
            Icons.qr_code_scanner,
            _('barcode'),
          ),
          _buildModeButton(ScanMode.text, Icons.text_fields, _('text')),
        ],
      ),
    );
  }

  Widget _buildModeButton(ScanMode m, IconData i, String l) {
    final sel = _mode == m;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _mode = m),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: sel ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: sel
                ? [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
              ),
            ]
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                i,
                size: 22,
                color: sel ? Colors.teal[400] : Colors.grey[500],
              ),
              const SizedBox(height: 2),
              Text(
                l,
                style: TextStyle(
                  fontSize: 11,
                  color: sel ? Colors.teal[400] : Colors.grey[500],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModeDescription() {
    String d;
    IconData i;
    switch (_mode) {
      case ScanMode.image:
        d = _('takePhoto');
        i = Icons.info_outline;
        break;
      case ScanMode.barcode:
        d = _('scanBarcode');
        i = Icons.qr_code;
        break;
      case ScanMode.text:
        d = _('scanLabel');
        i = Icons.text_snippet;
        break;
    }
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade100),
      ),
      child: Row(
        children: [
          Icon(i, color: Colors.blue[500], size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              d,
              style: TextStyle(color: Colors.blue[400], fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePreview() {
    return Container(
      margin: const EdgeInsets.all(16),
      height: 250,
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Stack(
        children: [
          if (_image != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.file(
                _image!,
                fit: BoxFit.cover,
                width: double.infinity,
              ),
            )
          else
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _mode == ScanMode.image
                        ? Icons.camera_alt
                        : _mode == ScanMode.barcode
                        ? Icons.qr_code_scanner
                        : Icons.text_snippet,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _('photoPlaceholder'),
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          if (_isLoading)
            Container(
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(color: Colors.white),
                    const SizedBox(height: 16),
                    Text(
                      _('analyzing'),
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : _scan,
              icon: const Icon(Icons.camera_alt),
              label: Expanded(
                child: Text(
                  _('takePhotoBtn'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14),
                ),
              ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 16,
                ),
                backgroundColor: Colors.teal[400],
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _isLoading ? null : _pickImageFromGallery,
              icon: const Icon(Icons.photo_library),
              label: Text(_('gallery')),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                side: BorderSide(color: Colors.teal[400]!),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildManualInput() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.edit, color: Colors.teal[600], size: 18),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      _('describe'),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              if (_detectedLabels.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  "${_('mlKitSaw')} ${_detectedLabels.join(', ')}",
                  style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                ),
              ],
              const SizedBox(height: 10),
              TextField(
                controller: _foodNameController,
                onChanged: (value) {
                  setState(() {
                    _foodSuggestions = CalorieEstimator.searchFoods(value);
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Ex: Salade, كسكسي...',
                  prefixIcon: const Icon(Icons.restaurant),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  isDense: true,
                ),
              ),
              if (_foodSuggestions.isNotEmpty)
                Container(
                  height: 120,
                  margin: const EdgeInsets.only(top: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: ListView.builder(
                    itemCount: _foodSuggestions.length,
                    itemBuilder: (context, index) {
                      final s = _foodSuggestions[index];
                      return ListTile(
                        dense: true,
                        title: Text(s, style: const TextStyle(fontSize: 13)),
                        onTap: () {
                          _foodNameController.text = s;
                          setState(() => _foodSuggestions.clear());
                        },
                      );
                    },
                  ),
                ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () => setState(
                      () => _showIngredientsField = !_showIngredientsField,
                ),
                icon: Icon(
                  _showIngredientsField ? Icons.expand_less : Icons.expand_more,
                  size: 18,
                  color: Colors.teal[600],
                ),
                label: Text(
                  _showIngredientsField
                      ? _('hideIngredients')
                      : _('addIngredients'),
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              if (_showIngredientsField) ...[
                TextField(
                  controller: _ingredientsController,
                  onChanged: (value) {
                    String lw = value.split(',').last.trim();
                    setState(() {
                      _ingredientSuggestions = CalorieEstimator.searchFoods(lw);
                    });
                  },
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: _('ingredientsHint'),
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(bottom: 40),
                      child: Icon(Icons.list_alt),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                ),
                if (_ingredientSuggestions.isNotEmpty)
                  Container(
                    height: 120,
                    margin: const EdgeInsets.only(top: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: ListView.builder(
                      itemCount: _ingredientSuggestions.length,
                      itemBuilder: (context, index) {
                        final s = _ingredientSuggestions[index];
                        return ListTile(
                          dense: true,
                          title: Text(s, style: const TextStyle(fontSize: 13)),
                          onTap: () {
                            List<String> parts = _ingredientsController.text
                                .split(',');
                            parts.removeLast();
                            parts.add(s);
                            _ingredientsController.text =
                            '${parts.join(', ')}, ';
                            setState(() => _ingredientSuggestions.clear());
                          },
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  _('separateByComma'),
                  style: TextStyle(fontSize: 10, color: Colors.grey[400]),
                ),
                const SizedBox(height: 8),
              ],
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _caloriesController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: _('kcalHint'),
                        prefixIcon: const Icon(Icons.local_fire_department),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _saveManually,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal[400],
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      "OK",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}