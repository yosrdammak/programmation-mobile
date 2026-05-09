// lib/services/sound_service.dart
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

class SoundService {
  static final AudioPlayer _player = AudioPlayer();

  static Future<void> playScanSuccess() async {
    try {
      await _player.play(AssetSource('sounds/scan_success.mp3'));
    } catch (e) {
      print('🔇 Son non disponible: $e');
      HapticFeedback.mediumImpact();
    }
  }

  static Future<void> playScanError() async {
    try {
      await _player.play(AssetSource('sounds/scan_error.mp3'));
    } catch (e) {
      print('🔇 Son non disponible: $e');
      HapticFeedback.heavyImpact();
    }
  }

  static Future<void> playWaterDrop() async {
    try {
      await _player.play(AssetSource('sounds/water_drop.mp3'));
    } catch (e) {
      print('🔇 Son non disponible: $e');
      HapticFeedback.lightImpact();
    }
  }

  static Future<void> playAchievement() async {
    try {
      await _player.play(AssetSource('sounds/achievement.mp3'));
    } catch (e) {
      print('🔇 Son non disponible: $e');
      HapticFeedback.heavyImpact();
    }
  }

  static Future<void> playClick() async {
    try {
      await _player.play(AssetSource('sounds/click.mp3'));
    } catch (e) {
      print('🔇 Son non disponible: $e');
      HapticFeedback.selectionClick();
    }
  }
}