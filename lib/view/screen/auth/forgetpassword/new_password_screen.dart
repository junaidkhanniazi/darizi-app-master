import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/assets/images/assetspath.dart';
import 'package:tailor_managment_system/core/constant/approutes/approutes.dart';
import 'package:tailor_managment_system/view/widgets/custom_button.dart';
import 'package:tailor_managment_system/view/widgets/custom_text_field.dart';

class SetPasswordScreen extends StatefulWidget {
  const SetPasswordScreen({super.key});

  @override
  State<SetPasswordScreen> createState() => _SetPasswordScreenState();
}

class _SetPasswordScreenState extends State<SetPasswordScreen> {
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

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

  void _onSubmitPressed(BuildContext context) {
    final newPassword = _newPasswordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (newPassword.isEmpty || newPassword.length < 8) {
      _showToast('Password must be at least 8 characters long.');
      return;
    }

    if (newPassword != confirmPassword) {
      _showToast('Passwords do not match.');
      return;
    }

    Fluttertoast.showToast(
      msg: "Password updated successfully!",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.green,
      textColor: Colors.white,
      fontSize: 16.0,
    );

    Navigator.pushNamed(context, AppRoutes.passwordSuccess);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Padding(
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
                'Set New Password',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 26,
                      color: AppColors.textColor,
                      fontFamily: 'Poppins',
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Enter a new strong password. Password must be at least 8 characters long with a mix of letters and numbers.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.subtitleColor,
                      fontFamily: 'Poppins',
                    ),
              ),
              const SizedBox(height: 32),
              CustomTextField(
                controller: _newPasswordController,
                label: 'New Password',
                hint: 'Enter your new password',
                isPassword: true,
                isRequired: true,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _confirmPasswordController,
                label: 'Confirm New Password',
                hint: 'Re-enter your new password',
                isPassword: true,
                isRequired: true,
              ),
              const SizedBox(height: 24),
              CustomButton(
                text: 'Submit',
                onPressed: () {
                  _onSubmitPressed(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
