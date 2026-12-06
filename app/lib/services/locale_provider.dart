import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider extends ChangeNotifier {
  static const String _prefKey = 'app_locale_code_v1';

  String _localeCode = 'ar';

  String get localeCode => _localeCode;
  bool get isEnglish => _localeCode == 'en';
  bool get isArabic => _localeCode == 'ar';
  TextDirection get textDirection =>
      isEnglish ? TextDirection.ltr : TextDirection.rtl;

  LocaleProvider() {
    _loadLocale();
  }

  /// Helper to pick Arabic or English text cleanly.
  String t(String ar, String en) => isEnglish ? en : ar;

  Future<void> _loadLocale() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_prefKey);
      if (saved == 'en' || saved == 'ar') {
        _localeCode = saved!;
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> toggleLocale() async {
    _localeCode = isEnglish ? 'ar' : 'en';
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, _localeCode);
    } catch (_) {}
  }

  static LocaleProvider of(BuildContext context) {
    final inherited =
        context.dependOnInheritedWidgetOfExactType<_InheritedLocaleProvider>();
    assert(inherited != null, 'No LocaleProvider found in context');
    return inherited!.provider;
  }
}

class LocaleProviderWidget extends StatefulWidget {
  final Widget child;

  const LocaleProviderWidget({super.key, required this.child});

  @override
  State<LocaleProviderWidget> createState() => _LocaleProviderWidgetState();
}

class _LocaleProviderWidgetState extends State<LocaleProviderWidget> {
  late final LocaleProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = LocaleProvider();
  }

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _provider,
      builder: (context, _) {
        return _InheritedLocaleProvider(
          provider: _provider,
          child: widget.child,
        );
      },
    );
  }
}

class _InheritedLocaleProvider extends InheritedWidget {
  final LocaleProvider provider;

  const _InheritedLocaleProvider({
    required this.provider,
    required super.child,
  });

  @override
  bool updateShouldNotify(_InheritedLocaleProvider oldWidget) => true;
}
