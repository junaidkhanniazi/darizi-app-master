import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/assets/images/assetspath.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';

class CustomNotificationCard extends StatelessWidget {
  final String userName;
  final String orderName;
  final String additionalInfo;
  final String? remindDate;
  final VoidCallback onViewPressed;

  const CustomNotificationCard({
    super.key,
    required this.userName,
    required this.orderName,
    required this.additionalInfo,
    this.remindDate,
    required this.onViewPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Profile Image
          CircleAvatar(
            radius: 25,
            backgroundImage: const AssetImage(
              Assetspath.logo, // Replace with actual image asset
            ),
            backgroundColor: Colors.grey[200],
          ),
          const SizedBox(width: 16),
          // Notification Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  userName,
                  style: AppTheme.headingStyle.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  orderName,
                  style: AppTheme.subtitleStyle.copyWith(
                    fontSize: 14,
                    color: AppColors.textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  additionalInfo,
                  style: AppTheme.subtitleStyle.copyWith(
                    fontSize: 12,
                    color: AppColors.subtitleColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Remind Date Is:$remindDate',
                  style: AppTheme.subtitleStyle.copyWith(
                    fontSize: 10,
                    color: AppColors.subtitleColor,
                  ),
                ),
              ],
            ),
          ),
          // View Button
          Container(
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(40),
            ),
            child: GestureDetector(
              onTap: onViewPressed,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
                child: Text(
                  'View',
                  style: AppTheme.subtitleStyle.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryColor,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
