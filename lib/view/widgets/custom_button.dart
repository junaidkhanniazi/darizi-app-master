import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isLoading;
  final bool isOutlined;
  final double? width;
  final double borderRadius;
  final double elevation;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.isOutlined = false,
    this.width,
    this.borderRadius = 12.0, // Slightly larger radius for a softer look
    this.elevation = 3.0, // Adjustable elevation for buttons
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeInOut,
        child: ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor:
                isOutlined ? AppColors.backgroundColor : AppColors.primaryColor,
            foregroundColor:
                isOutlined ? AppColors.primaryColor : AppColors.backgroundColor,
            elevation: isOutlined ? 1 : elevation,
            shadowColor: AppColors.primaryColor.withOpacity(0.2),
            side: isOutlined
                ? const BorderSide(color: AppColors.primaryColor, width: 1.5)
                : BorderSide.none,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadius),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          ),
          child: isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.backgroundColor),
                  ),
                )
              : Text(
                  text,
                  textAlign: TextAlign.center,
                  // Locale-aware style (Inter for English, Nastaliq for Urdu).
                  // Previously hardcoded 'Poppins', which is not bundled and
                  // silently broke Urdu rendering on every primary button.
                  style: AppTheme.buttonTextStyle.copyWith(
                    color: isOutlined
                        ? AppColors.primaryColor
                        : AppColors.backgroundColor,
                  ),
                ),
        ),
      ),
    );
  }
}
