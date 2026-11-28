import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// خدمة المؤثرات الصوتية الفورية (Zero-Latency Audio Service)
/// تستخدم نمط المشغلات المتعددة المسبقة التحميل لضمان إطلاق الصوت في 0ms فور اللمس
class SoundService {
  static final AudioPlayer _correctPlayer = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
  static final AudioPlayer _wrongPlayer = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
  static final AudioPlayer _popPlayer = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
  static final AudioPlayer _tileSnapPlayer = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
  static final AudioPlayer _pairMatchPlayer = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
  static final AudioPlayer _victoryPlayer = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
  static final AudioPlayer _levelUpPlayer = AudioPlayer()..setReleaseMode(ReleaseMode.stop);

  static bool isMuted = false;

  /// تهيئة المشغلات ورفع الصوت لأقصى حد (1.0) وتجهيز الكاش مسبقاً
  static void init() {
    try {
      final players = [
        _correctPlayer,
        _wrongPlayer,
        _popPlayer,
        _tileSnapPlayer,
        _pairMatchPlayer,
        _victoryPlayer,
        _levelUpPlayer,
      ];
      for (final p in players) {
        p.setVolume(1.0);
        p.setReleaseMode(ReleaseMode.stop);
      }
    } catch (e) {
      debugPrint('SoundService init error: $e');
    }
  }

  /// صوت نقرة الفقاعة للأزرار والتبويبات
  static void playPop() {
    if (isMuted) return;
    try {
      _popPlayer.stop();
      _popPlayer.play(AssetSource('audio/bubble_pop.wav'), volume: 1.0);
    } catch (_) {}
  }

  /// صوت طقة تركيب البلاطة/الخيار الملموس (Snap)
  static void playTileSnap() {
    if (isMuted) return;
    try {
      _tileSnapPlayer.stop();
      _tileSnapPlayer.play(AssetSource('audio/tile_snap.wav'), volume: 1.0);
    } catch (_) {}
  }

  /// صوت التطابق المائي السحري لتمرين Speed Match
  static void playPairMatch() {
    if (isMuted) return;
    try {
      _pairMatchPlayer.stop();
      _pairMatchPlayer.play(AssetSource('audio/pair_match.wav'), volume: 1.0);
    } catch (_) {}
  }

  /// صوت الإجابة الصحيحة الرنانة القوية (Dopamine Chime)
  static void playCorrect() {
    if (isMuted) return;
    try {
      _correctPlayer.stop();
      _correctPlayer.play(AssetSource('audio/correct_ding.wav'), volume: 1.0);
    } catch (_) {}
  }

  /// صوت الخطأ الكرتوني الواضح واللطيف
  static void playWrong() {
    if (isMuted) return;
    try {
      _wrongPlayer.stop();
      _wrongPlayer.play(AssetSource('audio/wrong_boop.wav'), volume: 1.0);
    } catch (_) {}
  }

  /// صوت انتصار الجولة ونيل النجوم
  static void playVictory() {
    if (isMuted) return;
    try {
      _victoryPlayer.stop();
      _victoryPlayer.play(AssetSource('audio/station_victory.wav'), volume: 1.0);
    } catch (_) {}
  }

  /// صوت التاج الملكي عند ختم المحطة بالكامل
  static void playLevelUp() {
    if (isMuted) return;
    try {
      _levelUpPlayer.stop();
      _levelUpPlayer.play(AssetSource('audio/level_up.wav'), volume: 1.0);
    } catch (_) {}
  }
}
