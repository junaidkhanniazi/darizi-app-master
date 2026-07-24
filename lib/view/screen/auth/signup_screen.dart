import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/assets/images/assetspath.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/view%20model/provider/auth_provider.dart';
import 'package:tailor_managment_system/view/widgets/custom_button.dart';

import '../../widgets/custom_text_field.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _shopNameController = TextEditingController();
  final _shopAddressController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isTermsAccepted = false;

  void _showToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: AppColors.errorColor,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }

  void _onSignupPressed(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (!_isTermsAccepted) {
      _showToast(l.errAcceptTerms);
      return;
    }

    final shopName = _shopNameController.text.trim();
    final shopAddress = _shopAddressController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (shopName.isEmpty) {
      _showToast(l.errShopNameRequired);
      return;
    }

    if (shopAddress.isEmpty) {
      _showToast(l.errShopAddressRequired);
      return;
    }

    if (email.isEmpty || !email.contains('@')) {
      _showToast(l.errEnterValidEmail);
      return;
    }

    if (password.isEmpty) {
      _showToast(l.errPasswordRequired);
      return;
    }

    if (password.length < 8) {
      _showToast(l.errPasswordMinLength);
      return;
    }

    if (!password.contains(RegExp(r'[A-Za-z]')) ||
        !password.contains(RegExp(r'\d'))) {
      _showToast(l.errPasswordComplexity);
      return;
    }

    if (password != confirmPassword) {
      _showToast(l.errPasswordsDontMatch);
      return;
    }

    // Call the AuthProvider sign-up method
    Provider.of<AuthProvider>(context, listen: false).signUp(
      shopName: shopName,
      shopAddress: shopAddress,
      email: email,
      password: password,
      context: context,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = Provider.of<AuthProvider>(context).isLoading;
    final l = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Image.asset(
                  Assetspath.logo,
                  width: 200,
                  height: 180,
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  l.signupTitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 26,
                        color: AppColors.textColor,
                      ),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  l.signupSubtitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.subtitleColor,
                      ),
                ),
              ),
              const SizedBox(height: 32),
              CustomTextField(
                controller: _shopNameController,
                label: l.shopNameLabel,
                hint: l.shopNameHint,
                isRequired: true,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _shopAddressController,
                label: l.shopAddressLabel,
                hint: l.shopAddressHint,
                isRequired: true,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _emailController,
                label: l.emailLabel,
                hint: l.emailHint,
                keyboardType: TextInputType.emailAddress,
                isRequired: true,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _passwordController,
                label: l.passwordLabel,
                hint: l.passwordHint,
                isPassword: true,
                isRequired: true,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _confirmPasswordController,
                label: l.confirmPasswordLabel,
                hint: l.confirmPasswordHint,
                isPassword: true,
                isRequired: true,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Checkbox(
                    value: _isTermsAccepted,
                    onChanged: (value) {
                      setState(() {
                        _isTermsAccepted = value ?? false;
                      });
                    },
                    activeColor: AppColors.primaryColor,
                  ),
                  Expanded(
                    child: Text(
                      l.acceptTerms,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textColor,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              CustomButton(
                text: isLoading ? l.loggingIn : l.signupButton,
                isLoading: isLoading,
                onPressed: () {
                  if (!isLoading) {
                    _onSignupPressed(context);
                  }
                },
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    l.haveAccount,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textColor,
                        ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: Text(l.loginLink),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
