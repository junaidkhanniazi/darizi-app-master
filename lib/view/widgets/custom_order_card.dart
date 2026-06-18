import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/approutes/approutes.dart';
import 'package:tailor_managment_system/core/constant/apptheme/app_dimens.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/core/constant/status_localizer.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/model/order_model.dart';
import 'package:tailor_managment_system/view%20model/provider/client_provider.dart';
import 'package:tailor_managment_system/view/widgets/custom_order_model.dart';

class CustomOrderCard extends StatelessWidget {
  final OrderModel order;

  const CustomOrderCard({
    super.key,
    required this.order,
  });

  /// Navigate to the customer's detail screen.
  void _openCustomerProfile(BuildContext context) {
    final clientId = order.clientId.trim();
    if (clientId.isEmpty) return;

    Provider.of<ClientProvider>(context, listen: false)
        .fetchClientById(clientId);

    Navigator.pushNamed(
      context,
      AppRoutes.customerdetailscreen,
      arguments: {'clientId': clientId},
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color statusColor =
        order.status == 'Received' ? AppColors.primaryColor : AppColors.subtitleColor;
    final hasClientId = order.clientId.trim().isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: AppDimens.gap12),
      padding: const EdgeInsets.all(AppDimens.gap16),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        boxShadow: AppDimens.cardShadow,
      ),
      child: Row(
        children: [
          // ── Left section: avatar + customer details (tappable for profile) ──
          Expanded(
            child: GestureDetector(
              onTap: hasClientId ? () => _openCustomerProfile(context) : null,
              behavior: HitTestBehavior.opaque,
              child: Row(
                children: [
                  // Profile Avatar
                  CircleAvatar(
                    radius: 30,
                    backgroundImage: const AssetImage('assets/images/logo.png'),
                    backgroundColor: Colors.grey[200],
                  ),
                  const SizedBox(width: 16),
                  // Order / Customer Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                order.userName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.headingStyle.copyWith(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: hasClientId
                                      ? AppColors.primaryColor
                                      : AppColors.textColor,
                                ),
                              ),
                            ),
                            if (hasClientId) ...[
                              const SizedBox(width: 4),
                              Icon(SolarIconsOutline.user,
                                size: 13,
                                color: AppColors.primaryColor.withOpacity(0.6),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          order.clothingType,
                          style: AppTheme.subtitleStyle.copyWith(
                            fontSize: 14,
                            color: AppColors.textColor,
                          ),
                        ),
                        const SizedBox(height: AppDimens.gap8),
                        // Status pill
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: AppDimens.gap8, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.1),
                            borderRadius:
                                BorderRadius.circular(AppDimens.radiusPill),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: statusColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: AppDimens.gap4),
                              Text(
                                localizedOrderStatus(context, order.status),
                                style: AppTheme.subtitleStyle.copyWith(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: statusColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppDimens.gap8),
                        Text(
                          order.totalAmount.toString(),
                          style: AppTheme.subtitleStyle.copyWith(
                            fontSize: 12,
                            color: AppColors.textColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppLocalizations.of(context).dueOnDate(order.dueDate),
                          style: AppTheme.subtitleStyle.copyWith(
                            fontSize: 10,
                            color: AppColors.subtitleColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // ── Right section: View button (opens OrderDetailsModel dialog) ──
          Container(
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(40),
            ),
            child: GestureDetector(
              onTap: () => _showOrderDetailsDialog(context, order),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
                child: Text(
                  AppLocalizations.of(context).view,
                  style: AppTheme.subtitleStyle.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryColor,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showOrderDetailsDialog(BuildContext context, OrderModel order) {
    showDialog(
      context: context,
      builder: (context) => OrderDetailsModel(order: order),
    );
  }
}
