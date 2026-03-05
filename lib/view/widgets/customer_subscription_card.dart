import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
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
                      "Unknown Shop", // ✅ Prevents null error
                  style: AppTheme.headingStyle.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  userSubscriptionModel.subscription?.planName ??
                      "No Plan", // ✅ Prevents null error
                  style: AppTheme.subtitleStyle.copyWith(
                    fontSize: 14,
                    color: AppColors.textColor,
                  ),
                ),
                const SizedBox(height: 4),
                tabOption.toLowerCase() == 'current'
                    ? Row(
                        children: [
                          Icon(
                            Icons.circle,
                            size: 10,
                            color: userSubscriptionModel.subscriptionStatus ==
                                    'active'
                                ? Colors.blue
                                : AppColors.subtitleColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            userSubscriptionModel.subscriptionStatus[0]
                                    .toUpperCase() +
                                userSubscriptionModel.subscriptionStatus
                                    .substring(1),
                            style: AppTheme.subtitleStyle.copyWith(
                              fontSize: 12,
                              color: AppColors.subtitleColor,
                            ),
                          ),
                        ],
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
                  'From: ${DateFormat('dd MMM yyyy').format(userSubscriptionModel.startDate)}    To: ${DateFormat('dd MMM yyyy').format(userSubscriptionModel.endDate)}',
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
                        'View',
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
