import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/assets/images/assetspath.dart';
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
      backgroundColor: Colors.redAccent,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }

  void _onSignupPressed(BuildContext context) {
    if (!_isTermsAccepted) {
      _showToast('You must accept the Terms of Service to continue.');
      return;
    }

    final shopName = _shopNameController.text.trim();
    final shopAddress = _shopAddressController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (shopName.isEmpty) {
      _showToast('Shop Name is required.');
      return;
    }

    if (shopAddress.isEmpty) {
      _showToast('Shop Address is required.');
      return;
    }

    if (email.isEmpty || !email.contains('@')) {
      _showToast('Enter a valid email address.');
      return;
    }

    if (password.isEmpty) {
      _showToast('Password is required.');
      return;
    }

    if (password.length < 8) {
      _showToast('Password must be at least 8 characters long.');
      return;
    }

    if (!password.contains(RegExp(r'[A-Za-z]')) ||
        !password.contains(RegExp(r'\d'))) {
      _showToast('Password must include at least one letter and one number.');
      return;
    }

    if (password != confirmPassword) {
      _showToast('Passwords do not match.');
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
                  'Create an Account',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 26,
                        color: AppColors.textColor,
                        fontFamily: 'Poppins',
                      ),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  'Sign up now to get started with an account.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.subtitleColor,
                        fontFamily: 'Poppins',
                      ),
                ),
              ),
              const SizedBox(height: 32),
              CustomTextField(
                controller: _shopNameController,
                label: 'Shop Name',
                hint: 'Enter your shop name',
                isRequired: true,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _shopAddressController,
                label: 'Shop Address',
                hint: 'Enter your shop address',
                isRequired: true,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _emailController,
                label: 'Email Address',
                hint: 'Enter your email address',
                keyboardType: TextInputType.emailAddress,
                isRequired: true,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _passwordController,
                label: 'Password',
                hint: 'Enter your password',
                isPassword: true,
                isRequired: true,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _confirmPasswordController,
                label: 'Confirm Password',
                hint: 'Re-enter your password',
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
                    child: Text.rich(
                      TextSpan(
                        text: 'I have read and agree to the ',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontFamily: 'Poppins',
                              color: AppColors.textColor,
                            ),
                        children: const [
                          TextSpan(
                            text: 'Terms of Service',
                            style: TextStyle(
                              color: AppColors.primaryColor,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              CustomButton(
                text: isLoading ? 'Loading...' : 'Get Started',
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
                    "Already have an account? ",
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontFamily: 'Poppins',
                          color: AppColors.textColor,
                        ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text(
                      'Log in',
                      style: TextStyle(fontFamily: 'Poppins'),
                    ),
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
