import 'package:flutter/material.dart';
import '../../services/theme_provider.dart';

class TypeMissingExerciseWidget extends StatelessWidget {
  final String code;
  final TextEditingController textController;
  final bool isAnswered;
  final bool isCorrect;
  final String expectedAnswer;

  const TypeMissingExerciseWidget({
    super.key,
    required this.code,
    required this.textController,
    required this.isAnswered,
    required this.isCorrect,
    required this.expectedAnswer,
  });

  @override
  Widget build(BuildContext context) {
    final palette = ThemeProvider.of(context).palette;

    String cleanCode = code.isNotEmpty ? code : '___';
    if (!cleanCode.contains('___') && !cleanCode.contains('____') && !cleanCode.contains('..')) {
      cleanCode = '$cleanCode ___';
    }

    final lines = cleanCode.split('\n');

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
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
                Text('main.py', style: TextStyle(fontFamily: 'JetBrains Mono', color: palette.textMuted, fontSize: 12)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: lines.map((line) {
                  final blankMatch = RegExp(r'(___+|\.\.+)').firstMatch(line);
                  if (blankMatch == null) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3.0),
                      child: Text(
                        line.isEmpty ? ' ' : line,
                        style: TextStyle(
                          color: palette.textMain,
                          fontFamily: 'JetBrains Mono',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          height: 1.6,
                        ),
                      ),
                    );
                  }

                  final before = line.substring(0, blankMatch.start);
                  final after = line.substring(blankMatch.end);

                  final inputBorderColor = isAnswered
                      ? (isCorrect ? palette.success : palette.error)
                      : palette.brandPink;
                  final inputBgColor = isAnswered
                      ? (isCorrect ? palette.success.withValues(alpha: 0.16) : palette.error.withValues(alpha: 0.16))
                      : palette.brandPink.withValues(alpha: 0.16);
                  final inputTextColor = isAnswered
                      ? (isCorrect ? palette.successText : palette.error)
                      : (palette.isDark ? palette.brandLightPink : palette.brandDarkPink);

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3.0),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          if (before.isNotEmpty)
                            Text(
                              before,
                              style: TextStyle(
                                color: palette.textMain,
                                fontFamily: 'JetBrains Mono',
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          Container(
                            constraints: const BoxConstraints(minWidth: 50, maxWidth: 120),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: inputBgColor,
                              borderRadius: BorderRadius.circular(9),
                              border: Border.all(color: inputBorderColor, width: 1.5),
                            ),
                            child: IntrinsicWidth(
                              child: TextField(
                                controller: textController,
                                enabled: !isAnswered,
                                autofocus: true,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: inputTextColor,
                                  fontSize: 16,
                                  fontFamily: 'JetBrains Mono',
                                  fontWeight: FontWeight.w800,
                                ),
                                decoration: InputDecoration(
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                  border: InputBorder.none,
                                  hintText: isAnswered ? expectedAnswer : '___',
                                  hintStyle: TextStyle(color: palette.textMuted),
                                ),
                              ),
                            ),
                          ),
                          if (after.isNotEmpty)
                            Text(
                              after,
                              style: TextStyle(
                                color: palette.textMain,
                                fontFamily: 'JetBrains Mono',
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
