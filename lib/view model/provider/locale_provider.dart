import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Holds the app's active locale (English / Urdu) and persists the user's
/// choice in SharedPreferences. Registered in main.dart and read by MaterialApp
/// (`locale:`), which flips the whole app to RTL automatically for Urdu.
class LocaleProvider with ChangeNotifier {
  static const String _prefsKey = 'app_locale';

  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('ur'),
  ];

  Locale? _locale;

  /// Null = follow the device locale (resolved against [supportedLocales]).
  Locale? get locale => _locale;

  bool get isUrdu => _locale?.languageCode == 'ur';

  /// Load the saved locale at startup. Safe to call before runApp.
  Future<void> loadSavedLocale() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString(_prefsKey);
      if (code != null && (code == 'en' || code == 'ur')) {
        _locale = Locale(code);
      }
    } catch (_) {
      // Ignore — fall back to the device/default locale.
    }
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    if (locale.languageCode != 'en' && locale.languageCode != 'ur') return;
    _locale = locale;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, locale.languageCode);
    } catch (_) {
      // Persisting is best-effort.
    }
  }

  void toggle() {
    setLocale(isUrdu ? const Locale('en') : const Locale('ur'));
  }
}
