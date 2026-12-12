import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import '../constants/stations_data.dart';
import '../models/station_model.dart';
import 'auth_service.dart';
import 'training_rounds_service.dart';

class LanguageProgress {
  final String level; // 'A1', 'A2', 'B1', 'B2', 'C1', 'C2'
  final int totalAnswered;
  final int totalCorrect;

  const LanguageProgress({
    required this.level,
    this.totalAnswered = 0,
    this.totalCorrect = 0,
  });

  factory LanguageProgress.fromJson(Map<String, dynamic> data) {
    return LanguageProgress(
      level: data['level']?.toString() ?? 'A1',
      totalAnswered: (data['totalAnswered'] as num?)?.toInt() ?? 0,
      totalCorrect: (data['totalCorrect'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'level': level,
      'totalAnswered': totalAnswered,
      'totalCorrect': totalCorrect,
    };
  }
}

class PromotionResult {
  final bool promoted;
  final String newLevel;
  final double successRate;
  final int recentCount;
  final int correctCount;
  final int totalAnswered;

  PromotionResult({
    required this.promoted,
    required this.newLevel,
    this.successRate = 0.0,
    this.recentCount = 0,
    this.correctCount = 0,
    this.totalAnswered = 0,
  });
}

class UserProgressService {
  static const List<String> levelOrder = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  static const int requiredCompletionsPerStation = 3;

  // جلب المحطات المكتملة بالكامل
  static Future<List<String>> getCompletedStations(String languageId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList('completed_stations_$languageId') ?? [];
  }

  // جلب عدد مرات إكمال محطة معينة (من 0 إلى 3)
  static Future<int> getStationCompletions(String languageId, String stationId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('station_count_${languageId}_$stationId') ?? 0;
  }

  // جلب خريطة كل المحطات المكتملة وعدد مراتها
  static Future<Map<String, int>> getAllStationCompletions(String languageId) async {
    final prefs = await SharedPreferences.getInstance();
    final allStations = StationsData.getStationsForLanguage(languageId);
    final Map<String, int> map = {};
    for (final s in allStations) {
      final count = prefs.getInt('station_count_${languageId}_${s.id}') ?? 0;
      map[s.id] = count;
    }
    return map;
  }

  // تسجيل إكمال جولة في محطة بنجاح (يزيد العداد 1 حتى totalRounds الخاص بالمحطة)
  // يعيد: هل تم ختم المحطة بالكامل؟
  static Future<bool> recordStationCompletion(String languageId, StationModel station) async {
    await TrainingRoundsService.loadLanguageRounds(languageId);
    final totalRounds = TrainingRoundsService.getTotalRounds(languageId, station.id);
    final prefs = await SharedPreferences.getInstance();
    final key = 'station_count_${languageId}_${station.id}';
    int current = prefs.getInt(key) ?? 0;
    current = (current + 1).clamp(0, totalRounds);
    await prefs.setInt(key, current);

    // إذا وصلت للحد المطلوب، نضيفها لقائمة المحطات المختومة إن لم تكن مضافة
    bool newlyCompleted = false;
    if (current >= totalRounds) {
      final completedList = prefs.getStringList('completed_stations_$languageId') ?? [];
      if (!completedList.contains(station.id)) {
        completedList.add(station.id);
        await prefs.setStringList('completed_stations_$languageId', completedList);
        newlyCompleted = true;
      }
    }

    // تحديث المستوى العام تلقائياً للغة بناءً على أبعد محطة مفتوحة
    await updateLanguageLevelBasedOnStations(languageId);

    // مزامنة التقدم الكامل (المستوى + المحطات + عدد الجولات) مع Firebase
    syncAllProgressToCloud();

    return newlyCompleted;
  }

  // تحديث مستوى المستخدم بناءً على محطات اللغة
  static Future<String> updateLanguageLevelBasedOnStations(String languageId) async {
    final prefs = await SharedPreferences.getInstance();
    final allStations = StationsData.getStationsForLanguage(languageId);
    final completedList = prefs.getStringList('completed_stations_$languageId') ?? [];

    String currentLevel = 'A1';
    if (allStations.isNotEmpty) {
      // البحث عن أول محطة مفتوحة لم تُختم بعد — مستواها هو المستوى الفعلي الحالي للمستخدم
      bool foundActive = false;
      for (int i = 0; i < allStations.length; i++) {
        final s = allStations[i];
        final isCompleted = completedList.contains(s.id);
        final isUnlocked = i == 0 || completedList.contains(allStations[i - 1].id);
        if (!isCompleted && isUnlocked) {
          currentLevel = s.level;
          foundActive = true;
          break;
        }
      }
      if (!foundActive) {
        // إذا خُتمت كل المحطات، نأخذ مستوى آخر محطة
        currentLevel = allStations.last.level;
      }
    }

    // نحفظ المستوى الجديد
    final currentProg = await getProgress(languageId);
    final updated = LanguageProgress(
      level: currentLevel,
      totalAnswered: currentProg.totalAnswered,
      totalCorrect: currentProg.totalCorrect,
    );
    await prefs.setString('lang_prog_$languageId', jsonEncode(updated.toJson()));
    return currentLevel;
  }

  // فحص هل المحطة مفتوحة:
  // المحطة الأولى دائماً مفتوحة، أو إذا كانت المحطة السابقة لها في الترتيب العام قد خُتمت 3 مرات (موجودة في completed_stations)
  static Future<bool> isStationUnlocked(String languageId, String stationId) async {
    final allStations = StationsData.getStationsForLanguage(languageId);
    final idx = allStations.indexWhere((s) => s.id == stationId);
    if (idx <= 0) return true;

    final prefs = await SharedPreferences.getInstance();
    final completed = prefs.getStringList('completed_stations_$languageId') ?? [];
    final prevStation = allStations[idx - 1];
    return completed.contains(prevStation.id);
  }

  // جلب إجمالي نقاط XP
  static Future<int> getXp() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_total_xp') ?? 0;
  }

  // إضافة نقاط XP جديدة وحفظها محلياً وسحابياً إذا كان مسجلاً
  static Future<int> addXp(int amount) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt('user_total_xp') ?? 0;
    final updated = current + amount;
    await prefs.setInt('user_total_xp', updated);

    // مزامنة نقاط XP مع Firebase Firestore مباشرة لتبقى محفوظة
    if (AuthService.instance.isSignedIn) {
      AuthService.instance.saveUserXp(updated);
    }

    return updated;
  }

