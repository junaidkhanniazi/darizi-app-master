import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:tailor_managment_system/core/constant/apptheme/app_dimens.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';

/// A consistent, friendly empty-state used across owner list screens.
///
/// Callers always pass an already-localized [message] (e.g. `l.noOrders`) so
/// localization is preserved. Uses only existing palette colors.
class EmptyState extends StatelessWidget {
  final HugeIconData icon;
  final String message;

  const EmptyState({
    super.key,
    required this.icon,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.gap24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HugeIcon(icon: icon, size: 56, color: AppColors.subtitleColor),
            const SizedBox(height: AppDimens.gap16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTheme.subtitleStyle.copyWith(fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}
