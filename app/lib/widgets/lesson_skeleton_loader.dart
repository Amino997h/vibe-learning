import 'package:flutter/material.dart';
import '../services/theme_provider.dart';
import '../services/locale_provider.dart';

class LessonSkeletonLoader extends StatefulWidget {
  const LessonSkeletonLoader({super.key});

  @override
  State<LessonSkeletonLoader> createState() => _LessonSkeletonLoaderState();
}

class _LessonSkeletonLoaderState extends State<LessonSkeletonLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();

    _animation = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildShimmerBox({
    required double width,
    required double height,
    required Color baseColor,
    required Color highlightColor,
    double borderRadius = 8,
    EdgeInsetsGeometry? margin,
  }) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: width,
          height: height,
          margin: margin,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: LinearGradient(
              begin: Alignment(_animation.value - 1, 0),
              end: Alignment(_animation.value + 1, 0),
              colors: [
                baseColor,
                highlightColor,
                baseColor,
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeProvider.of(context).palette;
    final baseColor = palette.shimmerBase;
    final highlightColor = palette.shimmerHighlight;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: palette.background,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. شريط التقدم العلوي
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 12, 0),
                child: Row(
                  children: [
                    _buildShimmerBox(
                      width: 28,
                      height: 28,
                      borderRadius: 10,
                      baseColor: baseColor,
                      highlightColor: highlightColor,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildShimmerBox(
                        width: double.infinity,
                        height: 14,
                        borderRadius: 999,
                        baseColor: baseColor,
                        highlightColor: highlightColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    _buildShimmerBox(
                      width: 44,
                      height: 14,
                      borderRadius: 999,
                      baseColor: baseColor,
                      highlightColor: highlightColor,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // 2. محتوى السؤال
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // الوسوم
                    Row(
                      children: [
                        _buildShimmerBox(
                          width: 108,
                          height: 30,
                          borderRadius: 999,
                          baseColor: baseColor,
                          highlightColor: highlightColor,
                        ),
                        const SizedBox(width: 8),
                        _buildShimmerBox(
                          width: 96,
                          height: 30,
                          borderRadius: 999,
                          baseColor: baseColor,
                          highlightColor: highlightColor,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // أسطر نص السؤال
                    _buildShimmerBox(
                      width: double.infinity,
                      height: 22,
                      borderRadius: 8,
                      baseColor: baseColor,
                      highlightColor: highlightColor,
                    ),
                    const SizedBox(height: 8),
                    _buildShimmerBox(
                      width: 220,
                      height: 22,
                      borderRadius: 8,
                      baseColor: baseColor,
                      highlightColor: highlightColor,
                    ),
                    const SizedBox(height: 18),

                    // صندوق الكود (Terminal code card)
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: palette.codeBg,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: palette.border, width: 1.5),
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildShimmerBox(
                            width: 260,
                            height: 16,
                            borderRadius: 6,
                            baseColor: baseColor,
                            highlightColor: highlightColor,
                          ),
                          const SizedBox(height: 12),
                          _buildShimmerBox(
                            width: 180,
                            height: 16,
                            borderRadius: 6,
                            baseColor: baseColor,
                            highlightColor: highlightColor,
                          ),
                          const SizedBox(height: 12),
                          _buildShimmerBox(
                            width: 220,
                            height: 16,
                            borderRadius: 6,
                            baseColor: baseColor,
                            highlightColor: highlightColor,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // شارة التحميل التفاعلية بالذكاء الاصطناعي
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: palette.brandPink.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.auto_awesome_rounded, color: palette.brandDarkPink, size: 20),
                          const SizedBox(width: 10),
                          Text(
                            LocaleProvider.of(context).t(
                              'نُجهّز لك تمريناً جديداً بالذكاء الاصطناعي…',
                              'Preparing a new AI exercise for you…',
                            ),
                            style: TextStyle(
                              color: palette.isDark ? palette.brandLightPink : palette.brandDarkPink,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 3. الخيارات
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    _buildShimmerBox(
                      width: double.infinity,
                      height: 64,
                      borderRadius: 18,
                      baseColor: baseColor,
                      highlightColor: highlightColor,
                    ),
                    const SizedBox(height: 12),
                    _buildShimmerBox(
                      width: double.infinity,
                      height: 64,
                      borderRadius: 18,
                      baseColor: baseColor,
                      highlightColor: highlightColor,
                    ),
                    const SizedBox(height: 12),
                    _buildShimmerBox(
                      width: double.infinity,
                      height: 64,
                      borderRadius: 18,
                      baseColor: baseColor,
                      highlightColor: highlightColor,
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // 4. زر التحقق السفلي
              Container(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: palette.borderSubtle, width: 1.5)),
                ),
                child: Container(
                  height: 58,
                  decoration: BoxDecoration(
                    color: palette.border,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    LocaleProvider.of(context).t('تحقق', 'Check'),
                    style: TextStyle(
                      color: palette.textMuted,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
