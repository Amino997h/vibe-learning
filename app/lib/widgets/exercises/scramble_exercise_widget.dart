import 'package:flutter/material.dart';
import '../../services/theme_provider.dart';
import '../../services/locale_provider.dart';

class ScrambleExerciseWidget extends StatelessWidget {
  final List<String> options;
  final List<int> chosenIndices;
  final bool isAnswered;
  final ValueChanged<int> onOptionTap;
  final ValueChanged<int> onRemoveTap;

  const ScrambleExerciseWidget({
    super.key,
    required this.options,
    required this.chosenIndices,
    required this.isAnswered,
    required this.onOptionTap,
    required this.onRemoveTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = ThemeProvider.of(context).palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Target Code Box (محرر الكود المرتب رأسياً سطراً بسطر)
        Container(
          constraints: const BoxConstraints(minHeight: 120),
          decoration: BoxDecoration(
            color: palette.codeBg,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: palette.border, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Terminal Top bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: palette.borderSubtle, width: 1.5)),
                ),
                child: Row(
                  children: [
                    Container(width: 10, height: 10, decoration: BoxDecoration(color: palette.brandPink, shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    Container(width: 10, height: 10, decoration: BoxDecoration(color: palette.xpYellow, shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    Container(width: 10, height: 10, decoration: BoxDecoration(color: palette.success, shape: BoxShape.circle)),
                    const SizedBox(width: 10),
                    Text(
                      'solution.py',
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        color: palette.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              // Vertical lines ordered by user
              Padding(
                padding: const EdgeInsets.all(12),
                child: chosenIndices.isEmpty
                    ? Container(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        alignment: Alignment.center,
                        child: Text(
                          LocaleProvider.of(context).t(
                            '// اضغط على الأسطر بالترتيب المنطقي لتجميع البرنامج',
                            '// Tap lines in logical order to build the program',
                          ),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: palette.textMuted,
                            fontFamily: 'Cairo',
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    : Column(
                        children: List.generate(chosenIndices.length, (slotIdx) {
                          final optIdx = chosenIndices[slotIdx];
                          final lineText = options[optIdx];

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6.0),
                            child: InkWell(
                              onTap: isAnswered ? null : () => onRemoveTap(slotIdx),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: palette.brandPink.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: palette.brandPink, width: 1.5),
                                ),
                                child: Row(
                                  children: [
                                    // Line number badge
                                    Container(
                                      width: 26,
                                      height: 26,
                                      decoration: BoxDecoration(
                                        color: palette.brandPink,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        '${slotIdx + 1}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 13,
                                          fontFamily: 'JetBrains Mono',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),

                                    // Line text
                                    Expanded(
                                      child: Directionality(
                                        textDirection: TextDirection.ltr,
                                        child: Text(
                                          lineText,
                                          style: TextStyle(
                                            fontFamily: 'JetBrains Mono',
                                            color: palette.isDark ? palette.brandLightPink : palette.brandDarkPink,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ),
                                    ),

                                    // Remove tap indicator
                                    if (!isAnswered)
                                      Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                        color: palette.isDark ? palette.brandLightPink : palette.brandDarkPink,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Hint
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            LocaleProvider.of(context).t(
              'الأسطر المتاحة للاختيار:',
              'Available lines:',
            ),
            style: TextStyle(
              color: palette.textMuted,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 10),

        // 2. Source selectable option lines (تظهر كبطاقات أسطر واضحة ومستقلة تحت بعضها)
        Column(
          children: List.generate(options.length, (idx) {
            final isChosen = chosenIndices.contains(idx);
            final lineText = options[idx];

            if (isChosen) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Opacity(
                  opacity: 0.35,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: palette.borderSubtle,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: palette.border, width: 1),
                    ),
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        lineText,
                        style: TextStyle(
                          fontFamily: 'JetBrains Mono',
                          color: palette.textMuted,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: isAnswered ? null : () => onOptionTap(idx),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: palette.cardBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: palette.border, width: 1.5),
                    boxShadow: [
                      BoxShadow(color: palette.border, offset: const Offset(0, 3), blurRadius: 0),
                    ],
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.add_circle_outline_rounded, size: 20, color: palette.brandDarkPink),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            lineText,
                            style: TextStyle(
                              fontFamily: 'JetBrains Mono',
                              color: palette.textMain,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
