import 'package:flutter/material.dart';
import '../../services/theme_provider.dart';

class MultipleChoiceExerciseWidget extends StatelessWidget {
  final List<String> options;
  final int? selectedOptionIndex;
  final bool isAnswered;
  final String answer;
  final ValueChanged<int> onOptionSelected;

  const MultipleChoiceExerciseWidget({
    super.key,
    required this.options,
    required this.selectedOptionIndex,
    required this.isAnswered,
    required this.answer,
    required this.onOptionSelected,
  });

  @override
  Widget build(BuildContext context) {
    final palette = ThemeProvider.of(context).palette;

    return Column(
      children: List.generate(options.length, (idx) {
        final opt = options[idx];
        final isSelected = (selectedOptionIndex == idx);

        Color cardBg = isSelected
            ? palette.brandPink.withValues(alpha: 0.14)
            : palette.cardBg;
        Color borderColor = isSelected ? palette.brandPink : palette.border;
        Color shadowColor = isSelected ? palette.brandDarkPink : palette.border;

        if (isAnswered) {
          final isOptCorrect = (opt.trim() == answer.trim());
          if (isOptCorrect) {
            cardBg = palette.success.withValues(alpha: 0.16);
            borderColor = palette.success;
            shadowColor = const Color(0xFF1E9C77);
          } else if (isSelected && !isOptCorrect) {
            cardBg = palette.error.withValues(alpha: 0.16);
            borderColor = palette.error;
            shadowColor = palette.error;
          }
        }

        return Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: isAnswered ? null : () => onOptionSelected(idx),
            child: Container(
              height: 64,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: borderColor, width: 2),
                boxShadow: [
                  BoxShadow(color: shadowColor, offset: const Offset(0, 4), blurRadius: 0),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: isSelected ? palette.brandPink : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: borderColor, width: 2),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${idx + 1}',
                      style: TextStyle(
                        color: isSelected ? Colors.white : palette.textMuted,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        opt,
                        style: TextStyle(
                          color: palette.textMain,
                          fontFamily: 'JetBrains Mono',
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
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
    );
  }
}
