import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'services/theme_provider.dart';
import 'services/locale_provider.dart';
import 'services/sound_service.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase initialization error: $e');
  }

  SoundService.init();

  runApp(
    const LocaleProviderWidget(
      child: ThemeProviderWidget(
        child: CodeDuolingoApp(),
      ),
    ),
  );
}

class CodeDuolingoApp extends StatelessWidget {
  const CodeDuolingoApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ThemeProvider.of(context);
    final palette = theme.palette;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Vibe Learning',
      theme: ThemeData(
        fontFamily: 'Cairo',
        brightness: theme.isDark ? Brightness.dark : Brightness.light,
        scaffoldBackgroundColor: palette.background,
        colorScheme: theme.isDark
            ? ColorScheme.dark(
                primary: palette.brandPink,
                secondary: palette.brandLightPink,
                surface: palette.cardBg,
              )
            : ColorScheme.light(
                primary: palette.brandPink,
                secondary: palette.brandDarkPink,
                surface: palette.cardBg,
              ),
      ),
      home: const HomeScreen(),
    );
  }
}
