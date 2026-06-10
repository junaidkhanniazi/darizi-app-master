import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // <-- Import Provider
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/assets/images/assetspath.dart';
import 'package:tailor_managment_system/core/constant/apptheme/app_dimens.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/view%20model/provider/admin_provider.dart';

class CustomClientCard extends StatelessWidget {
  final Client client;
  final HugeIconData? icon;
  final VoidCallback? onTap;

  const CustomClientCard({
    super.key,
    required this.client,
    this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
      margin: const EdgeInsets.only(bottom: AppDimens.gap12),
      padding: const EdgeInsets.all(AppDimens.gap16),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        boxShadow: AppDimens.cardShadow,
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: const Color(0xFFFFFFFF),
            backgroundImage: client.profileImage.isNotEmpty &&
                    File(client.profileImage).existsSync()
                ? FileImage(File(client.profileImage)) // ✅ Load from local file
                : const AssetImage(Assetspath.logo)
                    as ImageProvider, // ✅ Default Image
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  client.name,
                  style: AppTheme.headingStyle.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  client.email,
                  style: AppTheme.subtitleStyle.copyWith(
                    fontSize: 14,
                    color: AppColors.textColor,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                const SizedBox(height: 4),
                Text(
                  client.shopAddress,
                  style: AppTheme.subtitleStyle.copyWith(
                    fontSize: 12,
                    color: AppColors.subtitleColor,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ],
            ),
          ),
          if (onTap != null)
            Padding(
              padding: const EdgeInsets.only(left: 6, right: 6),
              child: HugeIcon(icon: Directionality.of(context) == TextDirection.rtl
                    ? HugeIcons.strokeRoundedArrowLeft01
                    : HugeIcons.strokeRoundedArrowRight01,
                size: 18,
                color: AppColors.subtitleColor,
              ),
            ),
          const SizedBox(width: 4),
          if (icon != null)
            Consumer<AdminProvider>(
              builder: (context, provider, child) {
                return provider.isLoading
                    ? const CircularProgressIndicator() // Show loader
                    : GestureDetector(
                        onTap: () {
                          _showDeleteConfirmationDialog(context, client.uid);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFFEB3333).withOpacity(0.7),
                          ),
                          child: HugeIcon(icon: icon!,
                            color: Colors.white,
                          ),
                        ),
                      );
              },
            ),
        ],
      ),
      ),
    );
  }

  // Show Confirmation Dialog
  void _showDeleteConfirmationDialog(BuildContext context, String clientId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Confirm Deletion"),
          content: const Text("Are you sure you want to delete this client?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                print(clientId);
              },
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                Provider.of<AdminProvider>(context, listen: false)
                    .deleteAndBackupClient(clientId, context);
              },
              child: const Text(
                "Delete",
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }
}
