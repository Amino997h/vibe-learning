import 'package:flutter/material.dart';
import '../../services/theme_provider.dart';
import '../../services/locale_provider.dart';

class TrueFalseExerciseWidget extends StatelessWidget {
  final bool isAnswered;
  final int? selectedOptionIndex;
  final List<String> options;
  final String answer;
  final ValueChanged<int> onOptionSelected;

  const TrueFalseExerciseWidget({
    super.key,
    required this.isAnswered,
    required this.selectedOptionIndex,
    required this.options,
    required this.answer,
    required this.onOptionSelected,
  });

  @override
  Widget build(BuildContext context) {
    final palette = ThemeProvider.of(context).palette;

    final opts = options.isNotEmpty
        ? options
        : [
            LocaleProvider.of(context).t('كود سليم ✔️', 'Valid Code ✔️'),
            LocaleProvider.of(context).t('كود خاطئ ❌', 'Buggy Code ❌'),
          ];

    return Row(
      children: List.generate(opts.length, (idx) {
        final opt = opts[idx];
        final isSelected = (selectedOptionIndex == idx);

        Color btnBg = isSelected
            ? palette.brandPink.withValues(alpha: 0.16)
            : palette.cardBg;
        Color borderColor = isSelected ? palette.brandPink : palette.border;
        Color shadowColor = isSelected ? palette.brandDarkPink : palette.border;

        if (isAnswered) {
          final isCorrect = (opt.trim() == answer.trim());
          if (isCorrect) {
            btnBg = palette.success.withValues(alpha: 0.16);
            borderColor = palette.success;
            shadowColor = const Color(0xFF1E9C77);
          } else if (isSelected && !isCorrect) {
            btnBg = palette.error.withValues(alpha: 0.16);
            borderColor = palette.error;
            shadowColor = palette.error;
          }
        }

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(left: idx == 0 ? 8.0 : 0.0, right: idx == 1 ? 8.0 : 0.0),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: btnBg,
                foregroundColor: palette.textMain,
                padding: const EdgeInsets.symmetric(vertical: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: borderColor, width: 2),
                ),
                elevation: 4,
                shadowColor: shadowColor,
              ),
              onPressed: isAnswered ? null : () => onOptionSelected(idx),
              child: Text(
                opt,
                style: TextStyle(
                  color: palette.textMain,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
