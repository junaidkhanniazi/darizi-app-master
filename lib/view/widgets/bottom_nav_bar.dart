import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/approutes/approutes.dart';
import 'package:tailor_managment_system/core/constant/apptheme/app_dimens.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';

/// Owner/Shop bottom navigation. Surfaces the four primary destinations
/// (Orders, Customers, Invoices, Profile) with a center notch for the
/// quick-add FAB. All routes already exist — this only changes how the owner
/// reaches them. The active tab is highlighted with a primary-tinted pill.
class CustomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onItemSelected;

  const CustomNavBar({
    super.key,
    required this.currentIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 8.0,
      color: const Color(0xFFF5F5F5),
      elevation: 6.0,
      child: SizedBox(
        height: 64,
        child: Row(
          children: [
            _navItem(context, index: 0, icon: HugeIcons.strokeRoundedShoppingBag01, label: l.navOrders),
            _navItem(context,
                index: 1, icon: HugeIcons.strokeRoundedUser, label: l.navCustomers),
            const SizedBox(width: 48), // notch for the center FAB
            _navItem(context,
                index: 2, icon: HugeIcons.strokeRoundedInvoice01, label: l.navInvoice),
            _navItem(context,
                index: 3, icon: HugeIcons.strokeRoundedUser, label: l.navProfile),
          ],
        ),
      ),
    );
  }

  void _onItemTapped(BuildContext context, int index) {
    if (index == currentIndex) return; // already here
    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
        break;
      case 1:
        Navigator.pushReplacementNamed(context, AppRoutes.customerscreen);
        break;
      case 2:
        Navigator.pushReplacementNamed(context, AppRoutes.invoicelistscreen);
        break;
      case 3:
        Navigator.pushReplacementNamed(context, AppRoutes.profilescreen);
        break;
    }
  }

  Widget _navItem(
    BuildContext context, {
    required int index,
    required HugeIconData icon,
    required String label,
  }) {
    final bool isSelected = currentIndex == index;
    final Color color =
        isSelected ? AppColors.primaryColor : AppColors.subtitleColor;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        onTap: () {
          onItemSelected(index);
          _onItemTapped(context, index);
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.gap16, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primaryColor.withOpacity(0.12)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(AppDimens.radiusPill),
              ),
              child: HugeIcon(icon: icon, size: 22, color: color),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
