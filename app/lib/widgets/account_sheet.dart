import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../services/theme_provider.dart';
import '../constants/app_constants.dart';

class AccountSheet extends StatefulWidget {
  final VoidCallback onDataChanged;

  const AccountSheet({super.key, required this.onDataChanged});

  static void show(BuildContext context, VoidCallback onDataChanged) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AccountSheet(onDataChanged: onDataChanged),
    );
  }

  @override
  State<AccountSheet> createState() => _AccountSheetState();
}

class _AccountSheetState extends State<AccountSheet> {
  bool _isProcessing = false;

  Future<void> _handleGoogleSignIn(AppPalette palette) async {
    setState(() => _isProcessing = true);
    try {
      final credential = await AuthService.instance.signInWithGoogle();
      if (!mounted) return;

      if (credential != null && credential.user != null) {
        // فحص ما إذا كان هناك مستويات أو نقاط XP محفوظة في السحابة
        final cloudData = await AuthService.instance.fetchUserData();
        if (!mounted) return;

        if (cloudData != null) {
          // 1. استرجاع نقاط XP المحفوظة في السحابة
          if (cloudData.containsKey('xp') && cloudData['xp'] is num) {
            final cloudXp = (cloudData['xp'] as num).toInt();
            final localXp = await UserProgressService.getXp();
            // نأخذ القيمة الأكبر أو السحابية
            if (cloudXp > localXp) {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setInt('user_total_xp', cloudXp);
            } else if (localXp > cloudXp) {
              await AuthService.instance.saveUserXp(localXp);
            }
          }

          // 2. استرجاع المستويات المحفوظة:
          if (cloudData.containsKey('levels') && cloudData['levels'] is Map) {
            final rawLevels = cloudData['levels'] as Map;
            final Map<String, String> cloudLevels = rawLevels.map((k, v) => MapEntry(k.toString(), v.toString()));
            if (cloudLevels.isNotEmpty) {
              await UserProgressService.restoreCloudLevels(cloudLevels);
            }
          }

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text(
                  'تمت مزامنة واسترجاع مستواك ونقاط XP بنجاح من السحابة!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                backgroundColor: palette.success,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            );
          }
        } else {
          // رفع المستويات الحالية ونقاط XP إلى السحابة لأول مرة
          final currentLevels = await UserProgressService.getAllSavedLevels();
          final currentXp = await UserProgressService.getXp();
          await AuthService.instance.saveUserData(
            languageLevels: currentLevels,
            xp: currentXp,
          );
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text(
                  'تم تسجيل الدخول وحفظ مستواك ونقاط XP في السحابة!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                backgroundColor: palette.brandPink,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            );
          }
        }
        widget.onDataChanged();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'تعذر تسجيل الدخول: $e',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            backgroundColor: palette.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _handleSignOut(AppPalette palette) async {
    setState(() => _isProcessing = true);
    await AuthService.instance.signOut();
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'تم تسجيل الخروج بنجاح',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: palette.textMuted,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
    setState(() => _isProcessing = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context);
    final palette = theme.palette;
    final user = AuthService.instance.currentUser;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        decoration: BoxDecoration(
          color: palette.cardBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          border: Border.all(color: palette.border, width: 2),
        ),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // مقبض السحب العلوي
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: palette.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 24),

            if (user != null) ...[
              // المستخدم مسجل الدخول
              Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: palette.brandPink.withValues(alpha: 0.15),
                    backgroundImage: user.photoURL != null ? NetworkImage(user.photoURL!) : null,
                    child: user.photoURL == null
                        ? Icon(Icons.person_rounded, size: 34, color: palette.brandPink)
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.displayName ?? 'مستخدم Vibe Learning',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: palette.textMain,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user.email ?? '',
                          style: TextStyle(
                            fontSize: 13,
                            color: palette.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: palette.success.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'متصل بالسحابة',
                      style: TextStyle(
                        color: palette.success,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: palette.background,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: palette.border, width: 1.5),
                ),
                child: Row(
                  children: [
                    Icon(Icons.cloud_done_rounded, color: palette.success, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'يتم حفظ مستواك الحالي في كل لغة سحابياً. عند إعادة تثبيت التطبيق، ستستأنف من بداية مستواك الحالي.',
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.4,
                          color: palette.textMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // زر تسجيل الخروج
              SizedBox(
                height: 52,
                child: OutlinedButton(
                  onPressed: _isProcessing ? null : () => _handleSignOut(palette),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: palette.error,
                    side: BorderSide(color: palette.error.withValues(alpha: 0.5), width: 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _isProcessing
                      ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text(
                          'تسجيل الخروج',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                        ),
                ),
              ),
            ] else ...[
              // المستخدم غير مسجل - شاشة الحث على تسجيل الدخول
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: palette.brandPink.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.cloud_sync_rounded,
                    size: 38,
                    color: palette.brandPink,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'احفظ مستواك السحابي',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: palette.textMain,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'سجّل دخولك لحفظ المستوى الذي وصلت إليه (مثلاً B1) بحيث إذا حذفت التطبيق أو قمت بتغيير هاتفك، تعود إلى بداية مستواك تلقائياً!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: palette.textMuted,
                  height: 1.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 24),

              // زر تسجيل الدخول عبر Google
              SizedBox(
                height: 54,
                child: ElevatedButton(
                  onPressed: _isProcessing ? null : () => _handleGoogleSignIn(palette),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: palette.cardBg,
                    foregroundColor: palette.textMain,
                    elevation: 0,
                    side: BorderSide(color: palette.border, width: 2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: _isProcessing
                      ? SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: palette.brandPink,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.g_mobiledata_rounded,
                              size: 34,
                              color: Color(0xFF4285F4),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'تسجيل الدخول عبر Google',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: palette.textMain,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
