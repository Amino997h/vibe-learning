import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class SoundService {
  // استخدام AudioContext مخصص بوضع Soundpool (أداء منخفض الكمون/Zero-Latency للألعاب والمؤثرات السريعة)
  static final AudioPlayer _correctPlayer = AudioPlayer(playerId: 'correct_player');
  static final AudioPlayer _wrongPlayer = AudioPlayer(playerId: 'wrong_player');
  static final AudioPlayer _popPlayer = AudioPlayer(playerId: 'pop_player');
  static final AudioPlayer _victoryPlayer = AudioPlayer(playerId: 'victory_player');
  static final AudioPlayer _levelUpPlayer = AudioPlayer(playerId: 'level_up_player');

  static bool isMuted = false;
  static bool _initialized = false;

  /// تهيئة الكاش المسبق وتطبيق Soundpool على Android لتشغيل فوري 0ms تأخير
  static Future<void> init() async {
    if (_initialized) return;
    try {
      final AudioContext audioContext = AudioContext(
        android: const AudioContextAndroid(
          isSpeakerphoneOn: false,
          stayAwake: false,
          contentType: AndroidContentType.sonification,
          usageType: AndroidUsageType.assistanceSonification,
          audioFocus: AndroidAudioFocus.none,
          audioMode: AndroidAudioMode.normal,
        ),
        iOS: AudioContextIOS(
          category: AVAudioSessionCategory.ambient,
          options: const {
            AVAudioSessionOptions.mixWithOthers,
          },
        ),
      );

      AudioPlayer.global.setAudioContext(audioContext);

      // تجهيز المشغلات وضبط وضع التوقف دون تأخير إطلاق
      for (final player in [_correctPlayer, _wrongPlayer, _popPlayer, _victoryPlayer, _levelUpPlayer]) {
        player.setReleaseMode(ReleaseMode.stop);
      }

      // تحميل المصادر مسبقاً في الذاكرة (Pre-cache)
      await Future.wait([
        _correctPlayer.setSource(AssetSource('audio/correct_ding.wav')),
        _wrongPlayer.setSource(AssetSource('audio/wrong_boop.wav')),
        _popPlayer.setSource(AssetSource('audio/bubble_pop.wav')),
        _victoryPlayer.setSource(AssetSource('audio/station_victory.wav')),
        _levelUpPlayer.setSource(AssetSource('audio/level_up.wav')),
      ]);

      _initialized = true;
    } catch (e) {
      debugPrint('SoundService init error: $e');
    }
  }

  /// صوت الإجابة الصحيحة الفوري
  static void playCorrect() {
    if (isMuted) return;
    try {
      _correctPlayer.seek(Duration.zero);
      _correctPlayer.resume();
    } catch (_) {
      _correctPlayer.play(AssetSource('audio/correct_ding.wav'));
    }
  }

  /// صوت الإجابة الخاطئة اللطيف الفوري
  static void playWrong() {
    if (isMuted) return;
    try {
      _wrongPlayer.seek(Duration.zero);
      _wrongPlayer.resume();
    } catch (_) {
      _wrongPlayer.play(AssetSource('audio/wrong_boop.wav'));
    }
  }

  /// صوت النقر ولمس الخيارات اللحظي (0ms)
  static void playPop() {
    if (isMuted) return;
    try {
      _popPlayer.seek(Duration.zero);
      _popPlayer.resume();
    } catch (_) {
      _popPlayer.play(AssetSource('audio/bubble_pop.wav'));
    }
  }

  /// صوت ختم المحطة والانتصار
  static void playVictory() {
    if (isMuted) return;
    try {
      _victoryPlayer.seek(Duration.zero);
      _victoryPlayer.resume();
    } catch (_) {
      _victoryPlayer.play(AssetSource('audio/station_victory.wav'));
    }
  }

  /// صوت الترقية لمستوى أعلى
  static void playLevelUp() {
    if (isMuted) return;
    try {
      _levelUpPlayer.seek(Duration.zero);
      _levelUpPlayer.resume();
    } catch (_) {
      _levelUpPlayer.play(AssetSource('audio/level_up.wav'));
    }
  }
}
