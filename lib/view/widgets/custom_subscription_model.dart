
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/model/user_subscription_model.dart';
import 'package:tailor_managment_system/view%20model/provider/admin_provider.dart';

class SubscriptionDetailsModel extends StatelessWidget {
  final UserSubscriptionModel userSubscriptionModel;

  const SubscriptionDetailsModel({
    super.key,
    required this.userSubscriptionModel,
  });

  @override
  Widget build(BuildContext context) {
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
              userSubscriptionModel.user?.shopName ?? "Unknown Shop",
              style: AppTheme.headingStyle.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              userSubscriptionModel.subscription?.planName ?? "No Plan",
              style: AppTheme.subtitleStyle.copyWith(
                fontSize: 14,
                color: AppColors.subtitleColor,
              ),
            ),
            const Divider(color: AppColors.subtitleColor, thickness: 1),
            _buildDetailRow('Plan Duration',
                userSubscriptionModel.subscription?.planDuration ?? "N/A"),
            _buildDetailRow(
                'Plan Price',
                userSubscriptionModel.subscription?.planPrice.toString() ??
                    "N/A"),
            _buildDetailRow(
                'Plan Status', userSubscriptionModel.subscriptionStatus),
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
    print("Receipt Path: $receiptPath"); // Debugging

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Receipt Proof",
          style: AppTheme.headingStyle.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.textColor,
          ),
        ),
        Text(
          "Tap on the image to preview",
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
                    child: Image.network(
                      receiptPath,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          const Center(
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
                    child: Image.network(
                      receiptPath,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const Center(
                        child: Icon(Icons.image_not_supported,
                            color: AppColors.subtitleColor),
                      ),
                    ),
                  )
                : Center(
                    child: Text(
                      "No Receipt Available",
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

  /// Full admin status control: set any status, or deny the request.
  Widget _buildActionButtons(
      BuildContext context, UserSubscriptionModel userSubscriptionModel) {
    final id = userSubscriptionModel.userSubscriptionId;
    final current = userSubscriptionModel.subscriptionStatus.toLowerCase();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Change Status",
          style: AppTheme.headingStyle.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.textColor,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _statusButton(context, id, current, 'active', 'Activate'),
            _statusButton(context, id, current, 'inactive', 'Deactivate'),
            _statusButton(context, id, current, 'pending', 'Pending'),
            _statusButton(context, id, current, 'expired', 'Expire'),
            _statusButton(context, id, current, 'suspended', 'Suspend'),
            _statusButton(context, id, current, 'cancelled', 'Cancel'),
          ],
        ),
        const SizedBox(height: 12),
        // Deny the request (rejects/removes it — distinct from deactivating).
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            icon: const Icon(Icons.block, size: 18, color: AppColors.errorColor),
            label: const Text("Deny request",
                style: TextStyle(color: AppColors.errorColor)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.errorColor),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => _handleDenial(context, id),
          ),
        ),
      ],
    );
  }

  /// One status button. The current status is shown filled + disabled.
  Widget _statusButton(BuildContext context, String id, String current,
      String value, String label) {
    final isCurrent = current == value;
    return ElevatedButton(
      onPressed: isCurrent
          ? null
          : () => Provider.of<AdminProvider>(context, listen: false)
              .updateSubscriptionStatus(context, id, value),
      style: ElevatedButton.styleFrom(
        backgroundColor:
            isCurrent ? AppColors.primaryColor : AppColors.backgroundColor,
        foregroundColor: isCurrent ? Colors.white : AppColors.primaryColor,
        disabledBackgroundColor: AppColors.primaryColor,
        disabledForegroundColor: Colors.white,
        elevation: 0,
        side: const BorderSide(color: AppColors.primaryColor),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(label),
    );
  }

  /// **Function to Handle Denial Action**
  void _handleDenial(BuildContext context, String userSubscriptionId) async {
    final adminProvider = Provider.of<AdminProvider>(context, listen: false);
    await adminProvider.denySubscription(context, userSubscriptionId);
  }
}
