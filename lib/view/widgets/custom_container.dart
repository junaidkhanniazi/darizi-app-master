import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/view/widgets/custom_oval_button.dart';

class CustomContainer extends StatelessWidget {
  final String name;
  final String phone;
  final String? buttonText;
  final VoidCallback? onDetailsPressed;

  const CustomContainer({
    super.key,
    required this.name,
    required this.phone,
    this.onDetailsPressed,
    this.buttonText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Customer Details
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: AppTheme.headingStyle.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                phone,
                style: AppTheme.subtitleStyle.copyWith(
                  fontSize: 14,
                  color: AppColors.subtitleColor,
                ),
              ),
            ],
          ),
          // Details Button
          CustomOvalButton(onPressed: onDetailsPressed ?? () {}, text: buttonText ?? 'Details'),
        ],
      ),
    );
  }
}
