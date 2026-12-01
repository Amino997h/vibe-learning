import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../constants/stations_data.dart';
import '../models/station_model.dart';
import '../services/user_service.dart';
import '../services/theme_provider.dart';
import '../services/training_rounds_service.dart';
import 'lesson_screen.dart';
import 'daily_challenge_screen.dart';

class LanguageMapScreen extends StatefulWidget {
  final LanguageInfo language;

  const LanguageMapScreen({
    super.key,
    required this.language,
  });

  @override
  State<LanguageMapScreen> createState() => _LanguageMapScreenState();
}

class _LanguageMapScreenState extends State<LanguageMapScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = true;
  List<String> _completedStationIds = [];
  Map<String, int> _stationCompletions = {};
  List<StationModel> _allStations = [];
  int _activeStationIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadProgressAndStations();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadProgressAndStations() async {
    setState(() => _isLoading = true);

    await TrainingRoundsService.loadLanguageRounds(widget.language.id);
    final stations = StationsData.getStationsForLanguage(widget.language.id);
    final completed = await UserProgressService.getCompletedStations(widget.language.id);
    final completions = await UserProgressService.getAllStationCompletions(widget.language.id);

    // تحديد أين يقف المستخدم حالياً (أول محطة غير مكتملة 3 مرات ومفتوحة)
    int activeIdx = 0;
    for (int i = 0; i < stations.length; i++) {
      final s = stations[i];
      final isCompleted = completed.contains(s.id);
      if (!isCompleted) {
        activeIdx = i;
        break;
      }
      if (i == stations.length - 1) {
        activeIdx = i; // ختم كل المحطات
      }
    }

    if (mounted) {
      setState(() {
        _allStations = stations;
        _completedStationIds = completed;
        _stationCompletions = completions;
        _activeStationIndex = activeIdx;
        _isLoading = false;
      });

      // التمرير التلقائي السلس إلى المحطة الحالية مباشرة أمام المستخدم
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToActiveStation();
      });
    }
  }

  void _scrollToActiveStation() {
    if (!_scrollController.hasClients || _allStations.isEmpty) return;
    // تقدير ارتفاع كل محطة مع الفواصل والترويسات بنحو 165 بكسل
    final targetOffset = (_activeStationIndex * 155.0) - 100.0;
    final clampedOffset = targetOffset.clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );

    _scrollController.animateTo(
      clampedOffset,
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
    );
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
        appBar: AppBar(
          backgroundColor: palette.cardBg,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios_new_rounded, color: palette.textMain),
            onPressed: () => Navigator.pop(context),
          ),
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: palette.brandPink.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  widget.language.mono,
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontWeight: FontWeight.w800,
                    color: palette.brandPink,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                widget.language.name,
                style: TextStyle(
                  color: palette.textMain,
                  fontWeight: FontWeight.w800,
                  fontSize: 19,
                ),
              ),
            ],
          ),
          centerTitle: true,
          actions: [
            // زر التحدي اليومي البرمجي لكتابة الكود باليد
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Center(
                child: InkWell(
                  onTap: () {
                    if (_allStations.isEmpty) return;
                    final currentStation = (_activeStationIndex >= 0 && _activeStationIndex < _allStations.length)
                        ? _allStations[_activeStationIndex]
                        : _allStations.first;
                    final completedStations = _allStations
                        .where((s) => _completedStationIds.contains(s.id))
                        .toList();

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DailyChallengeScreen(
                          language: widget.language,
                          levelKey: currentStation.level,
                          completedStations: completedStations,
                          currentStation: currentStation,
                        ),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: palette.brandPink.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: palette.brandPink, width: 1.5),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.code_rounded, color: palette.brandPink, size: 18),
                        const SizedBox(width: 4),
                        Text(
                          'تمرّن على الكود',
                          style: TextStyle(
                            color: palette.brandPink,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        body: _isLoading
            ? Center(child: CircularProgressIndicator(color: palette.brandPink))
            : RefreshIndicator(
                onRefresh: _loadProgressAndStations,
                color: palette.brandPink,
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 80),
                  itemCount: _allStations.length,
                  itemBuilder: (context, index) {
                    final station = _allStations[index];
                    final isCompleted = _completedStationIds.contains(station.id);
                    final completions = _stationCompletions[station.id] ?? 0;

                    // المحطة مفتوحة إذا كانت الأولى أو المحطة السابقة لها خُتمت بالكامل
                    final bool isUnlocked;
                    if (index == 0) {
                      isUnlocked = true;
                    } else {
                      final prevStation = _allStations[index - 1];
                      isUnlocked = _completedStationIds.contains(prevStation.id);
                    }

                    final isCurrentActive = index == _activeStationIndex;

                    // هل يجب عرض ترويسة انتقال لمستوى جديد (مثل A1 -> A2)
                    final bool showLevelHeader = (index == 0) ||
                        (station.level != _allStations[index - 1].level);

                    return Column(
                      children: [
                        if (showLevelHeader)
                          _buildLevelSeparator(station.level, palette, isDark),
                        _buildStationNode(
                          station: station,
                          globalIndex: index,
                          totalStations: _allStations.length,
                          completions: completions,
                          isCompleted: isCompleted,
                          isUnlocked: isUnlocked,
                          isCurrentActive: isCurrentActive,
                          palette: palette,
                          isDark: isDark,
                        ),
                      ],
                    );
                  },
                ),
              ),
      ),
    );
  }

  // فاصل بصري كبير متصل بين المستويات (A1، A2، إلخ) داخل الخريطة المتصلة الواحدة
  Widget _buildLevelSeparator(String level, AppPalette palette, bool isDark) {
    final levelTitle = AppConstants.levels[level] ?? 'المستوى $level';

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 20),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      constraints: const BoxConstraints(maxWidth: 290),
      decoration: BoxDecoration(
        color: palette.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: palette.brandPink.withValues(alpha: 0.35),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: palette.brandPink.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: palette.brandPink,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              level,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              levelTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: palette.textMain,
                fontWeight: FontWeight.w800,
                fontSize: 13.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStationNode({
    required StationModel station,
    required int globalIndex,
    required int totalStations,
    required int completions,
    required bool isCompleted,
    required bool isUnlocked,
    required bool isCurrentActive,
    required AppPalette palette,
    required bool isDark,
  }) {
    // حركة متعرجة احترافية لمحاكاة مسار خريطة دولينجو (Zigzag curve)
    final double horizontalOffset;
    final mod = globalIndex % 4;
    if (mod == 0) {
      horizontalOffset = 0.0;
    } else if (mod == 1) {
      horizontalOffset = 46.0;
    } else if (mod == 2) {
      horizontalOffset = 0.0;
    } else {
      horizontalOffset = -46.0;
    }

    final isLast = globalIndex == totalStations - 1;

    // حالة اللون والتوهج
    final Color nodeBg;
    final Color iconColor;
    final List<BoxShadow> shadows;

    if (isCompleted) {
      // مكتملة 3 مرات: خضراء مضيئة بتوهج
      nodeBg = const Color(0xFF10B981);
      iconColor = Colors.white;
      shadows = [
        BoxShadow(
          color: const Color(0xFF10B981).withValues(alpha: 0.45),
          blurRadius: 18,
          spreadRadius: 2,
          offset: const Offset(0, 4),
        ),
      ];
    } else if (isCurrentActive) {
      // المحطة الحالية المفتوحة: وردية متوهجة مضيئة
      nodeBg = palette.brandPink;
      iconColor = Colors.white;
      shadows = [
        BoxShadow(
          color: palette.brandPink.withValues(alpha: 0.55),
          blurRadius: 20,
          spreadRadius: 3,
          offset: const Offset(0, 6),
        ),
      ];
    } else if (isUnlocked) {
      // محطة مفتوحة لم تختم بعد
      nodeBg = palette.isDark ? const Color(0xFF3B2F4A) : const Color(0xFFFDE8EE);
      iconColor = palette.brandPink;
      shadows = [
        BoxShadow(
          color: palette.brandPink.withValues(alpha: 0.15),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ];
    } else {
      // محطة مغلقة مطفأة
      nodeBg = isDark ? const Color(0xFF26202E) : const Color(0xFFE2E8F0);
      iconColor = isDark ? const Color(0xFF6B5E78) : const Color(0xFF94A3B8);
      shadows = [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ];
    }

    final double nodeSize = station.isCheckpoint ? 86 : 76;
    final totalRounds = TrainingRoundsService.getTotalRounds(widget.language.id, station.id);
    final progressFraction = (completions / totalRounds).clamp(0.0, 1.0);

    return Column(
      children: [
        Transform.translate(
          offset: Offset(horizontalOffset, 0),
          child: Column(
            children: [
              // بالون المحطة الحالية
              if (isCurrentActive)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: palette.brandPink,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: palette.brandPink.withValues(alpha: 0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        'ابدأ الآن ($completions/$totalRounds)',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),

              // الزر الدائري للمحطة محاطاً بشريط التقدم الدائري (3 مرات للختم)
              GestureDetector(
                onTap: () {
                  if (!isUnlocked) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'المحطة مغلقة 🔒! عليك ختم المحطات السابقة 3 مرات لفتحها.',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        backgroundColor: Color(0xFFDC2626),
                        duration: Duration(seconds: 2),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                    return;
                  }

                  _startLesson(station);
                },
                child: SizedBox(
                  width: nodeSize + 14,
                  height: nodeSize + 14,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // شريط التقدم الدائري الذي يلتف حول المحطة بالكامل ويزيد كل مرة (0/3, 1/3, 2/3, 3/3)
                      CustomPaint(
                        size: Size(nodeSize + 14, nodeSize + 14),
                        painter: StationProgressRingPainter(
                          progress: progressFraction,
                          trackColor: isDark
                              ? const Color(0xFF2C2536)
                              : const Color(0xFFE2E8F0),
                          progressColor: isCompleted
                              ? const Color(0xFF10B981)
                              : palette.brandPink,
                          strokeWidth: 5.0,
                        ),
                      ),

                      // القرص الداخلي للمحطة
                      Container(
                        width: nodeSize,
                        height: nodeSize,
                        decoration: BoxDecoration(
                          color: nodeBg,
                          shape: BoxShape.circle,
                          boxShadow: shadows,
                        ),
                        child: Center(
                          child: Icon(
                            station.isCheckpoint
                                ? (isCompleted
                                    ? Icons.emoji_events_rounded
                                    : Icons.castle_rounded)
                                : (isCompleted
                                    ? Icons.check_rounded
                                    : (isUnlocked
                                        ? Icons.star_rounded
                                        : Icons.lock_rounded)),
                            color: iconColor,
                            size: station.isCheckpoint ? 42 : 36,
                          ),
                        ),
                      ),

                      // شارة عدد مرات الإنجاز (1/3 أو 2/3 أو 3/3)
                      if (isUnlocked && completions > 0)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: isCompleted
                                  ? const Color(0xFF10B981)
                                  : palette.brandPink,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.white, width: 2),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              '$completions/$totalRounds',
                              style: const TextStyle(
                                fontFamily: 'JetBrains Mono',
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // صندوق عنوان المحطة وتفاصيلها
              Container(
                constraints: const BoxConstraints(maxWidth: 190),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: palette.cardBg.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isCurrentActive
                        ? palette.brandPink.withValues(alpha: 0.5)
                        : palette.border,
                    width: 1,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      station.title,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isUnlocked ? palette.textMain : palette.textMuted,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      station.description,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.textMuted,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // خط الربط المستمر بين المحطات في الخريطة الواحدة المتصلة
        if (!isLast) ...[
          const SizedBox(height: 10),
          Container(
            width: 6,
            height: 38,
            decoration: BoxDecoration(
              color: isCompleted
                  ? const Color(0xFF10B981)
                  : (isDark ? const Color(0xFF2E2638) : const Color(0xFFCBD5E1)),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Future<void> _startLesson(StationModel station) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LessonScreen(
          language: widget.language,
          levelKey: station.level,
          station: station,
        ),
      ),
    );
    _loadProgressAndStations();
  }
}

// رسام شريط التقدم الدائري المحيط بالمحطة
class StationProgressRingPainter extends CustomPainter {
  final double progress; // من 0.0 إلى 1.0 (0/3, 1/3, 2/3, 3/3)
  final Color trackColor;
  final Color progressColor;
  final double strokeWidth;

  StationProgressRingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // المسار الخلفي
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    // القوس الملتف بحسب مرات الإكمال
    if (progress > 0) {
      final progressPaint = Paint()
        ..color = progressColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      const startAngle = -math.pi / 2;
      final sweepAngle = 2 * math.pi * progress;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant StationProgressRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.progressColor != progressColor ||
        oldDelegate.trackColor != trackColor;
  }
}
