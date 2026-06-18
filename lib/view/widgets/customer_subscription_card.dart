import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/app_dimens.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/core/constant/status_localizer.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/model/user_subscription_model.dart';
import 'package:tailor_managment_system/view/widgets/customer_subscription_model.dart';

class CustomerSubscriptionCard extends StatelessWidget {
  final UserSubscriptionModel userSubscriptionModel;
  final String tabOption;

  const CustomerSubscriptionCard({
    super.key,
    required this.userSubscriptionModel,
    required this.tabOption,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final Color statusColor =
        userSubscriptionModel.subscriptionStatus == 'active'
            ? AppColors.primaryColor
            : AppColors.subtitleColor;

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
          CircleAvatar(
            radius: 30,
            backgroundImage: const AssetImage('assets/images/logo.png'),
            backgroundColor: Colors.grey[200],
          ),
          const SizedBox(width: 16),

          // Order Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  userSubscriptionModel.user?.shopName ??
                      l.unknownShop, // ✅ Prevents null error
                  style: AppTheme.headingStyle.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  userSubscriptionModel.subscription?.planName ??
                      l.noPlan, // ✅ Prevents null error
                  style: AppTheme.subtitleStyle.copyWith(
                    fontSize: 14,
                    color: AppColors.textColor,
                  ),
                ),
                const SizedBox(height: 4),
                tabOption.toLowerCase() == 'current'
                    ? Container(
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
                              localizedSubscriptionStatus(context,
                                  userSubscriptionModel.subscriptionStatus),
                              style: AppTheme.subtitleStyle.copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: statusColor,
                              ),
                            ),
                          ],
                        ),
                      )
                    : const SizedBox(),
                const SizedBox(height: 4),
                Text(
                  'Rs ${userSubscriptionModel.subscription?.planPrice.toString()}',
                  style: AppTheme.subtitleStyle.copyWith(
                    fontSize: 12,
                    color: AppColors.textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l.fromToDates(
                    DateFormat('dd MMM yyyy', lang)
                        .format(userSubscriptionModel.startDate),
                    DateFormat('dd MMM yyyy', lang)
                        .format(userSubscriptionModel.endDate),
                  ),
                  style: AppTheme.subtitleStyle.copyWith(
                    fontSize: 10,
                    color: AppColors.subtitleColor,
                  ),
                ),
              ],
            ),
          ),
          tabOption.toLowerCase() == 'current'
              ? Container(
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: GestureDetector(
                    onTap: () =>
                        _showOrderDetailsDialog(context, userSubscriptionModel),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 15, vertical: 6),
                      child: Text(
                        l.view,
                        style: AppTheme.subtitleStyle.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryColor,
                        ),
                      ),
                    ),
                  ),
                )
              : const SizedBox(),
        ],
      ),
    );
  }

  void _showOrderDetailsDialog(
      BuildContext context, UserSubscriptionModel userSubscriptionModel) {
    showDialog(
      context: context,
      builder: (context) {
        return CustomerSubscriptionModel(
          userSubscriptionModel: userSubscriptionModel,
        );
      },
    );
  }
}
