import 'package:flutter/material.dart';
import '../../constants/app_constants.dart';
import '../../services/user_service.dart';
import '../../services/theme_provider.dart';
import '../../services/sound_service.dart';

class LevelUpDialog extends StatelessWidget {
  final String languageName;
  final PromotionResult result;
  final int xpEarned;
  final int streakDays;
  final VoidCallback onContinue;

  const LevelUpDialog({
    super.key,
    required this.languageName,
    required this.result,
    required this.xpEarned,
    required this.streakDays,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    // تشغيل مؤثر الترقية
    SoundService.playLevelUp();

    final palette = ThemeProvider.of(context).palette;
    final accuracyPercent = result.successRate.toStringAsFixed(0);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Container(
        decoration: BoxDecoration(
          color: palette.cardBg,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: palette.border,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: palette.brandPink.withValues(alpha: 0.25),
              blurRadius: 30,
              spreadRadius: 2,
            ),
          ],
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top Badge / Icon
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        palette.brandPink,
                        palette.brandDarkPink,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: palette.brandPink.withValues(alpha: 0.45),
                        blurRadius: 20,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.military_tech_rounded,
                      size: 44,
                      color: Colors.white,
                    ),
                    Text(
                      result.newLevel,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Title
            Text(
              'ترقية مستحقة! 🎉',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: palette.textMain,
              ),
            ),
            const SizedBox(height: 8),

            // Subtitle
            Text(
              'وصلت إلى المستوى ${result.newLevel} في $languageName',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: palette.isDark ? palette.brandLightPink : palette.brandDarkPink,
              ),
            ),
            const SizedBox(height: 12),

            // Dynamic Description calculated directly from user answers
            Text(
              'أجبت على ${result.correctCount} تمرين بشكل صحيح من آخر ${result.recentCount} تمارين بنجاح. استحققتها بجدارة!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                height: 1.5,
                color: palette.textMuted,
              ),
            ),
            const SizedBox(height: 20),

            // Metrics row: Accuracy, XP, Streak
            Row(
              children: [
                _buildStatBox(
                  palette: palette,
                  icon: Icons.check_circle_outline_rounded,
                  iconColor: palette.successText,
                  label: 'الدقة',
                  value: '$accuracyPercent%',
                ),
                const SizedBox(width: 8),
                _buildStatBox(
                  palette: palette,
                  icon: Icons.bolt_rounded,
                  iconColor: palette.brandDarkPink,
                  label: 'نقاط XP',
                  value: '+$xpEarned',
                ),
                const SizedBox(width: 8),
                _buildStatBox(
                  palette: palette,
                  icon: Icons.local_fire_department_rounded,
                  iconColor: palette.xpYellow,
                  label: 'الحماسة',
                  value: '$streakDays يوماً',
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Confirm / Continue Button
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: onContinue,
                style: ElevatedButton.styleFrom(
                  backgroundColor: palette.brandPink,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'متابعة التعلم',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatBox({
    required AppPalette palette,
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(
          color: palette.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: palette.border,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: iconColor),
            const SizedBox(height: 6),
            Text(
              value,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: palette.textMain,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11,
                color: palette.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
