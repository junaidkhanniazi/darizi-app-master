import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/core/constant/status_localizer.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/model/order_model.dart';
import 'package:tailor_managment_system/view%20model/provider/order_provider.dart';
import 'package:tailor_managment_system/view/widgets/custom_button.dart';

class OrderDetailsModel extends StatelessWidget {
  final OrderModel order;

  const OrderDetailsModel({
    super.key,
    required this.order,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      backgroundColor: AppColors.backgroundColor,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.85, // Standard width
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              //  Circle Avatar with Profile Icon
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withOpacity(0.4),
                  shape: BoxShape.circle,
                ),
                child: const HugeIcon(icon: HugeIcons.strokeRoundedUser,
                  size: 32,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),

              //  Person Name
              Text(
                order.userName,
                style: AppTheme.headingStyle.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textColor,
                ),
              ),

              //  Clothing Type
              const SizedBox(height: 4),
              Text(
                order.clothingType,
                style: AppTheme.subtitleStyle.copyWith(
                  fontSize: 14,
                  color: AppColors.subtitleColor,
                ),
              ),
              const SizedBox(height: 16),

              // Divider
              const Divider(color: AppColors.subtitleColor, thickness: 1),
              const SizedBox(height: 16),

              //  Order Details
              _buildDetailRow(l.orderNumberLabel, order.orderNumber),
              _buildDetailRow(l.priceLabel, order.totalAmount.toString()),
              _buildDetailRow(l.dueDateLabel, order.dueDate),
              _buildDetailRow(
                  l.statusLabel, localizedOrderStatus(context, order.status)),

              const SizedBox(height: 24),

              // Show the button only if the status is not already completed
              if (order.status != 'Completed')
                CustomButton(
                  text: l.markCompleted,
                  onPressed: () {
                    // Update the status in the provider and Firebase
                    Provider.of<OrderProvider>(context, listen: false)
                        .updateOrderStatus(order.orderId, 'Completed');
                    // Close the dialog after the status is updated
                    Navigator.pop(context);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  // 🔹 Function for Order Details Row (Title + Value)
  Widget _buildDetailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: AppTheme.subtitleStyle.copyWith(
              fontSize: 12,
              color: AppColors.subtitleColor,
            ),
          ),
          Text(
            value,
            style: AppTheme.headingStyle.copyWith(
              fontSize: 10,
              color: AppColors.textColor,
            ),
          ),
        ],
      ),
    );
  }
}
