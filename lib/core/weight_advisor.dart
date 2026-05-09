import 'dart:ui';

import 'package:flutter/material.dart';

import '../models/user_profile.dart';

class WeightAdvisor {
  final UserProfile profile;

  WeightAdvisor(this.profile);

  // Recommandation calorique journalière
  int getDailyCalorieRecommendation() {
    double bmr;

    // Formule de Harris-Benedict
    if (profile.gender == "male") {
      bmr = 88.362 + (13.397 * profile.initialWeight) +
          (4.799 * profile.height) - (5.677 * profile.age);
    } else {
      bmr = 447.593 + (9.247 * profile.initialWeight) +
          (3.098 * profile.height) - (4.330 * profile.age);
    }

    // Facteur d'activité modéré (1.55)
    double maintenanceCalories = bmr * 1.55;

    // Ajustement selon l'objectif
    if (profile.initialWeight > profile.targetWeight) {
      // Perte de poids: déficit de 500 kcal
      return (maintenanceCalories - 500).round();
    } else if (profile.initialWeight < profile.targetWeight) {
      // Prise de poids: surplus de 300 kcal
      return (maintenanceCalories + 300).round();
    } else {
      // Maintien
      return maintenanceCalories.round();
    }
  }

  // Temps estimé pour atteindre l'objectif (en semaines)
  int getEstimatedWeeksToGoal() {
    double weightDiff = (profile.initialWeight - profile.targetWeight).abs();
    // Perte/gain moyen de 0.5 kg par semaine
    return (weightDiff / 0.5).round();
  }

  // Conseils personnalisés
  List<String> getPersonalizedAdvice() {
    List<String> advice = [];
    double bmi = profile.getBMI();

    // Conseil IMC
    if (bmi < 18.5) {
      advice.add("📈 Votre IMC est bas. Augmentez les portions de féculents et protéines.");
      advice.add("🥑 Ajoutez des avocats, noix et huiles saines à vos repas.");
    } else if (bmi >= 18.5 && bmi < 25) {
      advice.add("✅ IMC idéal ! Maintenez une alimentation équilibrée.");
      advice.add("🏃‍♂️ Continuez l'activité physique 3-4 fois par semaine.");
    } else if (bmi >= 25 && bmi < 30) {
      advice.add("⚠️ Surpoids modéré. Réduisez les sucres et graisses.");
      advice.add("🥗 Augmentez les légumes et les protéines maigres.");
    } else {
      advice.add("🔥 Surpoids important. Consultez un nutritionniste.");
      advice.add("🚶 Commencez par 30 min de marche quotidienne.");
    }

    // Conseil objectif
    if (profile.initialWeight > profile.targetWeight) {
      advice.add("🎯 Objectif: perdre ${(profile.initialWeight - profile.targetWeight).toStringAsFixed(1)} kg");
      advice.add("🍽️ Déficit calorique recommandé: 500 kcal/jour");
      advice.add("💪 Calories recommandées: ${getDailyCalorieRecommendation()} kcal/jour");
    } else if (profile.initialWeight < profile.targetWeight) {
      advice.add("🎯 Objectif: gagner ${(profile.targetWeight - profile.initialWeight).toStringAsFixed(1)} kg");
      advice.add("🍽️ Surplus calorique recommandé: 300 kcal/jour");
      advice.add("💪 Calories recommandées: ${getDailyCalorieRecommendation()} kcal/jour");
    }

    return advice;
  }

  // Vérifier si l'utilisateur est sur la bonne voie
  Map<String, dynamic> checkProgress(int todayCalories) {
    int target = getDailyCalorieRecommendation();
    int difference = todayCalories - target;

    String status;
    Color statusColor;
    String message;

    if (difference.abs() <= 100) {
      status = "parfait";
      statusColor = Colors.green;
      message = "✅ Excellent ! Vous êtes sur la bonne voie.";
    } else if (difference > 100 && difference <= 300) {
      status = "légèrement élevé";
      statusColor = Colors.orange;
      message = "⚠️ Légèrement au-dessus. Réduisez un peu les portions.";
    } else if (difference < -100 && difference >= -300) {
      status = "légèrement bas";
      statusColor = Colors.orange;
      message = "⚠️ Légèrement en dessous. Assurez-vous de manger suffisamment.";
    } else if (difference > 300) {
      status = "trop élevé";
      statusColor = Colors.red;
      message = "🔴 Trop de calories aujourd'hui ! Essayez des aliments plus légers.";
    } else {
      status = "trop bas";
      statusColor = Colors.red;
      message = "🔴 Pas assez de calories ! Votre corps a besoin d'énergie.";
    }

    return {
      'status': status,
      'color': statusColor,
      'message': message,
      'difference': difference,
      'target': target,
      'today': todayCalories,
    };
  }
}