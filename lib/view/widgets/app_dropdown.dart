import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/app_solar_icons.dart';
import 'package:tailor_managment_system/core/constant/apptheme/app_dimens.dart';

/// A single, themed dropdown used across the app so every selector matches the
/// rounded, filled input style defined in `AppTheme.inputDecorationTheme`
/// (instead of each screen styling its own `DropdownButtonFormField`).
class AppDropdown<T> extends StatelessWidget {
  const AppDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.label,
    this.hint,
  });

  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final String? label;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      value: value,
      items: items,
      onChanged: onChanged,
      isExpanded: true,
      borderRadius: BorderRadius.circular(AppDimens.radiusInput),
      icon: const AppIcon(AppIcons.chevronDown,
          size: AppDimens.iconMd, color: AppColors.subtitleColor),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
      ),
    );
  }
}
