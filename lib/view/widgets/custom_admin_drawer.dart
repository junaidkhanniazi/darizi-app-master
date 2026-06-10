import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/assets/images/assetspath.dart';
import 'package:tailor_managment_system/core/constant/approutes/approutes.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/view%20model/provider/auth_provider.dart';

class CustomAdminDrawer extends StatelessWidget {
  const CustomAdminDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.backgroundColor,
      child: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          final user = authProvider.currentUser;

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
                      backgroundImage: const AssetImage(
                          Assetspath.adminlogo), // Default Image
                      backgroundColor: Colors.grey[200], // Fallback color
                    ),
                    const SizedBox(width: 16),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.shopName ??
                              'Shop Name', // Show Shop Name from Auth
                          style: AppTheme.headingStyle.copyWith(
                            color: AppColors.textColor,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user?.email ?? 'user@example.com',
                          style: AppTheme.subtitleStyle.copyWith(
                            color: AppColors.subtitleColor,
                            fontSize: 10,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        )
                      ],
                    ),
                  ],
                ),
              ),

              // Menu Items
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  children: [
                    _buildMenuItem(
                      icon: HugeIcons.strokeRoundedGridView,
                      label: 'Dashboard',
                      onTap: () {
                        Navigator.popAndPushNamed(
                            context, AppRoutes.adminDashboard);
                        // Navigator.pushNamed(context, AppRoutes.adminDashboard);
                      },
                    ),
                    _buildMenuItem(
                      icon: HugeIcons.strokeRoundedUser,
                      label: 'Clients',
                      onTap: () {
                        Navigator.popAndPushNamed(
                            context, AppRoutes.userDetails);
                      },
                    ),
                    _buildMenuItem(
                      icon: HugeIcons.strokeRoundedTicket01,
                      label: 'Subscripton',
                      onTap: () {
                        Navigator.popAndPushNamed(
                            context, AppRoutes.subscriptionScreen);
                      },
                    ),
                    _buildMenuItem(
                      icon: HugeIcons.strokeRoundedTicketStar,
                      label: 'Subscripton Requests',
                      onTap: () {
                        Navigator.popAndPushNamed(
                            context, AppRoutes.subscriptonRequestScreen);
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
                      const HugeIcon(icon: HugeIcons.strokeRoundedLogout01,
                        size: 20,
                        color: Color(0xFFFFFFFF),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Logout',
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
    required HugeIconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: HugeIcon(icon: icon,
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
