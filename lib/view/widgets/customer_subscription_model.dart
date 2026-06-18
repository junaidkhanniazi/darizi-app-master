import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/core/constant/status_localizer.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/model/user_subscription_model.dart';
import 'package:tailor_managment_system/view%20model/provider/admin_provider.dart';

class CustomerSubscriptionModel extends StatelessWidget {
  final UserSubscriptionModel userSubscriptionModel;

  const CustomerSubscriptionModel({
    super.key,
    required this.userSubscriptionModel,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      backgroundColor: AppColors.backgroundColor,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              userSubscriptionModel.user?.shopName ?? l.unknownShop,
              style: AppTheme.headingStyle.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              userSubscriptionModel.subscription?.planName ?? l.noPlan,
              style: AppTheme.subtitleStyle.copyWith(
                fontSize: 14,
                color: AppColors.subtitleColor,
              ),
            ),
            const Divider(color: AppColors.subtitleColor, thickness: 1),
            _buildDetailRow(l.planDurationLabel,
                userSubscriptionModel.subscription?.planDuration ?? l.commonNA),
            _buildDetailRow(
                l.planPriceLabel,
                userSubscriptionModel.subscription?.planPrice.toString() ??
                    l.commonNA),
            _buildDetailRow(
                l.statusLabel,
                localizedSubscriptionStatus(
                    context, userSubscriptionModel.subscriptionStatus)),
            const Divider(color: AppColors.subtitleColor, thickness: 1),
            const SizedBox(height: 12),
            _buildReceiptBox(
                context, userSubscriptionModel.subscriptionReceiptPath),
            const Divider(color: AppColors.subtitleColor, thickness: 1),
            const SizedBox(height: 12),
            _buildActionButtons(context, userSubscriptionModel),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String title, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: AppTheme.subtitleStyle
                .copyWith(fontSize: 12, color: AppColors.subtitleColor)),
        Text(value,
            style: AppTheme.headingStyle
                .copyWith(fontSize: 10, color: AppColors.textColor)),
      ],
    );
  }

  Widget _buildReceiptBox(BuildContext context, String receiptPath) {
    bool hasReceipt = receiptPath.isNotEmpty;
    final l = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.receiptProof,
          style: AppTheme.headingStyle.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.textColor,
          ),
        ),
        Text(
          l.tapToPreview,
          style: AppTheme.subtitleStyle.copyWith(
            fontSize: 10,
            color: AppColors.subtitleColor,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () {
            if (hasReceipt) {
              /// **Open Full-Screen View**
              showDialog(
                context: context,
                builder: (context) => Dialog(
                  backgroundColor: Colors.black,
                  child: InteractiveViewer(
                    panEnabled: true,
                    minScale: 0.5,
                    maxScale: 4.0,
                    child: CachedNetworkImage(
                      imageUrl: receiptPath,
                      fit: BoxFit.contain,
                      errorWidget: (context, url, error) => const Center(
                        child: Icon(Icons.image_not_supported,
                            color: AppColors.subtitleColor, size: 50),
                      ),
                    ),
                  ),
                ),
              );
            }
          },
          child: Container(
            height: 120,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.subtitleColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.subtitleColor, width: 1),
            ),
            child: hasReceipt
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CachedNetworkImage(
                      imageUrl: receiptPath,
                      fit: BoxFit.cover,
                      errorWidget: (context, url, error) => const Center(
                        child: Icon(Icons.image_not_supported,
                            color: AppColors.subtitleColor),
                      ),
                    ),
                  )
                : Center(
                    child: Text(
                      l.noReceiptAvailable,
                      style: AppTheme.subtitleStyle.copyWith(
                        fontSize: 12,
                        color: AppColors.subtitleColor,
                      ),
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  /// **Function to Add Approve & Deny Buttons**
  Widget _buildActionButtons(
      BuildContext context, UserSubscriptionModel userSubscriptionModel) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        ElevatedButton(
          onPressed: () {
            // _handleCancel(context, userSubscriptionModel.userSubscriptionId);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.backgroundColor, // Deny color
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: const BorderSide(
                  color: AppColors.primaryColor, width: 1), // Border added
            ),
          ),
          child: Text(AppLocalizations.of(context).commonCancel,
              style: const TextStyle(color: AppColors.primaryColor)),
        ),
      ],
    );
  }

  /// **Function to Handle Denial Action**
  void _handleCancel(BuildContext context, String userSubscriptionId) async {
    final adminProvider = Provider.of<AdminProvider>(context, listen: false);
    await adminProvider.handleCancel(context, userSubscriptionId);
  }
}
