import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/approutes/approutes.dart';

class AdminBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onItemSelected;

  const AdminBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 8.0,
      color: const Color(0xFFF5F5F5),
      elevation: 6.0,
      child: SizedBox(
        height: 70,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () {
                  onItemSelected(0);
                  _onItemTapped(context, 0);
                },
                child: _buildNavItem(
                  icon: HugeIcons.strokeRoundedHome01,
                  label: 'Home',
                  isSelected: currentIndex == 0,
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: GestureDetector(
                onTap: () {
                  onItemSelected(1);
                  _onItemTapped(context, 1);
                },
                child: _buildNavItem(
                  icon: HugeIcons.strokeRoundedUser,
                  label: 'Profile',
                  isSelected: currentIndex == 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onItemTapped(BuildContext context, int index) {
    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
        break;
      case 1:
        Navigator.pushReplacementNamed(context, AppRoutes.profilescreen);
        break;
    }
  }

  Widget _buildNavItem({
    required HugeIconData icon,
    required String label,
    required bool isSelected,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        HugeIcon(icon: icon,
          color: isSelected ? AppColors.primaryColor : AppColors.subtitleColor,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color:
                isSelected ? AppColors.primaryColor : AppColors.subtitleColor,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
