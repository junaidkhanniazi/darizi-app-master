import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/assets/images/assetspath.dart';
import 'package:tailor_managment_system/core/constant/approutes/approutes.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/view%20model/provider/auth_provider.dart';

class CustomDrawer extends StatefulWidget {
  const CustomDrawer({super.key});

  @override
  _CustomDrawerState createState() => _CustomDrawerState();
}

class _CustomDrawerState extends State<CustomDrawer> {
  // Cached across drawer instances so re-opening the drawer doesn't re-hit
  // Firestore and flash the avatar (placeholder → image) every time.
  static String? _cachedProfilePath;

  String? _profileImageUrl;

  @override
  void initState() {
    super.initState();
    // Render the cached path immediately (no flicker), then refresh quietly.
    _profileImageUrl = _cachedProfilePath;
    _loadProfileImage();
  }

  Future<void> _loadProfileImage() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;

    if (user == null) return; // No user logged in

    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (userDoc.exists && userDoc['profileImgUrl'] != null) {
        final String imageUrl = userDoc['profileImgUrl'];
        _cachedProfilePath = imageUrl;
        if (mounted && imageUrl != _profileImageUrl) {
          setState(() => _profileImageUrl = imageUrl);
        }
      }
    } catch (e) {
      print("Error fetching profile image: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.backgroundColor,
      child: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          final user = authProvider.currentUser;
          final l = AppLocalizations.of(context);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Section
              DrawerHeader(
                decoration: const BoxDecoration(
                  color: AppColors.backgroundColor,
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 35,
                      backgroundColor: Colors.grey[200], // Fallback color
                      backgroundImage: _profileImageUrl != null
                          ? FileImage(File(
                              _profileImageUrl!)) // ✅ Correct - Load from local file
                          : const AssetImage(Assetspath.logo)
                              as ImageProvider, // ✅ Default Image
                      // ✅ Default Image
                    ),
                    const SizedBox(width: 16),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.shopName ?? 'Shop Name', // Show Shop Name
                          style: AppTheme.headingStyle.copyWith(
                            color: AppColors.textColor,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user?.email ?? 'user@example.com', // Show Email
                          style: AppTheme.subtitleStyle.copyWith(
                            color: AppColors.subtitleColor,
                            fontSize: 12,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        )
                      ],
                    ),
                  ],
                ),
              ),

              // Secondary destinations (primary ones live in the bottom bar)
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  children: [
                    _buildMenuItem(
                      icon: SolarIconsOutline.ticketSale,
                      label: l.navSubscriptions,
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.customerSubscriptionScreen,
                          arguments: {'userId': user!.uid},
                        );
                      },
                    ),
                    _buildMenuItem(
                      icon: SolarIconsOutline.bell,
                      label: l.navNotifications,
                      onTap: () {
                        Navigator.pushNamed(context, AppRoutes.notifications);
                      },
                    ),
                    _buildMenuItem(
                      icon: SolarIconsOutline.infoCircle,
                      label: l.navAbout,
                      onTap: () {
                        Navigator.pushNamed(context, AppRoutes.aboutscreen);
                      },
                    ),
                    _buildMenuItem(
                      icon: SolarIconsOutline.lockPassword,
                      label: l.navChangePassword,
                      onTap: () {
                        Navigator.pushNamed(
                            context, AppRoutes.changepasswordscreen);
                      },
                    ),
                  ],
                ),
              ),

              // Logout Button
              const Divider(color: AppColors.subtitleColor, thickness: 0.5),
              Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                child: ElevatedButton(
                  onPressed: () async {
                    await authProvider
                        .logout(context); // ✅ Calls Logout Function
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(SolarIconsOutline.logout,
                        size: 20,
                        color: AppColors.surface,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l.navLogout,
                        style: AppTheme.buttonTextStyle,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon,
        color: AppColors.primaryColor,
      ),
      title: Text(
        label,
        style: AppTheme.subtitleStyle.copyWith(
          color: AppColors.textColor,
          fontSize: 16,
        ),
      ),
      onTap: onTap,
    );
  }
}
