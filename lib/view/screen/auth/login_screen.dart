import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/assets/images/assetspath.dart';
import 'package:tailor_managment_system/core/constant/approutes/approutes.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/view%20model/provider/auth_provider.dart';
import 'package:tailor_managment_system/view%20model/provider/locale_provider.dart';
import 'package:tailor_managment_system/view/widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _rememberMe = false;

  @override
  void initState() {
    super.initState();
    _loadSavedCredentials();
  }

  Future<void> _loadSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();

    // Only the email is remembered. The password is NEVER persisted to disk.
    String? email = prefs.getString('remember_email');

    if (email != null) {
      setState(() {
        _emailController.text = email;
        _rememberMe = true;
      });
    }
  }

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

  // void _onLoginPressed(BuildContext context) {
  //   final email = _emailController.text.trim();
  //   final password = _passwordController.text.trim();

  //   if (email.isEmpty || !email.contains('@')) {
  //     _showToast('Enter a valid email address.');
  //     return;
  //   }

  //   if (password.isEmpty) {
  //     _showToast('Password is required.');
  //     return;
  //   }

  //   // Call AuthProvider's sign-in method
  //   Provider.of<AuthProvider>(context, listen: false).signIn(
  //     email: email,
  //     password: password,
  //     context: context,
  //   );
  // }

  void _onLoginPressed(BuildContext context) async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || !email.contains('@')) {
      _showToast(AppLocalizations.of(context).errEnterValidEmail);
      return;
    }

    if (password.isEmpty) {
      _showToast(AppLocalizations.of(context).errPasswordRequired);
      return;
    }

    final prefs = await SharedPreferences.getInstance();

    if (_rememberMe) {
      await prefs.setString('remember_email', email);
      await prefs.setString('remember_password', password);
    } else {
      await prefs.remove('remember_email');
      await prefs.remove('remember_password');
    }

    Provider.of<AuthProvider>(context, listen: false).signIn(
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
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  onPressed: () =>
                      context.read<LocaleProvider>().toggle(),
                  icon: const Icon(Icons.language,
                      size: 18, color: AppColors.primaryColor),
                  label: Text(
                    context.watch<LocaleProvider>().isUrdu
                        ? l.languageEnglish
                        : l.languageUrdu,
                    style: const TextStyle(color: AppColors.primaryColor),
                  ),
                ),
              ),
              Image.asset(
                Assetspath.logo,
                width: 200,
                height: 180,
              ),
              const SizedBox(height: 16),
              Text(
                l.loginTitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 26,
                      color: AppColors.textColor,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                l.loginSubtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.subtitleColor,
                    ),
              ),
              const SizedBox(height: 32),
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Checkbox(
                        value: _rememberMe,
                        onChanged: (value) {
                          setState(() {
                            _rememberMe = value ?? false;
                          });
                        },
                        activeColor: AppColors.primaryColor,
                      ),
                      Text(
                        l.rememberMe,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textColor,
                            ),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, AppRoutes.forgotPassword);
                    },
                    child: Text(
                      l.forgotPassword,
                      style: const TextStyle(
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              CustomButton(
                text: isLoading ? l.loggingIn : l.loginButton,
                isLoading: isLoading,
                onPressed: () {
                  if (!isLoading) {
                    _onLoginPressed(context);
                  }
                },
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    l.noAccount,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textColor,
                        ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, AppRoutes.signup);
                    },
                    child: Text(l.signupLink),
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
