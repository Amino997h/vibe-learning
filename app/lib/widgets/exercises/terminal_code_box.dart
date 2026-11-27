import 'package:flutter/material.dart';
import '../../services/theme_provider.dart';

class TerminalCodeBox extends StatelessWidget {
  final String code;
  final String filename;

  const TerminalCodeBox({
    super.key,
    required this.code,
    this.filename = 'main.py',
  });

  @override
  Widget build(BuildContext context) {
    final palette = ThemeProvider.of(context).palette;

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
          // شريط الماك بالألوان الثلاثة واسم الملف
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
                  filename,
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
          Padding(
            padding: const EdgeInsets.all(18),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                code,
                style: TextStyle(
                  color: palette.textMain,
                  fontFamily: 'JetBrains Mono',
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  height: 1.7,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
