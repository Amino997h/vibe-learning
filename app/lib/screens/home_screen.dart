import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../constants/stations_data.dart';
import '../services/user_service.dart';
import '../services/theme_provider.dart';
import '../services/auth_service.dart';
import '../widgets/vl_logo_widget.dart';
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
  bool _isLoading = true;
  int _activeNavIndex = 0;
  int _streakDays = 1;
  int _totalXp = 0;

  @override
  void initState() {
    super.initState();
    _loadAllProgress();
  }

  Future<void> _loadAllProgress() async {
    final Map<String, LanguageProgress> map = {};
    final Map<String, List<String>> compMap = {};
    for (final lang in AppConstants.languages) {
      map[lang.id] = await UserProgressService.getProgress(lang.id);
      final completed = await UserProgressService.getCompletedStations(lang.id);
      compMap[lang.id] = completed;
    }
    final streak = await UserProgressService.getStreak();
    final xp = await UserProgressService.getXp();

    if (mounted) {
      setState(() {
        _progressMap = map;
        _completedStationsMap = compMap;
        _streakDays = streak;
        _totalXp = xp;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = ThemeProvider.of(context);
    final palette = themeProvider.palette;
    final isDark = themeProvider.isDark;

    return Directionality(
      textDirection: TextDirection.rtl,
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
                      const SizedBox(height: 22),

                      // 4. عنوان القسم
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            'لغات أخرى',
                            style: TextStyle(
                              color: palette.textMain,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '${AppConstants.languages.length} لغات',
                            style: TextStyle(
                              color: palette.textMuted,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // 5. شبكة بطاقات اللغات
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

  // 1. الترويسة (Header): الشعار الجديد الموحد بالخلفية البيضاء مع اسم التطبيق والأزرار
  Widget _buildHeader(ThemeProvider themeProvider, AppPalette palette) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // الشعار الجديد بالخلفية البيضاء واسم التطبيق
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const VlLogoWidget(
              size: 38,
              borderRadius: 11,
              withWhiteBackground: true,
            ),
            const SizedBox(width: 8),
            Text(
              'VL',
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 21,
                fontWeight: FontWeight.w900,
                color: palette.brandPink,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),

        // إحصائيات السلسلة و XP وزر تبديل الوضع والحساب
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // زر الحساب / تسجيل الدخول السحابي
            InkWell(
              onTap: () => AccountSheet.show(context, _loadAllProgress),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                height: 36,
                width: 36,
                decoration: BoxDecoration(
                  color: palette.cardBg,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: AuthService.instance.isSignedIn ? palette.success : palette.border,
                    width: 1.5,
                  ),
                ),
                alignment: Alignment.center,
                child: AuthService.instance.isSignedIn && AuthService.instance.currentUser?.photoURL != null
                    ? ClipOval(
                        child: Image.network(
                          AuthService.instance.currentUser!.photoURL!,
                          width: 32,
                          height: 32,
                          fit: BoxFit.cover,
                        ),
                      )
                    : Icon(
                        AuthService.instance.isSignedIn ? Icons.cloud_done_rounded : Icons.cloud_queue_rounded,
                        color: AuthService.instance.isSignedIn ? palette.success : palette.textMuted,
                        size: 18,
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

            // XP (Lightning)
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
                    Icons.bolt_rounded,
                    color: palette.isDark ? palette.brandLightPink : palette.brandDarkPink,
                    size: 18,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$_totalXp',
                    style: TextStyle(
                      color: palette.isDark ? palette.brandLightPink : palette.brandDarkPink,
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

  // 2. بطاقة "تابع التعلّم" العريضة المميزة في التصميم
  Widget _buildContinueCard(AppPalette palette, bool isDark) {
    final python = AppConstants.languages.first;
    final progress = _progressMap[python.id] ?? const LanguageProgress(level: 'A1');
    final completedStationIds = _completedStationsMap[python.id] ?? [];
    
    // محطات المستوى الحالي فقط
    final levelStations = StationsData.getStationsForLanguageAndLevel(python.id, progress.level);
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
                      'Python',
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
                            'المستوى ${progress.level}',
                            style: TextStyle(
                              color: textColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: isDark ? 0.12 : 0.9),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            remainingInLevel == 0 ? 'مكتمل 🏆' : 'بقي $remainingInLevel محطات',
                            style: TextStyle(
                              color: remainingInLevel == 0 ? palette.successText : palette.brandDarkPink,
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
                          ? 'ختمت كل محطات المستوى ${progress.level}!'
                          : 'بقي $remainingInLevel من أصل $totalInLevel لختم المستوى ${progress.level}',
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
                      language: python,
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
              child: const Text(
                'تابع التعلّم',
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
                      remainingInLevel == 0 ? 'مكتمل 🏆' : 'بقي $remainingInLevel محطات',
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

  // 5. شريط التنقل السفلي
  Widget _buildBottomNav(AppPalette palette) {
    return Container(
      height: 88,
      decoration: BoxDecoration(
        color: palette.cardBg,
        border: Border(
          top: BorderSide(color: palette.border, width: 1.5),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(0, 'تعلّم', Icons.home_rounded, palette),
          _buildNavItem(1, 'تدرّب', Icons.adjust_rounded, palette),
          _buildNavItem(2, 'الترتيب', Icons.emoji_events_rounded, palette),
          _buildNavItem(3, 'حسابي', Icons.person_rounded, palette),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, String label, IconData icon, AppPalette palette) {
    final isSelected = _activeNavIndex == index;
    final color = isSelected
        ? (palette.isDark ? palette.brandLightPink : palette.brandDarkPink)
        : palette.textMuted;

    return InkWell(
      onTap: () {
        if (index == 3) {
          // تبويب حسابي يفتح مباشرة واجهة الحساب السحابي الأنيقة
          AccountSheet.show(context, _loadAllProgress);
        } else {
          setState(() => _activeNavIndex = index);
        }
      },
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 4),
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
