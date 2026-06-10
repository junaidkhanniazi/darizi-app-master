import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/app_dimens.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/core/constant/approutes/approutes.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/view%20model/provider/onboarding_provider.dart';
import 'package:provider/provider.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  static const int _totalPages = 3;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() => _currentPage = index);
  }

  void _goToNext() {
    if (_currentPage < _totalPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _finishOnboarding();
    }
  }

  void _finishOnboarding() {
    final provider = Provider.of<OnboardingProvider>(context, listen: false);
    provider.completeOnboarding();
    Navigator.pushReplacementNamed(context, AppRoutes.languageSelection);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final size = MediaQuery.of(context).size;
    final isTablet = size.width >= 600;

    final pages = [
      _OnboardingPageData(
        imagePath: 'assets/images/illustration1.png',
        title: l10n.onboardingTitle1,
        description: l10n.onboardingDesc1,
      ),
      _OnboardingPageData(
        imagePath: 'assets/images/illustration2.png',
        title: l10n.onboardingTitle2,
        description: l10n.onboardingDesc2,
      ),
      _OnboardingPageData(
        imagePath: 'assets/images/illustration3.png',
        title: l10n.onboardingTitle3,
        description: l10n.onboardingDesc3,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Skip button row
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isTablet ? AppDimens.gap24 : AppDimens.gap16,
                vertical: AppDimens.gap8,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (_currentPage < _totalPages - 1)
                    TextButton(
                      onPressed: _finishOnboarding,
                      child: Text(
                        l10n.onboardingSkip,
                        style: AppTheme.subtitleStyle.copyWith(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Page view
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: _onPageChanged,
                itemCount: _totalPages,
                itemBuilder: (context, index) {
                  return _OnboardingPage(
                    data: pages[index],
                    isTablet: isTablet,
                  );
                },
              ),
            ),

            // Bottom controls
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isTablet ? AppDimens.gap24 : AppDimens.gap16,
                vertical: AppDimens.gap24,
              ),
              child: Column(
                children: [
                  // Page indicator
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _totalPages,
                      (index) => _PageDot(isActive: index == _currentPage),
                    ),
                  ),
                  const SizedBox(height: AppDimens.gap24),

                  // Next / Get Started button
                  SizedBox(
                    width: isTablet ? 360 : double.infinity,
                    child: ElevatedButton(
                      onPressed: _goToNext,
                      child: Text(
                        _currentPage == _totalPages - 1
                            ? l10n.onboardingGetStarted
                            : l10n.commonNext,
                        style: AppTheme.buttonTextStyle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPageData {
  final String imagePath;
  final String title;
  final String description;

  const _OnboardingPageData({
    required this.imagePath,
    required this.title,
    required this.description,
  });
}

class _OnboardingPage extends StatelessWidget {
  final _OnboardingPageData data;
  final bool isTablet;

  const _OnboardingPage({required this.data, required this.isTablet});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final imageHeight = isTablet ? size.height * 0.45 : size.height * 0.42;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 60 : AppDimens.gap24,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Illustration
          SizedBox(
            height: imageHeight,
            child: Image.asset(
              data.imagePath,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => SizedBox(
                height: imageHeight,
                child: Icon(
                  Icons.image_not_supported_outlined,
                  size: 80,
                  color: AppColors.subtitleColor,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppDimens.gap24),

          // Title
          Text(
            data.title,
            style: AppTheme.headingStyle.copyWith(
              fontSize: isTablet ? 28 : 22,
              height: 1.3,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimens.gap12),

          // Description
          Text(
            data.description,
            style: AppTheme.subtitleStyle.copyWith(
              fontSize: isTablet ? 16 : 14,
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _PageDot extends StatelessWidget {
  final bool isActive;

  const _PageDot({required this.isActive});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: isActive ? 24 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: isActive
            ? AppTheme.primaryColor
            : AppTheme.primaryColor.withOpacity(0.25),
        borderRadius: BorderRadius.circular(AppDimens.radiusPill),
      ),
    );
  }
}
