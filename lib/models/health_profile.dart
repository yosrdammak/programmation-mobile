// lib/models/health_profile.dart

class HealthProfile {
  String? condition;
  String diabetesType;
  String thyroidType;
  List<String> otherConditions;
  bool hasAllergies;
  List<String> allergies;

  HealthProfile({
    this.condition,
    this.diabetesType = "none",
    this.thyroidType = "none",
    this.otherConditions = const [],
    this.hasAllergies = false,
    this.allergies = const [],
  });

  Map<String, dynamic> toJson() => {
    'condition': condition,
    'diabetesType': diabetesType,
    'thyroidType': thyroidType,
    'otherConditions': otherConditions,
    'hasAllergies': hasAllergies,
    'allergies': allergies,
  };

  factory HealthProfile.fromJson(Map<String, dynamic> json) => HealthProfile(
    condition: json['condition'],
    diabetesType: json['diabetesType'] ?? 'none',
    thyroidType: json['thyroidType'] ?? 'none',
    otherConditions: List<String>.from(json['otherConditions'] ?? []),
    hasAllergies: json['hasAllergies'] ?? false,
    allergies: List<String>.from(json['allergies'] ?? []),
  );

  /// Returns dietary advice based on the health condition
  List<String> getDietaryRestrictions({String lang = 'fr'}) {
    List<String> restrictions = [];
    switch (condition) {
      case 'diabetes':
        restrictions.addAll(lang == 'ar' ? [
          '🚫 تجنب السكريات السريعة (مشروبات غازية، حلويات، كعك)',
          '✅ فضل الكربوهيدرات المعقدة (بقوليات، حبوب كاملة)',
          '📊 استهدف مؤشر نسبة السكر منخفض',
          '🕐 قسم الوجبات (5-6 وجبات صغيرة/يوم)',
          if (diabetesType == 'type1') '💉 تكييف الأنسولين مع كل وجبة',
        ] : lang == 'en' ? [
          '🚫 Avoid fast sugars (sodas, candies, cakes)',
          '✅ Prefer complex carbohydrates (legumes, whole grains)',
          '📊 Aim for low Glycemic Index',
          '🕐 Split meals (5-6 small meals/day)',
          if (diabetesType == 'type1') '💉 Adapt insulin to each meal',
        ] : [
          '🚫 Évitez les sucres rapides (sodas, bonbons, gâteaux)',
          '✅ Privilégiez les glucides complexes (légumineuses, céréales complètes)',
          '📊 Visez un IG (Index Glycémique) bas',
          '🕐 Fractionnez les repas (5-6 petits repas/jour)',
          if (diabetesType == 'type1') '💉 Adaptez l\'insuline à chaque repas',
        ]);
        break;
      case 'thyroid':
        if (thyroidType == 'hypo') {
          restrictions.addAll(lang == 'ar' ? [
            '🥦 قلل من الخضروات الصليبية النيئة (كرنب، بروكلي)',
            '🚫 تجنب الإفراط في الصويا',
            '✅ تناول السيلينيوم (جوز برازيلي، سمك)',
            '🧂 ملح معالج باليود موصى به',
          ] : lang == 'en' ? [
            '🥦 Limit raw cruciferous vegetables (cabbage, broccoli)',
            '🚫 Avoid excess soy',
            '✅ Consume selenium (Brazil nuts, fish)',
            '🧂 Iodized salt recommended',
          ] : [
            '🥦 Limitez les crucifères crus (choux, brocolis)',
            '🚫 Évitez le soja en excès',
            '✅ Consommez du sélénium (noix du Brésil, poisson)',
            '🧂 Sel iodé recommandé',
          ]);
        } else {
          restrictions.addAll(lang == 'ar' ? [
            '🚫 قلل من اليود (أعشاب بحرية، مأكولات بحرية بكثرة)',
            '✅ الصويا قد يساعد في تقليل T4',
            '☕ قلل من الكافيين (يزيد الأعراض)',
          ] : lang == 'en' ? [
            '🚫 Limit iodine (seaweed, excess seafood)',
            '✅ Soy may help reduce T4',
            '☕ Limit caffeine (increases symptoms)',
          ] : [
            '🚫 Limitez l\'iode (algues, fruits de mer en excès)',
            '✅ Le soja peut aider à réduire T4',
            '☕ Limitez la caféine (augmente les symptômes)',
          ]);
        }
        break;
      case 'hypertension':
        restrictions.addAll(lang == 'ar' ? [
          '🧂 قلل الملح (<5غ/يوم)',
          '🚫 تجنب الأطعمة المصنعة',
          '✅ فضل البوتاسيوم (موز، سبانخ)',
          '🥑 أحماض أوميغا 3 الدهنية مفيدة',
        ] : lang == 'en' ? [
          '🧂 Reduce salt (<5g/day)',
          '🚫 Avoid processed foods',
          '✅ Prefer potassium (bananas, spinach)',
          '🥑 Omega-3 fatty acids beneficial',
        ] : [
          '🧂 Réduisez le sel (<5g/jour)',
          '🚫 Évitez les aliments transformés',
          '✅ Privilégiez le potassium (bananes, épinards)',
          '🥑 Acides gras oméga-3 bénéfiques',
        ]);
        break;
    }
    return restrictions;
  }

  int get maxSugarGrams {
    if (condition == 'diabetes') return 25;
    return 50;
  }

  int get maxSodiumMg {
    if (condition == 'hypertension') return 1500;
    return 2300;
  }

  String getConditionLabel({String lang = 'fr'}) {
    switch (condition) {
      case 'diabetes':
        if (diabetesType == 'type1') return lang == 'ar' ? 'السكري نوع 1' : lang == 'en' ? 'Type 1 Diabetes' : 'Diabète de type 1';
        if (diabetesType == 'type2') return lang == 'ar' ? 'السكري نوع 2' : lang == 'en' ? 'Type 2 Diabetes' : 'Diabète de type 2';
        return lang == 'ar' ? 'ما قبل السكري' : lang == 'en' ? 'Pre-diabetes' : 'Pré-diabète';
      case 'thyroid':
        return thyroidType == 'hypo' ? (lang == 'ar' ? 'قصور الغدة الدرقية' : lang == 'en' ? 'Hypothyroidism' : 'Hypothyroïdie') : (lang == 'ar' ? 'فرط نشاط الغدة الدرقية' : lang == 'en' ? 'Hyperthyroidism' : 'Hyperthyroïdie');
      case 'hypertension':
        return lang == 'ar' ? 'ارتفاع ضغط الدم' : lang == 'en' ? 'Hypertension' : 'Hypertension';
      default:
        return lang == 'ar' ? 'لا توجد حالة خاصة' : lang == 'en' ? 'No particular condition' : 'Aucune condition particulière';
    }
  }
}