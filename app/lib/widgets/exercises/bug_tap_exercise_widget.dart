import 'package:flutter/material.dart';
import '../../services/theme_provider.dart';
import '../../services/locale_provider.dart';

class BugTapExerciseWidget extends StatelessWidget {
  final List<String> lines;
  final String code;
  final int? selectedLineIndex;
  final int answerIndex;
  final bool isAnswered;
  final ValueChanged<int> onLineSelected;

  const BugTapExerciseWidget({
    super.key,
    required this.lines,
    required this.code,
    required this.selectedLineIndex,
    required this.answerIndex,
    required this.isAnswered,
    required this.onLineSelected,
  });

  @override
  Widget build(BuildContext context) {
    final palette = ThemeProvider.of(context).palette;

    // Use lines if provided by API, otherwise split code by newline
    List<String> displayLines = lines.isNotEmpty
        ? lines
        : (code.isNotEmpty ? code.split('\n') : ['// No code lines provided']);

    // Trim clean display lines
    if (displayLines.isEmpty) {
      displayLines = ['// No code lines provided'];
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(
            color: palette.codeBg,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: palette.border, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
                    Text('script.py', style: TextStyle(fontFamily: 'JetBrains Mono', color: palette.textMuted, fontSize: 12)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: List.generate(displayLines.length, (idx) {
                    final line = displayLines[idx];
                    final isSelected = (selectedLineIndex == idx);

                    Color bg = isSelected ? palette.brandPink.withValues(alpha: 0.18) : Colors.transparent;
                    Color borderC = isSelected ? palette.brandPink : Colors.transparent;

                    if (isAnswered) {
                      if (idx == answerIndex) {
                        bg = palette.success.withValues(alpha: 0.18);
                        borderC = palette.success;
                      } else if (isSelected && idx != answerIndex) {
                        bg = palette.error.withValues(alpha: 0.18);
                        borderC = palette.error;
                      }
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4.0),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: isAnswered ? null : () => onLineSelected(idx),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: borderC, width: 2),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 22,
                                child: Text(
                                  '${idx + 1}',
                                  style: TextStyle(
                                    color: isSelected
                                        ? (palette.isDark ? palette.brandLightPink : palette.brandDarkPink)
                                        : palette.textMuted,
                                    fontFamily: 'JetBrains Mono',
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Text(
                                    line,
                                    style: TextStyle(
                                      color: palette.textMain,
                                      fontFamily: 'JetBrains Mono',
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14.5,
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
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: palette.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: palette.border, width: 1.5),
          ),
          child: Row(
            children: [
              Icon(Icons.check_circle_outline, color: palette.brandDarkPink, size: 20),
              const SizedBox(width: 10),
              Text(
                selectedLineIndex != null ? 'السطر المحدد: ${selectedLineIndex! + 1}' : 'المس السطر الذي يحتوي على الخطأ',
                style: TextStyle(color: palette.textMuted, fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
