import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/app_dimens.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/view/widgets/custom_oval_button.dart';

/// A reusable customer row card.
///
/// [onDetailsPressed]  — primary action (e.g. open invoice, open order detail).
/// [onWhatsApp]        — optional WhatsApp share button.
/// [onCustomerTap]     — optional: tapping the avatar / name area navigates to
///                       the customer's profile. When provided the leading
///                       avatar + name section becomes tappable and shows a
///                       subtle visual affordance so the owner knows it is
///                       interactive. The Details button action is unaffected.
class CustomContainer extends StatelessWidget {
  final String name;
  final String phone;
  final String? buttonText;
  final VoidCallback? onDetailsPressed;
  final VoidCallback? onWhatsApp;

  /// Optional. When set, tapping the customer name / avatar opens the customer
  /// profile. The existing [onDetailsPressed] action is preserved unchanged.
  final VoidCallback? onCustomerTap;

  const CustomContainer({
    super.key,
    required this.name,
    required this.phone,
    this.onDetailsPressed,
    this.buttonText,
    this.onWhatsApp,
    this.onCustomerTap,
  });

  /// First letter of the name, for the leading avatar.
  String get _initial {
    final trimmed = name.trim();
    return trimmed.isEmpty ? '?' : trimmed[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    // The left section (avatar + name/phone) is optionally tappable.
    final Widget leadingInfo = Row(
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
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.headingStyle.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        // Subtle underline hint when tappable.
                        decoration: onCustomerTap != null
                            ? TextDecoration.underline
                            : TextDecoration.none,
                        decorationColor:
                            AppColors.primaryColor.withOpacity(0.5),
                      ),
                    ),
                  ),
                  if (onCustomerTap != null) ...[
                    const SizedBox(width: 4),
                    Icon(SolarIconsOutline.user,
                      size: 13,
                      color: AppColors.primaryColor.withOpacity(0.6),
                    ),
                  ],
                ],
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
      ],
    );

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
          // Left section: tappable when onCustomerTap is provided.
          Expanded(
            child: onCustomerTap != null
                ? GestureDetector(
                    onTap: onCustomerTap,
                    behavior: HitTestBehavior.opaque,
                    child: leadingInfo,
                  )
                : leadingInfo,
          ),
          // Actions: WhatsApp (optional) + Details button.
          if (onWhatsApp != null)
            IconButton(
              tooltip: AppLocalizations.of(context).shareOnWhatsApp,
              icon: const Icon(SolarIconsOutline.chatRound,
                  color: AppColors.whatsappGreen),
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
