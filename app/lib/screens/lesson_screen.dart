import 'dart:math';
import 'package:flutter/material.dart';
import '../models/exercise_model.dart';
import '../models/station_model.dart';
import '../constants/app_constants.dart';
import '../services/gemini_api_service.dart';
import '../services/user_service.dart';
import '../services/theme_provider.dart';
import '../services/locale_provider.dart';
import '../services/sound_service.dart';
import '../services/training_rounds_service.dart';
import '../widgets/lesson_skeleton_loader.dart';
import '../widgets/exercises/terminal_code_box.dart';
import '../widgets/exercises/multiple_choice_exercise_widget.dart';
import '../widgets/exercises/bug_tap_exercise_widget.dart';
import '../widgets/exercises/true_false_exercise_widget.dart';
import '../widgets/exercises/scramble_exercise_widget.dart';
import '../widgets/exercises/type_missing_exercise_widget.dart';
import '../widgets/exercises/speed_match_exercise_widget.dart';

class LessonScreen extends StatefulWidget {
  final LanguageInfo language;
  final String levelKey;
  final StationModel? station;

  const LessonScreen({
    super.key,
    required this.language,
    required this.levelKey,
    this.station,
  });

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  List<ExerciseModel> _exercises = [];
  int _currentIndex = 0;
  String _currentRoundTitle = '';

  String _t(String ar, String en) => LocaleProvider.of(context).t(ar, en);

  // Hearts System (2 hearts)
  int _hearts = 2;

  // Feedback State
  bool _isAnswered = false;
  bool _isCorrect = false;
  String _feedbackDesc = '';

  // Interactive States
  int? _selectedOptionIndex;
  int? _selectedLineIndex;
  final TextEditingController _textInputController = TextEditingController();
  List<int> _scrambleChosenIndices = [];
  List<String> _matchKeys = [];
  List<String> _matchValues = [];
  String? _selectedMatchKey;
  String? _selectedMatchVal;
  Set<String> _matchedKeys = {};
  Set<String> _matchedValues = {};

  @override
  void initState() {
    super.initState();
    _loadExercises();
  }

  @override
  void dispose() {
    _textInputController.dispose();
    super.dispose();
  }

  Future<void> _loadExercises() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      int? roundNumber;
      int? totalRounds;
      TrainingRoundInfo? roundInfo;

      if (widget.station != null) {
        await TrainingRoundsService.loadLanguageRounds(widget.language.id);
        final completions = await UserProgressService.getStationCompletions(
          widget.language.id,
          widget.station!.id,
        );
        totalRounds = TrainingRoundsService.getTotalRounds(
          widget.language.id,
          widget.station!.id,
        );
        roundNumber = (completions >= totalRounds)
            ? (Random().nextInt(totalRounds) + 1)
            : (completions + 1).clamp(1, totalRounds);
        roundInfo = TrainingRoundsService.getRoundInfo(
          widget.language.id,
          widget.station!.id,
          roundNumber,
        );
      }

      final isEnglish = LocaleProvider.of(context).isEnglish;
      final resolvedTitle = isEnglish
          ? (widget.station != null
              ? 'Lesson ${widget.station!.order}${roundNumber != null ? ' · Round $roundNumber' : ''}'
              : '${widget.language.name} · ${widget.levelKey}')
          : ((roundInfo != null && roundInfo.title.isNotEmpty)
              ? roundInfo.title
              : (widget.station?.title ?? '${widget.language.name} · ${widget.levelKey}'));

      final list = await GeminiApiService.generateExercises(
        language: widget.language,
        levelKey: widget.levelKey,
        station: widget.station,
        roundNumber: roundNumber,
        totalRounds: totalRounds,
        roundInfo: roundInfo,
        isEnglish: isEnglish,
      );
      if (list.isEmpty) throw Exception("لم يتم توليد أي أسئلة");

