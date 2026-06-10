import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tracks whether the user has completed onboarding and language selection.
/// Persisted via SharedPreferences so the flows are only shown once.
class OnboardingProvider with ChangeNotifier {
  static const String _onboardingKey = 'onboarding_completed';
  static const String _languageSelectedKey = 'language_selection_completed';

  bool _onboardingCompleted = false;
  bool _languageSelectionCompleted = false;

  bool get onboardingCompleted => _onboardingCompleted;
  bool get languageSelectionCompleted => _languageSelectionCompleted;

  /// Load saved state at app startup (call before runApp).
  Future<void> loadState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _onboardingCompleted = prefs.getBool(_onboardingKey) ?? false;
      _languageSelectionCompleted =
          prefs.getBool(_languageSelectedKey) ?? false;
    } catch (_) {
      // Ignore; defaults to false — will show flows again.
    }
    notifyListeners();
  }

  /// Call when the user completes or skips onboarding slides.
  Future<void> completeOnboarding() async {
    _onboardingCompleted = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_onboardingKey, true);
    } catch (_) {}
  }

  /// Call when the user confirms their language selection.
  Future<void> completeLanguageSelection() async {
    _languageSelectionCompleted = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_languageSelectedKey, true);
    } catch (_) {}
  }

  /// True when both onboarding and language selection have been completed,
  /// meaning the app can go straight to normal flow on future launches.
  bool get isFirstTimeFlowDone =>
      _onboardingCompleted && _languageSelectionCompleted;
}
