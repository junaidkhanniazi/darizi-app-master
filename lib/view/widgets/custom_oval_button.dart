import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/app_dimens.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';

class CustomOvalButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String text;

  const CustomOvalButton({
    super.key,
    required this.onPressed,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryColor.withOpacity(0.9),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusPill),
        ),
        padding:
            const EdgeInsets.symmetric(horizontal: AppDimens.gap16, vertical: 8),
      ),
      child: Text(
        text,
        style: AppTheme.subtitleStyle.copyWith(
          fontSize: 12,
          color: Colors.white,
        ),
      ),
    );
  }
}