      if (mounted) {
        setState(() {
          _exercises = list;
          _currentIndex = 0;
          _currentRoundTitle = resolvedTitle;
          _hearts = 2; // Reset hearts on new session
          _isLoading = false;
          _resetExerciseState();
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  void _resetExerciseState() {
    _isAnswered = false;
    _isCorrect = false;
    _feedbackDesc = '';
    _selectedOptionIndex = null;
    _selectedLineIndex = null;
    _textInputController.clear();
    _scrambleChosenIndices = [];
    _selectedMatchKey = null;
    _selectedMatchVal = null;
    _matchedKeys = {};
    _matchedValues = {};

    if (_exercises.isNotEmpty && _currentIndex < _exercises.length) {
      final cur = _exercises[_currentIndex];
      if (cur.type == 'speed_match') {
        _matchKeys = cur.pairs.keys.toList()..shuffle();
        _matchValues = cur.pairs.values.toList()..shuffle();
      } else {
        _matchKeys = [];
        _matchValues = [];
      }
    }
  }

  Future<void> _triggerFeedback({
    required bool correct,
    required String answerText,
    required String explanation,
  }) async {
    setState(() {
      _isAnswered = true;
      _isCorrect = correct;
      if (!correct) {
        _hearts--;
      }
      _feedbackDesc = explanation.isNotEmpty
          ? explanation
          : (correct
              ? _t('إجابة ممتازة ودقيقة!', 'Excellent and accurate!')
              : _t('الحل الصحيح هو: $answerText', 'Correct answer: $answerText'));
    });

    // تشغيل مؤثر الإجابة فورياً
    if (correct) {
      SoundService.playCorrect();
    } else {
      SoundService.playWrong();
    }

    // Record answer & stats
    try {
      await UserProgressService.recordAnswer(
        languageId: widget.language.id,
        isCorrect: correct,
      );

      if (correct) {
        await UserProgressService.addXp(10);
        await UserProgressService.updateStreak();
      }
    } catch (_) {}

    // Check if hearts ran out (Game Over / Reset Lesson)
    if (_hearts <= 0 && mounted) {
      _showGameOverDialog();
    }
  }

  void _showGameOverDialog() {
    final palette = ThemeProvider.of(context).palette;

    final totalRounds = widget.station != null
        ? TrainingRoundsService.getTotalRounds(widget.language.id, widget.station!.id)
        : 3;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: palette.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Center(
          child: Column(
            children: [
              const Text(
                '💔 💔',
                style: TextStyle(fontSize: 40),
              ),
              const SizedBox(height: 10),
              Text(
                _t('نفدت المحاولات!', 'Out of hearts!'),
                style: TextStyle(
                  color: palette.error,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
            ],
          ),
        ),
        content: Text(
          'لقد ارتكبت خطأين ونفد رصيد القلوب لديك.\nلا يُحسب أي تقدم في هذه المحطة لأنك لم تكملها.\nعليك إعادة الدرس من البداية لتثبيت المفاهيم البرمجية!',
          textAlign: TextAlign.center,
          style: TextStyle(color: palette.textMain, fontSize: 14.5, height: 1.5),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: palette.brandPink,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              _loadExercises(); // إعادة الدرس من البداية
            },
            child: Text(
              _t('إعادة المحطة من البداية ↻', 'Restart Round ↻'),
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
          ),
          const SizedBox(height: 6),
          Center(
            child: TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context); // الخروج إلى الخريطة
              },
              child: Text(
                _t('العودة للخريطة 🗺️', 'Back to Map 🗺️'),
                style: TextStyle(color: palette.textMuted),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onMainActionPressed() {
    if (_hearts <= 0) {
      _showGameOverDialog();
      return;
    }

    if (_isAnswered) {
      if (_currentIndex < _exercises.length - 1) {
        setState(() {
          _currentIndex++;
          _resetExerciseState();
        });
      } else {
        _showCompletionDialog();
      }
    } else {
      final currentEx = _exercises[_currentIndex];

      if (currentEx.type == 'type_missing') {
        final expected = currentEx.answer?.toString().trim().toLowerCase() ?? '';
        final userVal = _textInputController.text.trim().toLowerCase();
        if (userVal.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('اكتب الكود المفقود أولاً!')),
          );
          return;
        }
        _triggerFeedback(
          correct: (userVal == expected),
          answerText: currentEx.answer?.toString() ?? '',
          explanation: currentEx.explanation,
        );
      } else if (currentEx.type == 'scramble') {
        final blocks = currentEx.blocks.isNotEmpty ? currentEx.blocks : currentEx.options;
        if (_scrambleChosenIndices.length < blocks.length) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('قم بترتيب جميع أسطر الكود أولاً!')),
          );
          return;
        }

        final userLines = _scrambleChosenIndices.map((i) => blocks[i].trim()).toList();
        List<String> targetLines = [];
        if (currentEx.correctOrder.isNotEmpty) {
          targetLines = currentEx.correctOrder.map((e) => e.toString().trim()).toList();
        } else if (currentEx.answer is List) {
          targetLines = (currentEx.answer as List).map((e) => e.toString().trim()).toList();
        } else if (currentEx.answer != null && currentEx.answer.toString().isNotEmpty) {
          targetLines = currentEx.answer.toString().split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
        }

        // فحص الترتيب الأساسي بعد التوحيد
        final normUser = userLines.map((e) => e.replaceAll(RegExp(r'\s+'), ' ').toLowerCase()).toList();
        final normTarget = targetLines.map((e) => e.replaceAll(RegExp(r'\s+'), ' ').toLowerCase()).toList();
        
        bool isCorrect = false;
        if (normUser.length == normTarget.length) {
          // 1. الفحص المباشر للترتيب القياسي
          if (normUser.join('\n') == normTarget.join('\n')) {
            isCorrect = true;
          } else if (currentEx.interchangeable.isNotEmpty) {
            // 2. فحص مرونة الأسطر التبادلية (مثل تعريف متغيرين مستقلين في البداية)
            // نتحقق من أن كل موضع غير تبادلي متطابق، والمواضع التبادلية تحتوي نفس العناصر كمجموعة
            bool match = true;
            final Set<int> checkedIndices = {};

            for (final group in currentEx.interchangeable) {
              if (group.any((idx) => idx < 0 || idx >= normTarget.length)) continue;
              final userGroupSet = group.map((idx) => normUser[idx]).toSet();
              final targetGroupSet = group.map((idx) => normTarget[idx]).toSet();
              if (userGroupSet.length != targetGroupSet.length ||
                  !userGroupSet.containsAll(targetGroupSet)) {
                match = false;
                break;
              }
              checkedIndices.addAll(group);
            }

            if (match) {
              // التأكد من أن باقي الأسطر الثابتة متطابقة في مواقعها بالضبط
              for (int i = 0; i < normTarget.length; i++) {
                if (!checkedIndices.contains(i)) {
                  if (normUser[i] != normTarget[i]) {
                    match = false;
                    break;
                  }
                }
              }
              isCorrect = match;
            }
          }
        }

        _triggerFeedback(
          correct: isCorrect,
          answerText: targetLines.join('\n'),
          explanation: currentEx.explanation,
        );
      } else if (currentEx.type == 'bug_tap') {
        if (_selectedLineIndex == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('المس السطر الذي يحتوي على الخطأ أولاً!')),
          );
          return;
        }
        _triggerFeedback(
          correct: (_selectedLineIndex == currentEx.answerIndex),
          answerText: 'السطر ${currentEx.answerIndex + 1}',
          explanation: currentEx.explanation,
        );
      } else if (currentEx.type == 'true_false') {
        if (_selectedOptionIndex == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('اختر هل الكود سليم أم خاطئ!')),
          );
          return;
        }

