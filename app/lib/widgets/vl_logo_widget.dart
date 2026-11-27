import 'package:flutter/material.dart';

/// ويدجت الشعار الرسمي الموحد لتطبيق VL
/// مرسوم كـ Vector مباشر عبر CustomPainter بدون الحاجة لأي مكتبات خارجية
class VlLogoWidget extends StatelessWidget {
  final double size;
  final Color? color;
  final bool withWhiteBackground;
  final double borderRadius;

  const VlLogoWidget({
    super.key,
    this.size = 48.0,
    this.color,
    this.withWhiteBackground = true,
    this.borderRadius = 14.0,
  });

  @override
  Widget build(BuildContext context) {
    final waveColor = color ?? const Color(0xFFE44869);

    final content = CustomPaint(
      size: Size(size, size),
      painter: _VlWavePainter(color: waveColor),
    );

    if (!withWhiteBackground) {
      return SizedBox(width: size, height: size, child: content);
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: const Color(0xFFF0E8EB), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            offset: Offset(0, 3),
            blurRadius: 6,
          ),
        ],
      ),
      child: content,
    );
  }
}

class _VlWavePainter extends CustomPainter {
  final Color color;

  _VlWavePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    // الأصل مرسوم داخل viewBox بدقة 512x512
    final scale = size.width / 512.0;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 44.0 * scale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(86.0 * scale, 256.0 * scale)
      ..lineTo(144.0 * scale, 256.0 * scale)
      ..lineTo(210.0 * scale, 380.0 * scale)
      ..lineTo(292.0 * scale, 138.0 * scale)
      ..lineTo(292.0 * scale, 374.0 * scale)
      ..lineTo(426.0 * scale, 374.0 * scale);

    canvas.drawPath(path, paint);

    // نقطتي البداية والنهاية
    final circlePaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(86.0 * scale, 256.0 * scale), 14.0 * scale, circlePaint);
    canvas.drawCircle(Offset(426.0 * scale, 374.0 * scale), 14.0 * scale, circlePaint);
  }

  @override
  bool shouldRepaint(covariant _VlWavePainter oldDelegate) => oldDelegate.color != color;
}
