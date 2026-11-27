import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

class ThemeProvider extends ChangeNotifier {
  static const String _prefKey = 'app_theme_is_dark_v2';

  bool _isDark = false; // الوضع الفاتح هو الافتراضي تماماً

  bool get isDark => _isDark;
  AppPalette get palette => _isDark ? AppPalette.dark : AppPalette.light;

  ThemeProvider() {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isDark = prefs.getBool(_prefKey) ?? false; // الوضع الفاتح دائماً كافتراضي
      notifyListeners();
    } catch (_) {}
  }

  Future<void> toggleTheme() async {
    _isDark = !_isDark;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefKey, _isDark);
    } catch (_) {}
  }

  Future<void> setTheme(bool isDark) async {
    if (_isDark == isDark) return;
    _isDark = isDark;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefKey, _isDark);
    } catch (_) {}
  }

  static ThemeProvider of(BuildContext context) {
    final inherited = context.dependOnInheritedWidgetOfExactType<_InheritedThemeProvider>();
    assert(inherited != null, 'No ThemeProvider found in context');
    return inherited!.provider;
  }
}

class ThemeProviderWidget extends StatefulWidget {
  final Widget child;

  const ThemeProviderWidget({super.key, required this.child});

  @override
  State<ThemeProviderWidget> createState() => _ThemeProviderWidgetState();
}

class _ThemeProviderWidgetState extends State<ThemeProviderWidget> {
  late final ThemeProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = ThemeProvider();
    _provider.addListener(_onThemeChanged);
  }

  void _onThemeChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _provider.removeListener(_onThemeChanged);
    _provider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _InheritedThemeProvider(
      provider: _provider,
      child: widget.child,
    );
  }
}

class _InheritedThemeProvider extends InheritedWidget {
  final ThemeProvider provider;

  const _InheritedThemeProvider({
    required this.provider,
    required super.child,
  });

  @override
  bool updateShouldNotify(covariant _InheritedThemeProvider oldWidget) {
    return true;
  }
}
