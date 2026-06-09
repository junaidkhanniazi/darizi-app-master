import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/assets/images/assetspath.dart';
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
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textColor),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text(
          'Change Password',
          style: TextStyle(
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
                'Change Password',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 26,
                      color: AppColors.textColor,
                      fontFamily: 'Poppins',
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Please enter your current password and set a new password. The new password must be at least 8 characters long with a mix of letters and numbers.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.subtitleColor,
                      fontFamily: 'Poppins',
                    ),
              ),
              const SizedBox(height: 32),
              CustomTextField(
                label: 'Current Password',
                hint: 'Enter your current password',
                controller: _currentPasswordController,
                isPassword: true,
                isRequired: true,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'New Password',
                hint: 'Enter your new password',
                controller: _newPasswordController,
                isPassword: true,
                isRequired: true,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Confirm New Password',
                hint: 'Re-enter your new password',
                controller: _confirmPasswordController,
                isPassword: true,
                isRequired: true,
              ),
              const SizedBox(height: 24),
              CustomButton(
                text: 'Submit',
                onPressed: () {
                  final newPassword = _newPasswordController.text;
                  final confirmPassword = _confirmPasswordController.text;

                  if (newPassword.length < 8) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text(
                            'Password must be at least 8 characters long.')));
                    return;
                  }

                  if (!newPassword.contains(RegExp(r'[A-Za-z]')) ||
                      !newPassword.contains(RegExp(r'\d'))) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text(
                            'Password must include at least one letter and one number.')));
                    return;
                  }

                  if (newPassword != confirmPassword) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Passwords do not match.')));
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
