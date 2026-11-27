import 'package:flutter/material.dart';
import '../../services/theme_provider.dart';

class SpeedMatchExerciseWidget extends StatelessWidget {
  final List<String> matchKeys;
  final List<String> matchValues;
  final Set<String> matchedKeys;
  final Set<String> matchedValues;
  final String? selectedMatchKey;
  final String? selectedMatchVal;
  final ValueChanged<String> onKeySelected;
  final ValueChanged<String> onValSelected;

  const SpeedMatchExerciseWidget({
    super.key,
    required this.matchKeys,
    required this.matchValues,
    required this.matchedKeys,
    required this.matchedValues,
    required this.selectedMatchKey,
    required this.selectedMatchVal,
    required this.onKeySelected,
    required this.onValSelected,
  });

  @override
  Widget build(BuildContext context) {
    final palette = ThemeProvider.of(context).palette;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Keys column (e.g. concepts or terms)
        Expanded(
          child: Column(
            children: matchKeys.map((k) {
              final isMatched = matchedKeys.contains(k);
              final isSelected = (selectedMatchKey == k);

              Color cardBg = palette.cardBg;
              Color borderC = palette.border;

              if (isMatched) {
                cardBg = palette.success.withValues(alpha: 0.16);
                borderC = palette.success;
              } else if (isSelected) {
                cardBg = palette.brandPink.withValues(alpha: 0.16);
                borderC = palette.brandPink;
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Opacity(
                  opacity: isMatched ? 0.35 : 1.0,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: isMatched ? null : () => onKeySelected(k),
                    child: Container(
                      height: 58,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: borderC, width: 2),
                        boxShadow: [
                          BoxShadow(color: palette.border, offset: const Offset(0, 3), blurRadius: 0),
                        ],
                      ),
                      child: Text(
                        k,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: palette.textMain,
                          fontFamily: 'JetBrains Mono',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(width: 14),

        // Values column (e.g. explanations or pairs)
        Expanded(
          child: Column(
            children: matchValues.map((v) {
              final isMatched = matchedValues.contains(v);
              final isSelected = (selectedMatchVal == v);

              Color cardBg = palette.cardBg;
              Color borderC = palette.border;

              if (isMatched) {
                cardBg = palette.success.withValues(alpha: 0.16);
                borderC = palette.success;
              } else if (isSelected) {
                cardBg = palette.brandPink.withValues(alpha: 0.16);
                borderC = palette.brandPink;
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Opacity(
                  opacity: isMatched ? 0.35 : 1.0,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: isMatched ? null : () => onValSelected(v),
                    child: Container(
                      height: 58,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: borderC, width: 2),
                        boxShadow: [
                          BoxShadow(color: palette.border, offset: const Offset(0, 3), blurRadius: 0),
                        ],
                      ),
                      child: Text(
                        v,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: palette.textMain,
                          fontFamily: 'Cairo',
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
