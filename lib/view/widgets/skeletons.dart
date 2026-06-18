import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/app_dimens.dart';

/// Reusable shimmer skeletons so first-load shows a polished placeholder instead
/// of a blank white screen or a bare spinner. Built on the `shimmer` package
/// that is already a dependency.
class AppShimmer extends StatelessWidget {
  const AppShimmer({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFE9ECF1),
      highlightColor: const Color(0xFFF6F8FB),
      child: child,
    );
  }
}

/// A single grey block with the app's card radius.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    required this.width,
    required this.height,
    this.radius = AppDimens.radiusSmall,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// One placeholder row shaped like a customer/order/invoice list card
/// (avatar + two text lines + trailing action).
class ListItemSkeleton extends StatelessWidget {
  const ListItemSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimens.gap12),
      padding: const EdgeInsets.all(AppDimens.gap16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        boxShadow: AppDimens.cardShadow,
      ),
      child: Row(
        children: [
          const SkeletonBox(width: 48, height: 48, radius: 24),
          const SizedBox(width: AppDimens.gap12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox(width: 140, height: 12),
              SizedBox(height: AppDimens.gap8),
              SkeletonBox(width: 90, height: 10),
            ],
          ),
          const Spacer(),
          const SkeletonBox(width: 64, height: 28, radius: AppDimens.radiusPill),
        ],
      ),
    );
  }
}

/// A full-screen shimmering list of [count] placeholder rows.
class ListSkeleton extends StatelessWidget {
  const ListSkeleton({super.key, this.count = 6});

  final int count;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppDimens.screenPadding),
        itemCount: count,
        itemBuilder: (_, __) => const ListItemSkeleton(),
      ),
    );
  }
}

/// A shimmering placeholder for a metric/stat card (used on dashboards).
class CardSkeleton extends StatelessWidget {
  const CardSkeleton({super.key, this.height = 96});

  final double height;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimens.radiusCard),
          boxShadow: AppDimens.cardShadow,
        ),
      ),
    );
  }
}