        // Convert answer to bool
        final rawAns = currentEx.answer;
        bool expectedBool = true;
        if (rawAns is bool) {
          expectedBool = rawAns;
        } else {
          final str = rawAns.toString().toLowerCase().trim();
          expectedBool = (str == 'true' || str == 'صحيح' || str == 'سليم' || str == '1');
        }

        final userBool = (_selectedOptionIndex == 0); // 0 = سليم, 1 = خاطئ
        _triggerFeedback(
          correct: (userBool == expectedBool),
          answerText: expectedBool ? 'الكود سليم ✔️' : 'الكود خاطئ ❌',
          explanation: currentEx.explanation,
        );
      } else if (_selectedOptionIndex != null) {
        String opt = '';
        if (currentEx.options.isNotEmpty && _selectedOptionIndex! < currentEx.options.length) {
          opt = currentEx.options[_selectedOptionIndex!];
        }
        _triggerFeedback(
          correct: (opt.trim().toLowerCase() == currentEx.answer?.toString().trim().toLowerCase()),
          answerText: currentEx.answer?.toString() ?? '',
          explanation: currentEx.explanation,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('اختر الإجابة للمتابعة!')),
        );
      }
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'multiple_choice':
        return Icons.format_list_bulleted_rounded;
      case 'bug_tap':
        return Icons.pest_control_rounded;
      case 'true_false':
        return Icons.flaky_rounded;
      case 'scramble':
        return Icons.shuffle_rounded;
      case 'type_missing':
        return Icons.edit_note_rounded;
      case 'speed_match':
        return Icons.compare_arrows_rounded;
      default:
        return Icons.code_rounded;
    }
  }

  String _getTypeTitle(String type) {
    switch (type) {
      case 'multiple_choice':
        return 'اختيار من متعدد';
      case 'bug_tap':
        return 'صائد الثغرات البرمجية';
      case 'true_false':
        return 'تحقق من صحة الكود';
      case 'scramble':
        return 'ترتيب منطق الكود';
      case 'type_missing':
        return 'اكتب الكود بنفسك';
      case 'speed_match':
        return 'توصيل المفاهيم البرمجية';
      default:
        return 'تمرين برمجي';
    }
  }

  Widget _buildExerciseBody(ExerciseModel currentEx) {
    switch (currentEx.type) {
      case 'bug_tap':
        return BugTapExerciseWidget(
          lines: currentEx.lines,
          code: currentEx.code,
          isAnswered: _isAnswered,
          selectedLineIndex: _selectedLineIndex,
          answerIndex: currentEx.answerIndex,
          onLineSelected: (idx) {
            SoundService.playTileSnap();
            setState(() {
              _selectedLineIndex = idx;
            });
          },
        );

      case 'true_false':
        return TrueFalseExerciseWidget(
          isAnswered: _isAnswered,
          selectedOptionIndex: _selectedOptionIndex,
          options: currentEx.options.isNotEmpty ? currentEx.options : const ['كود سليم ✔️', 'كود خاطئ ❌'],
          answer: currentEx.answer?.toString() ?? '',
          onOptionSelected: (idx) {
            SoundService.playTileSnap();
            setState(() {
              _selectedOptionIndex = idx;
            });
          },
        );

      case 'scramble':
        final blocks = currentEx.blocks.isNotEmpty ? currentEx.blocks : currentEx.options;
        return ScrambleExerciseWidget(
          options: blocks,
          chosenIndices: _scrambleChosenIndices,
          isAnswered: _isAnswered,
          onOptionTap: (idx) {
            SoundService.playTileSnap();
            setState(() {
              _scrambleChosenIndices.add(idx);
            });
          },
          onRemoveTap: (slotIdx) {
            SoundService.playPop();
            setState(() {
              _scrambleChosenIndices.removeAt(slotIdx);
            });
          },
        );

      case 'type_missing':
        return TypeMissingExerciseWidget(
          code: currentEx.code,
          textController: _textInputController,
          isAnswered: _isAnswered,
          isCorrect: _isCorrect,
          expectedAnswer: currentEx.answer?.toString() ?? '',
        );

      case 'speed_match':
        return SpeedMatchExerciseWidget(
          matchKeys: _matchKeys,
          matchValues: _matchValues,
          matchedKeys: _matchedKeys,
          matchedValues: _matchedValues,
          selectedMatchKey: _selectedMatchKey,
          selectedMatchVal: _selectedMatchVal,
          onKeySelected: (k) {
            SoundService.playPop();
            setState(() {
              _selectedMatchKey = k;
              _checkPairMatch(currentEx);
            });
          },
          onValSelected: (v) {
            SoundService.playPop();
            setState(() {
              _selectedMatchVal = v;
              _checkPairMatch(currentEx);
            });
          },
        );

      case 'multiple_choice':
      default:
        return MultipleChoiceExerciseWidget(
          options: currentEx.options,
          isAnswered: _isAnswered,
          selectedOptionIndex: _selectedOptionIndex,
          answer: currentEx.answer?.toString() ?? '',
          onOptionSelected: (idx) {
            SoundService.playTileSnap();
            setState(() {
              _selectedOptionIndex = idx;
            });
          },
        );
    }
  }

  void _checkPairMatch(ExerciseModel currentEx) {
    if (_selectedMatchKey != null && _selectedMatchVal != null) {
      final expectedVal = currentEx.pairs[_selectedMatchKey];
      if (expectedVal == _selectedMatchVal) {
        // تشغيل نغمة التطابق السحرية فورياً
        SoundService.playPairMatch();
        _matchedKeys.add(_selectedMatchKey!);
        _matchedValues.add(_selectedMatchVal!);
        _selectedMatchKey = null;
        _selectedMatchVal = null;

        if (_matchedKeys.length == currentEx.pairs.length) {
          _triggerFeedback(
            correct: true,
            answerText: 'تم الربط بالكامل',
            explanation: currentEx.explanation,
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('الزوج غير متطابق، حاول ثانية!'),
            duration: Duration(milliseconds: 600),
          ),
        );
        _selectedMatchKey = null;
        _selectedMatchVal = null;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = ThemeProvider.of(context);
    final palette = themeProvider.palette;

    if (_isLoading) {
      return const LessonSkeletonLoader();
    }

    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: palette.background,
        appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline_rounded,
                  size: 64,
                  color: palette.error,
                ),
                const SizedBox(height: 16),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: palette.textMain, fontSize: 16),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: palette.brandPink,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _loadExercises,
                  child: const Text(
                    'إعادة المحاولة ↻',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final currentEx = _exercises[_currentIndex];
    final progress = (_currentIndex + 1) / _exercises.length;

    // Solid opaque feedback card backgrounds (لا شفافة لتجنب تداخل المحتوى)
    final feedbackBgColor = _isAnswered
        ? (_isCorrect
            ? (palette.isDark ? const Color(0xFF142C23) : const Color(0xFFE6F9F2))
            : (palette.isDark ? const Color(0xFF331D1A) : const Color(0xFFFFF0EA)))
        : palette.cardBg;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: palette.background,
        body: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  // 1. Top progress header: زر الإغلاق في جهة، القلوب في الجهة المقابلة، وبينهما شريط التقدم ممتداً
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    child: Row(
                      children: [
                        IconButton(
                          icon: Icon(
                            Icons.close_rounded,
                            color: palette.textMuted,
                            size: 26,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const SizedBox(width: 8),

                        // Progress Bar (يمتد في المنتصف بين زر الإغلاق والقلوب)
                        Expanded(
                          child: Container(
                            height: 14,
                            decoration: BoxDecoration(
                              color: palette.border,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: progress,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: palette.brandPink,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Container(
                                  margin: const EdgeInsets.fromLTRB(8, 3, 8, 7),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.35),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),

                        // Hearts indicator (في الجهة المناظرة المقابلة لزر الإغلاق)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: palette.cardBg,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: palette.border, width: 1.5),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _hearts >= 1 ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                color: _hearts >= 1 ? const Color(0xFFEF4444) : palette.textMuted,
                                size: 20,
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                _hearts >= 2 ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                color: _hearts >= 2 ? const Color(0xFFEF4444) : palette.textMuted,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 2. Scrollable exercise content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 160),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Badges row: الأيقونة وحدها تعبر عن نوع التمرين + اسم اللغة والمستوى
                          Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: palette.brandPink.withValues(alpha: 0.16),
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  _getTypeIcon(currentEx.type),
                                  color: palette.isDark ? palette.brandLightPink : palette.brandDarkPink,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: palette.borderSubtle,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  _currentRoundTitle.isNotEmpty
                                      ? _currentRoundTitle
                                      : (widget.station?.title ?? '${widget.language.name} · ${widget.levelKey}'),
                                  style: TextStyle(
                                    color: palette.textMuted,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // Question title
                          Text(
                            currentEx.question,
                            style: TextStyle(
                              color: palette.textMain,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Terminal Code box for exercises that show code preview
                          if (currentEx.code.isNotEmpty &&
                              currentEx.type != 'bug_tap' &&
                              currentEx.type != 'type_missing') ...[
                            TerminalCodeBox(code: currentEx.code),
                            const SizedBox(height: 18),
                          ],

                          // The dynamic Exercise Body Widget
                          _buildExerciseBody(currentEx),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // 3. Bottom persistent action bar & feedback card (غير شفاف ومعزول بالكامل)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                  decoration: BoxDecoration(
                    color: feedbackBgColor,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: palette.isDark ? 0.35 : 0.08),
                        blurRadius: 16,
                        offset: const Offset(0, -4),
                      ),
                    ],
                    border: Border(
                      top: BorderSide(
                        color: _isAnswered
                            ? (_isCorrect ? palette.successBorder : palette.errorBorder)
                            : palette.border,
                        width: 1.5,
                      ),
                    ),
                    borderRadius: _isAnswered
                        ? const BorderRadius.vertical(top: Radius.circular(28))
                        : BorderRadius.zero,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_isAnswered) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: _isCorrect ? palette.success : palette.error,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    _isCorrect
                                        ? Icons.check_rounded
                                        : Icons.close_rounded,
                                    color: Colors.white,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  _isCorrect
                                      ? _t('أحسنت! 🎉', 'Well done! 🎉')
                                      : _t('ليست الإجابة الصحيحة', 'Not quite right'),
                                  style: TextStyle(
                                    color: _isCorrect
                                        ? palette.successText
                                        : palette.error,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            if (_isCorrect)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: palette.xpYellow.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.bolt_rounded, color: palette.xpYellow, size: 16),
                                    const SizedBox(width: 4),
                                    Text(
                                      '+10 XP',
                                      style: TextStyle(
                                        color: palette.isDark ? palette.xpYellow : const Color(0xFFB45309),
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        if (_feedbackDesc.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            _feedbackDesc,
                            style: TextStyle(
                              color: _isCorrect
                                  ? (palette.isDark ? palette.textMain : const Color(0xFF1F4D3F))
                                  : palette.textMain,
                              fontSize: 14.5,
                              height: 1.45,
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                      ],
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isAnswered
                              ? (_isCorrect ? palette.success : palette.brandPink)
                              : palette.brandPink,
                          foregroundColor: _isAnswered && _isCorrect
                              ? const Color(0xFF052B20)
                              : Colors.white,
                          elevation: 4,
                          shadowColor: _isAnswered && _isCorrect
                              ? const Color(0xFF1E9C77)
                              : palette.brandDarkPink,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          minimumSize: const Size(double.infinity, 54),
                        ),
                        onPressed: _onMainActionPressed,
                        child: Text(
                          _isAnswered ? _t('متابعة', 'Continue') : _t('تحقق من الإجابة', 'Check Answer'),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showCompletionDialog() async {
    final palette = ThemeProvider.of(context).palette;

    bool fullyMastered = false;
    int timesDone = 1;

    // تسجيل إكمال المحطة وزيادة عداد المحطة (من 1 إلى 3)
    if (widget.station != null) {
      fullyMastered = await UserProgressService.recordStationCompletion(
        widget.language.id,
        widget.station!,
      );
      timesDone = await UserProgressService.getStationCompletions(
        widget.language.id,
        widget.station!.id,
      );
      // Give completion bonus XP
      await UserProgressService.addXp(30);
    }

    if (!mounted) return;

    if (fullyMastered) {
      SoundService.playLevelUp();
    } else {
      SoundService.playVictory();
    }

    final totalRounds = widget.station != null
        ? TrainingRoundsService.getTotalRounds(widget.language.id, widget.station!.id)
        : 3;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
        child: Container(
          decoration: BoxDecoration(
            color: palette.cardBg,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: fullyMastered ? palette.brandPink : (palette.isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: (fullyMastered ? palette.brandPink : const Color(0xFFFFB800)).withValues(alpha: 0.22),
                blurRadius: 30,
                spreadRadius: 2,
              ),
            ],
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // النجوم أو التيجان مع شارة دائرية متوهجة
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: fullyMastered
                        ? [palette.brandPink, palette.brandDarkPink]
                        : [const Color(0xFFFFC107), const Color(0xFFFF9800)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (fullyMastered ? palette.brandPink : const Color(0xFFFFC107)).withValues(alpha: 0.4),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  fullyMastered ? '👑' : '⭐',
                  style: const TextStyle(fontSize: 38),
                ),
              ),
              const SizedBox(height: 16),

              // العنوان الرئيسي
              Text(
                fullyMastered
                    ? _t('🎉 خُتمت المحطة بالكامل!', '🎉 Station Mastered!')
                    : _t('👏 أحسنت! تقدم رائع ($timesDone/$totalRounds)', '👏 Great job! ($timesDone/$totalRounds)'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: palette.isDark ? palette.brandLightPink : palette.brandDarkPink,
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                ),
              ),
              const SizedBox(height: 12),

              // شريط تقدم بصري للمحطة (1/3, 2/3, 3/3)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: palette.background,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(totalRounds, (starIdx) {
                    final isEarned = starIdx < timesDone;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(
                        isEarned ? Icons.star_rounded : Icons.star_outline_rounded,
                        color: isEarned ? const Color(0xFFFFB800) : palette.textMuted.withValues(alpha: 0.4),
                        size: 26,
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 14),

              // الشرح المنسق بدون مشاكل اتجاهات وبأسلوب تفاعلي محفز
              Text(
                widget.station != null
                    ? (fullyMastered
                        ? _t(
                            'إنجاز استثنائي! لقد أتقنت هذه المحطة بنسبة 100% وأكملت جميع جولاتها ($totalRounds).\nتم فتح المحطة التالية لك في الخريطة لتواصل رحلتك البرمجية!',
                            'Amazing! You mastered 100% of this station ($totalRounds rounds).\nThe next station is now unlocked on your map!',
                          )
                        : _t(
                            'أتممت الجولة ($timesDone من أصل $totalRounds) بنجاح واكتسبت 30 نقطة خبرة إضافية!\nأكمل ${totalRounds - timesDone} ${totalRounds - timesDone == 1 ? 'جولة متبقية' : 'جولات متبقية'} لختم هذه المحطة وفتح المحطة القادمة.',
                            'Completed round $timesDone of $totalRounds and earned +30 XP!\nComplete ${totalRounds - timesDone} more ${totalRounds - timesDone == 1 ? 'round' : 'rounds'} to master this station.',
                          ))
                    : _t(
                        'عمل رائع! أنهيت سلسلة تمارين ${widget.language.name} لمستوى ${widget.levelKey} بنجاح واكتسبت المهارة المطلوبة.',
                        'Great work! You completed ${widget.language.name} (${widget.levelKey}) exercises successfully.',
                      ),
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  color: palette.textMain,
                  fontSize: 14.5,
                  height: 1.55,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 24),

              // زر الخريطة الأساسي ثلاثي الأبعاد
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: palette.brandPink,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.pop(context); // العودة للخريطة للاحتفال وتحديث الحالة
                },
                child: Text(
                  _t('العودة إلى خريطة المحطات 🗺️', 'Back to Map 🗺️'),
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),

              // زر المتابعة الفورية للجولة التالية
              if (!fullyMastered) ...[
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _loadExercises();
                  },
                  child: Text(
                    _t('بدء الجولة التالية الآن (${timesDone + 1}/$totalRounds) ↻', 'Start Next Round (${timesDone + 1}/$totalRounds) ↻'),
                    style: TextStyle(
                      color: palette.isDark ? palette.brandLightPink : palette.brandDarkPink,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
