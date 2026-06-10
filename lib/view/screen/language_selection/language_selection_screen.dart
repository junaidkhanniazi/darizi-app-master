import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/assets/images/assetspath.dart';
import 'package:tailor_managment_system/core/constant/apptheme/app_dimens.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/core/constant/approutes/approutes.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/view%20model/provider/locale_provider.dart';
import 'package:tailor_managment_system/view%20model/provider/onboarding_provider.dart';

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  State<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  String? _selectedLanguageCode;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    // Pre-select the currently active locale if any
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    _selectedLanguageCode = localeProvider.locale?.languageCode ?? 'en';
  }

  Future<void> _confirm() async {
    if (_selectedLanguageCode == null || _isSaving) return;
    setState(() => _isSaving = true);

    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final onboardingProvider =
        Provider.of<OnboardingProvider>(context, listen: false);

    await localeProvider.setLocale(Locale(_selectedLanguageCode!));
    await onboardingProvider.completeLanguageSelection();

    if (mounted) {
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final size = MediaQuery.of(context).size;
    final isTablet = size.width >= 600;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isTablet ? 80 : AppDimens.gap24,
              vertical: AppDimens.gap24,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: AppDimens.gap24),

                  // Logo
                  Image.asset(
                    Assetspath.logo,
                    width: isTablet ? 120 : 90,
                    height: isTablet ? 120 : 90,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Container(
                      width: isTablet ? 120 : 90,
                      height: isTablet ? 120 : 90,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.checkroom_rounded,
                        size: 48,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.gap24),

                  // Heading
                  Text(
                    l10n.selectLanguageTitle,
                    style: AppTheme.headingStyle.copyWith(
                      fontSize: isTablet ? 28 : 22,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppDimens.gap8),
                  Text(
                    l10n.selectLanguageSubtitle,
                    style: AppTheme.subtitleStyle.copyWith(
                      fontSize: isTablet ? 15 : 13,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppDimens.gap24),

                  // English tile
                  _LanguageTile(
                    languageCode: 'en',
                    label: l10n.languageEnglish,
                    nativeLabel: 'English',
                    flag: '🇺🇸',
                    isSelected: _selectedLanguageCode == 'en',
                    onTap: () => setState(() => _selectedLanguageCode = 'en'),
                  ),
                  const SizedBox(height: AppDimens.gap12),

                  // Urdu tile
                  _LanguageTile(
                    languageCode: 'ur',
                    label: l10n.languageUrdu,
                    nativeLabel: 'اردو',
                    flag: '🇵🇰',
                    isSelected: _selectedLanguageCode == 'ur',
                    onTap: () => setState(() => _selectedLanguageCode = 'ur'),
                  ),

                  const SizedBox(height: AppDimens.gap24),

                  // Confirm button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _selectedLanguageCode != null && !_isSaving
                          ? _confirm
                          : null,
                      child: _isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Text(
                              l10n.commonContinue,
                              style: AppTheme.buttonTextStyle,
                            ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.gap24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageTile extends StatelessWidget {
  final String languageCode;
  final String label;
  final String nativeLabel;
  final String flag;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageTile({
    required this.languageCode,
    required this.label,
    required this.nativeLabel,
    required this.flag,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.gap16,
          vertical: AppDimens.gap16,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryColor.withOpacity(0.06)
              : AppColors.cardColor,
          borderRadius: BorderRadius.circular(AppDimens.radiusCard),
          border: Border.all(
            color: isSelected ? AppTheme.primaryColor : Colors.grey.shade200,
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected ? AppDimens.cardShadow : null,
        ),
        child: Row(
          children: [
            // Flag
            Text(flag, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: AppDimens.gap16),

            // Labels
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nativeLabel,
                    style: AppTheme.headingStyle.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    label,
                    style: AppTheme.subtitleStyle.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),

            // Radio indicator
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color:
                      isSelected ? AppTheme.primaryColor : Colors.grey.shade400,
                  width: 2,
                ),
                color: isSelected ? AppTheme.primaryColor : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
