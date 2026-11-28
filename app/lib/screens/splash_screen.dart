import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../services/theme_provider.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _idleController;
  late Animation<double> _breatheAnimation;
  late Animation<double> _tiltAnimation;
  late Animation<double> _shadowScaleAnimation;

  late AnimationController _entryController;
  late Animation<double> _entryScale;
  late Animation<double> _textFade;

  @override
  void initState() {
    super.initState();

    // دورة حركة التنفس والتمايل المستمرة مثل الـ GIF المرجعي
    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..repeat(reverse: true);

    // حركة التنفس الصاعدة والهابطة
    _breatheAnimation = Tween<double>(begin: 0.0, end: -14.0).animate(
      CurvedAnimation(parent: _idleController, curve: Curves.easeInOutSine),
    );

    // تمايل الرأس والنظارة
    _tiltAnimation = Tween<double>(begin: -0.04, end: 0.04).animate(
      CurvedAnimation(parent: _idleController, curve: Curves.easeInOutSine),
    );

    // الظل الديناميكي المتمدد والمنكمش
    _shadowScaleAnimation = Tween<double>(begin: 1.0, end: 0.78).animate(
      CurvedAnimation(parent: _idleController, curve: Curves.easeInOutSine),
    );

    // تحكم الدخول والانتقال
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );

    _entryScale = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(0.0, 0.45, curve: Curves.easeOutBack),
      ),
    );

    _textFade = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.35, 0.75, curve: Curves.easeIn),
    );

    _entryController.forward().then((_) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            PageRouteBuilder(
              transitionDuration: const Duration(milliseconds: 450),
              pageBuilder: (context, anim, secAnim) => const HomeScreen(),
              transitionsBuilder: (context, animation, secAnimation, child) {
                return FadeTransition(opacity: animation, child: child);
              },
            ),
          );
        }
      });
    });
  }

  @override
  void dispose() {
    _idleController.dispose();
    _entryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context);
    final palette = theme.palette;

    return Scaffold(
      backgroundColor: palette.background,
      body: Center(
        child: AnimatedBuilder(
          animation: Listenable.merge([_idleController, _entryController]),
          builder: (context, child) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // مجمع الحرباء والظل التفاعلي
                SizedBox(
                  height: 195,
                  width: 195,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // الظل الديناميكي
                      Positioned(
                        bottom: 6,
                        child: Transform.scale(
                          scaleX: _shadowScaleAnimation.value,
                          scaleY: _shadowScaleAnimation.value * 0.85,
                          child: Container(
                            width: 110,
                            height: 18,
                            decoration: BoxDecoration(
                              color: (palette.isDark ? Colors.black : palette.brandPink)
                                  .withValues(alpha: palette.isDark ? 0.35 : 0.16),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                      ),

                      // شخصية الحرباء بحركات الصعود والتمايل مثل الـ GIF
                      Positioned(
                        top: 14 + _breatheAnimation.value,
                        child: Transform.scale(
                          scale: _entryScale.value,
                          child: Transform.rotate(
                            angle: _tiltAnimation.value * math.pi,
                            child: Image.asset(
                              'assets/images/chameleon_logo_transparent.png',
                              width: 148,
                              height: 148,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // اسم التطبيق
                FadeTransition(
                  opacity: _textFade,
                  child: Column(
                    children: [
                      Text(
                        'Vibe Learning',
                        style: TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          color: palette.textMain,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'تعلّم البرمجة بمتعة وتدرّج',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: palette.brandPink,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
