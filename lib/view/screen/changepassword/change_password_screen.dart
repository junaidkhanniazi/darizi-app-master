import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/assets/images/assetspath.dart';
import 'package:tailor_managment_system/core/constant/nav_back_button.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/view%20model/provider/auth_provider.dart';
import 'package:tailor_managment_system/view/widgets/custom_button.dart';
import 'package:tailor_managment_system/view/widgets/custom_text_field.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  _ChangePasswordScreenState createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final TextEditingController _currentPasswordController =
      TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: HugeIcon(icon: backArrowIcon(context), color: AppColors.textColor),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Text(
          l.changePasswordTitle,
          style: const TextStyle(
              color: AppColors.textColor,
              fontSize: 20,
              fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          // Added to fix render overflow issue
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
              Text(
                l.changePasswordTitle,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 26,
                      color: AppColors.textColor,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                l.changePasswordSubtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.subtitleColor,
                    ),
              ),
              const SizedBox(height: 32),
              CustomTextField(
                label: l.currentPasswordLabel,
                hint: l.currentPasswordHint,
                controller: _currentPasswordController,
                isPassword: true,
                isRequired: true,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: l.newPasswordLabel,
                hint: l.newPasswordHint,
                controller: _newPasswordController,
                isPassword: true,
                isRequired: true,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: l.confirmNewPasswordLabel,
                hint: l.confirmNewPasswordHint,
                controller: _confirmPasswordController,
                isPassword: true,
                isRequired: true,
              ),
              const SizedBox(height: 24),
              CustomButton(
                text: l.changePasswordButton,
                onPressed: () {
                  final newPassword = _newPasswordController.text;
                  final confirmPassword = _confirmPasswordController.text;

                  if (newPassword.length < 8) {
                    Fluttertoast.showToast(msg: l.errPasswordMinLength);
                    return;
                  }

                  if (!newPassword.contains(RegExp(r'[A-Za-z]')) ||
                      !newPassword.contains(RegExp(r'\d'))) {
                    Fluttertoast.showToast(msg: l.errPasswordComplexity);
                    return;
                  }

                  if (newPassword != confirmPassword) {
                    Fluttertoast.showToast(msg: l.errPasswordsDontMatch);
                    return;
                  }

                  // Call the AuthProvider to change the password
                  Provider.of<AuthProvider>(context, listen: false)
                      .changePassword(
                    currentPassword: _currentPasswordController.text,
                    newPassword: newPassword,
                    context: context,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
}