  // جلب أيام الحماسة (Streak)
  static Future<int> getStreak() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_streak_days') ?? 1;
  }

  // تحديث الحماسة بناءً على تاريخ اليوم
  static Future<int> updateStreak() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final todayStr = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
    final lastActiveDate = prefs.getString('user_last_active_date');
    int currentStreak = prefs.getInt('user_streak_days') ?? 0;

    if (lastActiveDate == null) {
      currentStreak = 1;
    } else if (lastActiveDate != todayStr) {
      final lastDate = DateTime.tryParse(lastActiveDate);
      if (lastDate != null) {
        final diffDays = DateTime(now.year, now.month, now.day).difference(
          DateTime(lastDate.year, lastDate.month, lastDate.day),
        ).inDays;

        if (diffDays == 1) {
          currentStreak += 1;
        } else if (diffDays > 1) {
          currentStreak = 1;
        }
      } else {
        currentStreak = 1;
      }
    }

    await prefs.setString('user_last_active_date', todayStr);
    await prefs.setInt('user_streak_days', currentStreak);
    return currentStreak;
  }

  // جلب تقدم لغة
  static Future<LanguageProgress> getProgress(String languageId) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString('lang_prog_$languageId');
    if (jsonStr == null || jsonStr.isEmpty) {
      return const LanguageProgress(level: 'A1');
    }
    try {
      final map = jsonDecode(jsonStr) as Map<String, dynamic>;
      return LanguageProgress.fromJson(map);
    } catch (_) {
      return const LanguageProgress(level: 'A1');
    }
  }

  // تسجيل إجابة (XP وإحصائيات عامة فقط)
  static Future<void> recordAnswer({
    required String languageId,
    required bool isCorrect,
  }) async {
    final current = await getProgress(languageId);
    final updated = LanguageProgress(
      level: current.level,
      totalAnswered: current.totalAnswered + 1,
      totalCorrect: current.totalCorrect + (isCorrect ? 1 : 0),
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lang_prog_$languageId', jsonEncode(updated.toJson()));
  }

  // مزامنة المستوى مع فايربيس
  static Future<void> _syncLevelToCloud(String languageId, String level) async {
    if (!AuthService.instance.isSignedIn) return;
    try {
      final currentMap = await getAllSavedLevels();
      currentMap[languageId] = level;
      await AuthService.instance.saveUserLevels(currentMap);
    } catch (_) {}
  }

  // جلب كافة المستويات المحلية لكل اللغات
  static Future<Map<String, String>> getAllSavedLevels() async {
    final prefs = await SharedPreferences.getInstance();
    final Map<String, String> levels = {};
    for (final lang in AppConstants.languages) {
      final jsonStr = prefs.getString('lang_prog_${lang.id}');
      if (jsonStr != null && jsonStr.isNotEmpty) {
        try {
          final map = jsonDecode(jsonStr);
          levels[lang.id] = map['level']?.toString() ?? 'A1';
        } catch (_) {
          levels[lang.id] = 'A1';
        }
      } else {
        levels[lang.id] = 'A1';
      }
    }
    return levels;
  }

  // تطبيق المستويات المسترجعة من السحابة عند تسجيل الدخول
  // بحيث إذا كان المستوى B1، تبدأ محطات B1 من البداية وتُفتح تلقائياً
  // عبر اعتبار كافة محطات المستويات السابقة (A1, A2...) مكتملة
  static Future<void> restoreCloudLevels(Map<String, String> cloudLevels) async {
    final prefs = await SharedPreferences.getInstance();

    for (final entry in cloudLevels.entries) {
      final languageId = entry.key;
      final targetLevel = entry.value;

      final targetIdx = levelOrder.indexOf(targetLevel);
      if (targetIdx == -1) continue;

      // 1. تحديث تقدم اللغة للمستوى المسترجع
      final currentProg = await getProgress(languageId);
      final updatedProg = LanguageProgress(
        level: targetLevel,
        totalAnswered: currentProg.totalAnswered,
        totalCorrect: currentProg.totalCorrect,
      );
      await prefs.setString('lang_prog_$languageId', jsonEncode(updatedProg.toJson()));

      // 2. تصفير وإعادة بناء المحطات:
      // جميع محطات المستويات الأقل من المستوى المسترجع تكون مكتملة (تم ختمها 3/3)
      // بينما محطات المستوى المسترجع نفسه تبدأ من أول محطة (0 مرات)
      final allStations = StationsData.getStationsForLanguage(languageId);
      final List<String> completedList = [];

      await TrainingRoundsService.loadLanguageRounds(languageId);
      for (final station in allStations) {
        final stationLevelIdx = levelOrder.indexOf(station.level);
        if (stationLevelIdx < targetIdx) {
          // محطة سابقة -> مكتملة بالكامل
          completedList.add(station.id);
          final totalRounds = TrainingRoundsService.getTotalRounds(languageId, station.id);
          await prefs.setInt('station_count_${languageId}_${station.id}', totalRounds);
        } else {
          // محطة في المستوى الحالي أو أعلى -> تبدأ من الصفر
          await prefs.remove('station_count_${languageId}_${station.id}');
        }
      }

      await prefs.setStringList('completed_stations_$languageId', completedList);
    }
  }

  /// مزامنة التقدم الكامل (المستويات + XP + المحطات المكتملة + عدد جولات كل محطة) إلى Firebase
  static Future<void> syncAllProgressToCloud() async {
    if (!AuthService.instance.isSignedIn) return;
    final prefs = await SharedPreferences.getInstance();

    final levels = await getAllSavedLevels();
    final xp = await getXp();
    final Map<String, List<String>> completedStationsMap = {};
    final Map<String, Map<String, int>> stationCountsMap = {};

    for (final lang in AppConstants.languages) {
      final completed = prefs.getStringList('completed_stations_${lang.id}') ?? [];
      if (completed.isNotEmpty) {
        completedStationsMap[lang.id] = completed;
      }

      final allStations = StationsData.getStationsForLanguage(lang.id);
      final Map<String, int> counts = {};
      for (final s in allStations) {
        final c = prefs.getInt('station_count_${lang.id}_${s.id}') ?? 0;
        if (c > 0) {
          counts[s.id] = c;
        }
      }
      if (counts.isNotEmpty) {
        stationCountsMap[lang.id] = counts;
      }
    }

    await AuthService.instance.saveUserData(
      languageLevels: levels,
      xp: xp,
      completedStations: completedStationsMap,
      stationCounts: stationCountsMap,
    );
  }

  /// دمج ذكي للتقدم السحابي مع المحلي دون أي تراجع في المستوى أو المحطات أو الجولات
  static Future<void> mergeCloudProgress(Map<String, dynamic> cloudData) async {
    final prefs = await SharedPreferences.getInstance();

    // 1. دمج XP (الأكبر دائماً)
    if (cloudData['xp'] is num) {
      final cloudXp = (cloudData['xp'] as num).toInt();
      final localXp = await getXp();
      if (cloudXp > localXp) {
        await prefs.setInt('user_total_xp', cloudXp);
      }
    }

    final hasDetailedProgress =
        cloudData['completedStations'] is Map || cloudData['stationCounts'] is Map;

    if (hasDetailedProgress) {
      final rawCompleted = (cloudData['completedStations'] as Map?) ?? const {};
      final rawCounts = (cloudData['stationCounts'] as Map?) ?? const {};

      for (final lang in AppConstants.languages) {
        final langId = lang.id;

        // دمج المحطات المكتملة (اتحاد المحلي + السحابي)
        final localCompleted =
            (prefs.getStringList('completed_stations_$langId') ?? []).toSet();
        final cloudCompletedRaw = rawCompleted[langId];
        if (cloudCompletedRaw is List) {
          for (final id in cloudCompletedRaw) {
            localCompleted.add(id.toString());
          }
        }
        await prefs.setStringList(
          'completed_stations_$langId',
          localCompleted.toList(),
        );

        // دمج عدد الجولات لكل محطة (القيمة الأكبر دائماً)
        final cloudLangCounts = rawCounts[langId];
        if (cloudLangCounts is Map) {
          for (final entry in cloudLangCounts.entries) {
            final stationId = entry.key.toString();
            final cloudCount = (entry.value is num) ? (entry.value as num).toInt() : 0;
            final key = 'station_count_${langId}_$stationId';
            final localCount = prefs.getInt(key) ?? 0;
            if (cloudCount > localCount) {
              await prefs.setInt(key, cloudCount);
            }
          }
        }

        // إعادة حساب المستوى بدقة من المحطات المدمجة
        await updateLanguageLevelBasedOnStations(langId);
      }
    } else if (cloudData['levels'] is Map) {
      // توافق مع الحسابات القديمة التي تحتوي المستويات فقط: لا نتراجع عن المستوى المحلي الأعلى
      final rawLevels = cloudData['levels'] as Map;
      final Map<String, String> levelsToRestore = {};
      for (final entry in rawLevels.entries) {
        final langId = entry.key.toString();
        final cloudLevel = entry.value.toString();
        final localProg = await getProgress(langId);
        final cloudIdx = levelOrder.indexOf(cloudLevel);
        final localIdx = levelOrder.indexOf(localProg.level);
        if (cloudIdx > localIdx) {
          levelsToRestore[langId] = cloudLevel;
        }
      }
      if (levelsToRestore.isNotEmpty) {
        await restoreCloudLevels(levelsToRestore);
      }
    }

    // رفع النسخة المدمجة النهائية إلى السحابة لتتطابق تماماً
    await syncAllProgressToCloud();
  }
}
