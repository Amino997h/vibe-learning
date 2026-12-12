import 'dart:math';
import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../constants/stations_data.dart';
import '../services/user_service.dart';
import '../services/auth_service.dart';
import '../services/theme_provider.dart';
import '../services/locale_provider.dart';
import '../widgets/account_sheet.dart';
import 'language_map_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, LanguageProgress> _progressMap = {};
  Map<String, List<String>> _completedStationsMap = {};
  Map<String, Map<String, int>> _stationCountsMap = {};
  bool _isLoading = true;
  int _activeNavIndex = 0;
  int _streakDays = 1;
  int _totalXp = 0;
  var _authSubscription;

  @override
  void initState() {
    super.initState();
    _loadAllProgress();
    _authSubscription = AuthService.instance.authStateChanges.listen((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadAllProgress() async {
    final Map<String, LanguageProgress> map = {};
    final Map<String, List<String>> compMap = {};
    final Map<String, Map<String, int>> countsMap = {};
    for (final lang in AppConstants.languages) {
      await UserProgressService.updateLanguageLevelBasedOnStations(lang.id);
      map[lang.id] = await UserProgressService.getProgress(lang.id);
      final completed = await UserProgressService.getCompletedStations(lang.id);
      compMap[lang.id] = completed;
      final counts = await UserProgressService.getAllStationCompletions(lang.id);
      countsMap[lang.id] = counts;
    }
    final streak = await UserProgressService.getStreak();
    final xp = await UserProgressService.getXp();

    if (mounted) {
      setState(() {
        _progressMap = map;
        _completedStationsMap = compMap;
        _stationCountsMap = countsMap;
        _streakDays = streak;
        _totalXp = xp;
        _isLoading = false;
      });
    }
  }

  /// تحديد اللغة الأكثر تقدماً بدقة حسب القواعد:
  /// 1. أعلى مستوى (A1 < A2 < B1 < B2 < C1 < C2).
  /// 2. إذا تساوت المستويات: أكبر عدد محطات مختومة (completed stations).
  /// 3. إذا تساوت المحطات: مجموع عدد مرات إتمام المحطات (times completed).
  /// 4. إذا تساوت تماماً: اختيار عشوائي ثابت لكل تشغيل لمنح تنوع متوازن.
  LanguageInfo _getMostAdvancedLanguage() {
    final allLangs = List<LanguageInfo>.from(AppConstants.languages);
    if (allLangs.isEmpty) return AppConstants.languages.first;

    const levelRank = {'A1': 1, 'A2': 2, 'B1': 3, 'B2': 4, 'C1': 5, 'C2': 6};

    allLangs.sort((a, b) {
      final progA = _progressMap[a.id] ?? const LanguageProgress(level: 'A1');
      final progB = _progressMap[b.id] ?? const LanguageProgress(level: 'A1');

      // 1. فحص رتبة المستوى
      final rankA = levelRank[progA.level] ?? 1;
      final rankB = levelRank[progB.level] ?? 1;
      if (rankA != rankB) {
        return rankB.compareTo(rankA); // تنازلي (الأعلى أولاً)
      }

      // 2. فحص عدد المحطات المختومة
      final completedA = _completedStationsMap[a.id]?.length ?? 0;
      final completedB = _completedStationsMap[b.id]?.length ?? 0;
      if (completedA != completedB) {
        return completedB.compareTo(completedA);
      }

      // 3. فحص مجموع مرات ختم المحطات (Station Completion Counts)
      final totalCompletionsA = _stationCountsMap[a.id]?.values.fold<int>(0, (prev, e) => prev + e) ?? 0;
      final totalCompletionsB = _stationCountsMap[b.id]?.values.fold<int>(0, (prev, e) => prev + e) ?? 0;
      if (totalCompletionsA != totalCompletionsB) {
        return totalCompletionsB.compareTo(totalCompletionsA);
      }

      return 0; // متساويان تماماً
    });

    // جلب أعلى مجموعة متساوية في القمة
    final topLang = allLangs.first;
    final topProg = _progressMap[topLang.id] ?? const LanguageProgress(level: 'A1');
    final topRank = levelRank[topProg.level] ?? 1;
    final topCompleted = _completedStationsMap[topLang.id]?.length ?? 0;
    final topTotalCounts = _stationCountsMap[topLang.id]?.values.fold<int>(0, (prev, e) => prev + e) ?? 0;

    final tiedLangs = allLangs.where((l) {
      final p = _progressMap[l.id] ?? const LanguageProgress(level: 'A1');
      final r = levelRank[p.level] ?? 1;
      final c = _completedStationsMap[l.id]?.length ?? 0;
      final t = _stationCountsMap[l.id]?.values.fold<int>(0, (prev, e) => prev + e) ?? 0;
      return r == topRank && c == topCompleted && t == topTotalCounts;
    }).toList();

    if (tiedLangs.length > 1) {
      // اختيار عشوائي في حال التساوي التام
      final rand = Random();
      return tiedLangs[rand.nextInt(tiedLangs.length)];
    }

    return topLang;
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = ThemeProvider.of(context);
    final locale = LocaleProvider.of(context);
    final palette = themeProvider.palette;
    final isDark = themeProvider.isDark;

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        backgroundColor: palette.background,
        bottomNavigationBar: _buildBottomNav(palette),
        body: SafeArea(
          bottom: false,
          child: _isLoading
              ? Center(
                  child: CircularProgressIndicator(color: palette.brandPink),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 1. الترويسة العلوية مع زر التبديل بين النهاري والليلي
                      _buildHeader(themeProvider, palette),
                      const SizedBox(height: 22),

                      // 2. قسم تابع التعلّم (إذا كان بايثون أو أول لغة نشطة)
                      _buildContinueCard(palette, isDark),
                      const SizedBox(height: 18),

                      // 3. شبكة بطاقات اللغات
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: AppConstants.languages.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12.0,
                          mainAxisSpacing: 12.0,
                          childAspectRatio: 0.88,
                        ),
                        itemBuilder: (context, index) {
                          final lang = AppConstants.languages[index];
                          final progress = _progressMap[lang.id] ?? const LanguageProgress(level: 'A1');
                          return _buildLanguageCard(lang, progress, palette, isDark);
                        },
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  // 1. الترويسة (Header): الشعار الجديد المفرغ للتطبيق بدون خلفية بيضاء مع الأزرار
  Widget _buildHeader(ThemeProvider themeProvider, AppPalette palette) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // شعار التطبيق الجديد المفرغ (الحرباء بالنظارة بدون أي خلفية)
        Image.asset(
          'assets/images/chameleon_logo_transparent.png',
          width: 48,
          height: 48,
          fit: BoxFit.contain,
        ),

        // إحصائيات السلسلة و XP وزر تبديل الوضع واللغة
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // زر تبديل اللغة (عربي / إنجليزي)
            InkWell(
              onTap: () => LocaleProvider.of(context).toggleLocale(),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: palette.cardBg,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: palette.border, width: 1.5),
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.language_rounded,
                      color: palette.isDark ? palette.brandLightPink : palette.brandDarkPink,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      LocaleProvider.of(context).isEnglish ? 'AR' : 'EN',
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        color: palette.isDark ? palette.brandLightPink : palette.brandDarkPink,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),

            // زر تبديل الوضع (نهاري / ليلي)
            InkWell(
              onTap: () => themeProvider.toggleTheme(),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                height: 36,
                width: 36,
                decoration: BoxDecoration(
                  color: palette.cardBg,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: palette.border, width: 1.5),
                ),
                alignment: Alignment.center,
                child: Icon(
                  themeProvider.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                  color: themeProvider.isDark ? palette.xpYellow : palette.brandDarkPink,
                  size: 18,
                ),
              ),
            ),
            const SizedBox(width: 6),

            // السلسلة (Fire)
            Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 9),
              decoration: BoxDecoration(
                color: palette.cardBg,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: palette.border, width: 1.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.local_fire_department_rounded,
                    color: palette.xpYellow,
                    size: 18,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$_streakDays',
                    style: TextStyle(
                      color: palette.isDark ? palette.xpYellow : const Color(0xFFB45309),
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),

            // XP (Lightning - أزرق سماوي أهدأ وأدكن بدون لمعان)
            Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: palette.cardBg,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: palette.border,
                  width: 1.5,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.bolt_rounded,
                    color: Color(0xFF0284C7), // أزرق سماوي داكن ومريح
                    size: 19,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$_totalXp',
                    style: TextStyle(
                      color: palette.isDark ? const Color(0xFF38BDF8) : const Color(0xFF0369A1),
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // 2. بطاقة "تابع التعلّم" العريضة المميزة في التصميم (تحدد ديناميكياً أكثر لغة متقدم فيها)
  Widget _buildContinueCard(AppPalette palette, bool isDark) {
    final activeLang = _getMostAdvancedLanguage();
    final progress = _progressMap[activeLang.id] ?? const LanguageProgress(level: 'A1');
    final completedStationIds = _completedStationsMap[activeLang.id] ?? [];
    
    // محطات المستوى الحالي فقط
    final levelStations = StationsData.getStationsForLanguageAndLevel(activeLang.id, progress.level);
    final totalInLevel = levelStations.length;
    final completedInLevel = levelStations.where((s) => completedStationIds.contains(s.id)).length;
    final remainingInLevel = (totalInLevel - completedInLevel).clamp(0, totalInLevel);
    final pctInLevel = totalInLevel > 0 ? (completedInLevel / totalInLevel).clamp(0.0, 1.0) : 0.0;

    final cardBg = isDark ? const Color(0xFF1D263B) : const Color(0xFFE3EDFF);
    final textColor = isDark ? const Color(0xFFB0D0FF) : const Color(0xFF1B3F85);
    final accentColor = isDark ? const Color(0xFF6EA8FF) : const Color(0xFF2455A8);

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(30),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              // Circular progress للمستوى الحالي
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 76,
                    height: 76,
                    child: CircularProgressIndicator(
                      value: pctInLevel.clamp(0.05, 1.0),
                      strokeWidth: 8,
                      backgroundColor: Colors.white.withValues(alpha: isDark ? 0.15 : 0.6),
                      valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                    ),
                  ),
                  Text(
                    '${(pctInLevel * 100).toInt()}%',
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: textColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      activeLang.name,
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: isDark ? 0.12 : 0.9),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            LocaleProvider.of(context).t(
                              'المستوى ${progress.level}',
                              'Level ${progress.level}',
                            ),
                            style: TextStyle(
                              color: textColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      remainingInLevel == 0
                          ? LocaleProvider.of(context).t(
                              'ختمت كل محطات المستوى ${progress.level}!',
                              'Completed all ${progress.level} stations!',
                            )
                          : LocaleProvider.of(context).t(
                              'بقي $remainingInLevel من أصل $totalInLevel لختم المستوى ${progress.level}',
                              '$remainingInLevel of $totalInLevel left for ${progress.level}',
                            ),
                      style: TextStyle(
                        color: textColor.withValues(alpha: 0.8),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => LanguageMapScreen(
                      language: activeLang,
                    ),
                  ),
                );
                _loadAllProgress();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: palette.brandPink,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                LocaleProvider.of(context).t('تابع التعلّم', 'Continue'),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 4. بطاقة اللغة في الشبكة
  Widget _buildLanguageCard(
    LanguageInfo lang,
    LanguageProgress progress,
    AppPalette palette,
    bool isDark,
  ) {
    final completedStationIds = _completedStationsMap[lang.id] ?? [];
    
    // محطات المستوى الحالي للغة
    final levelStations = StationsData.getStationsForLanguageAndLevel(lang.id, progress.level);
    final totalInLevel = levelStations.length;
    final completedInLevel = levelStations.where((s) => completedStationIds.contains(s.id)).length;
    final remainingInLevel = (totalInLevel - completedInLevel).clamp(0, totalInLevel);
    final pctInLevel = totalInLevel > 0 ? (completedInLevel / totalInLevel).clamp(0.0, 1.0) : 0.0;

    final tintColor = Color(lang.getTint(isDark));
    final fgColor = Color(lang.getFg(isDark));

    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => LanguageMapScreen(
              language: lang,
            ),
          ),
        );
        _loadAllProgress();
      },
      child: Container(
        decoration: BoxDecoration(
          color: palette.cardBg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: palette.border, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: isDark ? const Color(0xFF2A2433) : palette.border.withValues(alpha: 0.6),
              offset: const Offset(0, 3),
              blurRadius: 0,
            ),
          ],
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Top row: Mono code badge + Level badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: tintColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    lang.mono,
                    style: TextStyle(
                      color: fgColor,
                      fontFamily: 'JetBrains Mono',
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: palette.isDark
                        ? palette.brandPink.withValues(alpha: 0.16)
                        : palette.borderSubtle,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    progress.level,
                    style: TextStyle(
                      color: palette.isDark ? palette.brandLightPink : palette.brandDarkPink,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),

            // Language Name
            Text(
              lang.name,
              textAlign: TextAlign.left,
              style: TextStyle(
                color: palette.textMain,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),

            // Progress bar and stats
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Track
                Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: palette.isDark ? palette.border : palette.borderSubtle,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: pctInLevel,
                    child: Container(
                      decoration: BoxDecoration(
                        color: palette.brandPink,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      remainingInLevel == 0
                          ? LocaleProvider.of(context).t('مكتمل 🏆', 'Done 🏆')
                          : LocaleProvider.of(context).t('بقي $remainingInLevel محطات', '$remainingInLevel left'),
                      style: TextStyle(
                        color: remainingInLevel == 0 ? palette.successText : palette.textMuted,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${(pctInLevel * 100).toInt()}%',
                      style: TextStyle(
                        color: palette.isDark ? palette.brandLightPink : palette.brandDarkPink,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 5. شريط التنقل السفلي (أيقونتان فقط: تعلّم و حسابي) مع دعم كامل للـ Safe Area
  Widget _buildBottomNav(AppPalette palette) {
    return Container(
      decoration: BoxDecoration(
        color: palette.cardBg,
        border: Border(
          top: BorderSide(color: palette.border, width: 1.5),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 65,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNavItem(0, LocaleProvider.of(context).t('تعلّم', 'Learn'), Icons.home_rounded, palette),
              _buildNavItem(1, LocaleProvider.of(context).t('حسابي', 'Profile'), Icons.person_rounded, palette),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, String label, IconData icon, AppPalette palette) {
    final isSelected = _activeNavIndex == index;
    final color = isSelected
        ? (palette.isDark ? palette.brandLightPink : palette.brandDarkPink)
        : palette.textMuted;

    // التحقق من وجود صورة حساب Google إذا كان العنصر هو الملف الشخصي / حسابي
    final currentUser = AuthService.instance.currentUser;
    final userPhotoUrl = (index == 1 && currentUser != null) ? currentUser.photoURL : null;

    return InkWell(
      onTap: () {
        if (index == 1) {
          // تبويب حسابي يفتح مباشرة نافذة الحساب السحابي الأنيقة وتسجيل الدخول
          AccountSheet.show(context, _loadAllProgress);
        } else {
          setState(() => _activeNavIndex = index);
        }
      },
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (userPhotoUrl != null && userPhotoUrl.isNotEmpty)
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected
                        ? (palette.isDark ? palette.brandLightPink : palette.brandDarkPink)
                        : palette.border,
                    width: 2,
                  ),
                ),
                child: ClipOval(
                  child: Image.network(
                    userPhotoUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Icon(icon, color: color, size: 26),
                  ),
                ),
              )
            else
              Icon(icon, color: color, size: 26),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
