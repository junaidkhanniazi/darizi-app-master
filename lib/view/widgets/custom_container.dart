import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/app_dimens.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/view/widgets/custom_oval_button.dart';

class CustomContainer extends StatelessWidget {
  final String name;
  final String phone;
  final String? buttonText;
  final VoidCallback? onDetailsPressed;
  final VoidCallback? onWhatsApp;

  const CustomContainer({
    super.key,
    required this.name,
    required this.phone,
    this.onDetailsPressed,
    this.buttonText,
    this.onWhatsApp,
  });

  /// First letter of the name, for the leading avatar.
  String get _initial {
    final trimmed = name.trim();
    return trimmed.isEmpty ? '?' : trimmed[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimens.gap12),
      padding: const EdgeInsets.all(AppDimens.gap16),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        boxShadow: AppDimens.cardShadow,
      ),
      child: Row(
        children: [
          // Leading initial avatar for quicker visual scanning.
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.primaryColor.withOpacity(0.1),
            child: Text(
              _initial,
              style: AppTheme.headingStyle.copyWith(
                fontSize: 18,
                color: AppColors.primaryColor,
              ),
            ),
          ),
          const SizedBox(width: AppDimens.gap12),
          // Customer details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.headingStyle.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppDimens.gap4),
                Text(
                  phone,
                  style: AppTheme.subtitleStyle.copyWith(
                    fontSize: 14,
                    color: AppColors.subtitleColor,
                  ),
                ),
              ],
            ),
          ),
          // Actions: WhatsApp (optional) + Details
          if (onWhatsApp != null)
            IconButton(
              tooltip: AppLocalizations.of(context).shareOnWhatsApp,
              icon: const HugeIcon(icon: HugeIcons.strokeRoundedBubbleChat, color: Color(0xFF25D366)),
              onPressed: onWhatsApp,
            ),
          CustomOvalButton(
            onPressed: onDetailsPressed ?? () {},
            text: buttonText ?? AppLocalizations.of(context).details,
          ),
        ],
      ),
    );
  }
}
