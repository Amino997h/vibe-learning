import 'package:flutter/material.dart';
import 'services/theme_provider.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const ThemeProviderWidget(
      child: CodeDuolingoApp(),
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
