import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // NOTE: there is currently no notification backend (no FCM, no
    // `notifications` collection). Rather than show fabricated placeholder
    // data, we show an honest empty state. When a real notifications source is
    // added, replace this with a StreamBuilder over that source.
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textColor),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          'Notifications',
          style: AppTheme.headingStyle.copyWith(color: AppColors.textColor),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.notifications_none,
                size: 72, color: AppColors.subtitleColor),
            const SizedBox(height: 16),
            Text(
              'No notifications yet',
              style: AppTheme.headingStyle.copyWith(
                fontSize: 18,
                color: AppColors.textColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "You're all caught up.",
              style: AppTheme.subtitleStyle.copyWith(
                color: AppColors.subtitleColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
