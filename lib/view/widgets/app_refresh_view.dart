import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';

/// A single, app-wide pull-to-refresh wrapper so every data screen behaves and
/// looks identical. Wrap a scrollable [child] and provide an [onRefresh] that
/// re-syncs the relevant provider (e.g. `orderProvider.refresh()`).
///
/// The child is forced to be always-scrollable so the gesture works even when
/// the content is shorter than the viewport.
class AppRefreshView extends StatelessWidget {
  const AppRefreshView({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: AppColors.primaryColor,
      backgroundColor: AppColors.surface,
      child: child,
    );
  }
}
