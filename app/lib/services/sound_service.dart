import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class SoundService {
  static final AudioPlayer _correctPlayer = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
  static final AudioPlayer _wrongPlayer = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
  static final AudioPlayer _popPlayer = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
  static final AudioPlayer _victoryPlayer = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
  static final AudioPlayer _levelUpPlayer = AudioPlayer()..setReleaseMode(ReleaseMode.stop);

  static bool isMuted = false;

  /// تهيئة الكاش المسبق لتشغيل فوري 0 تأخير
  static void init() {
    try {
      _correctPlayer.setSource(AssetSource('audio/correct_ding.wav'));
      _wrongPlayer.setSource(AssetSource('audio/wrong_boop.wav'));
      _popPlayer.setSource(AssetSource('audio/bubble_pop.wav'));
      _victoryPlayer.setSource(AssetSource('audio/station_victory.wav'));
      _levelUpPlayer.setSource(AssetSource('audio/level_up.wav'));
    } catch (e) {
      debugPrint('SoundService init error: $e');
    }
  }

  /// صوت الإجابة الصحيحة
  static Future<void> playCorrect() async {
    if (isMuted) return;
    try {
      await _correctPlayer.stop();
      await _correctPlayer.play(AssetSource('audio/correct_ding.wav'));
    } catch (_) {}
  }

  /// صوت الإجابة الخاطئة اللطيف
  static Future<void> playWrong() async {
    if (isMuted) return;
    try {
      await _wrongPlayer.stop();
      await _wrongPlayer.play(AssetSource('audio/wrong_boop.wav'));
    } catch (_) {}
  }

  /// صوت النقر ولمس الخيارات
  static Future<void> playPop() async {
    if (isMuted) return;
    try {
      await _popPlayer.stop();
      await _popPlayer.play(AssetSource('audio/bubble_pop.wav'));
    } catch (_) {}
  }

  /// صوت ختم المحطة والانتصار
  static Future<void> playVictory() async {
    if (isMuted) return;
    try {
      await _victoryPlayer.stop();
      await _victoryPlayer.play(AssetSource('audio/station_victory.wav'));
    } catch (_) {}
  }

  /// صوت الترقية لمستوى أعلى
  static Future<void> playLevelUp() async {
    if (isMuted) return;
    try {
      await _levelUpPlayer.stop();
      await _levelUpPlayer.play(AssetSource('audio/level_up.wav'));
    } catch (_) {}
  }
}
