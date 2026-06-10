import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/view/widgets/custom_oval_button.dart';

class ReceiptModel extends StatelessWidget {
  final String personName;
  final String phoneNumber;
  final String orderNumber;
  final String deliveryDate;
  final String totalAmount;
  final String advanceAmount;
  final String dueAmount; // Added dueAmount field
  final String status; // Added the status field
  final String clothingType; // Added clothingType field

  const ReceiptModel({
    super.key,
    required this.personName,
    required this.phoneNumber,
    required this.orderNumber,
    required this.deliveryDate,
    required this.totalAmount,
    required this.advanceAmount,
    required this.dueAmount, // Add dueAmount to the constructor
    required this.status,
    required this.clothingType, // Add status to the constructor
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
              // Circle Avatar with IconlyLight Profile Icon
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

              // Person Name
              Text(
                personName,
                style: AppTheme.headingStyle.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textColor,
                ),
              ),

              // Phone Number
              const SizedBox(height: 4),
              Text(
                phoneNumber,
                style: AppTheme.subtitleStyle.copyWith(
                  fontSize: 14,
                  color: AppColors.subtitleColor,
                ),
              ),
              const SizedBox(height: 16),

              // Divider
              const Divider(color: AppColors.subtitleColor, thickness: 1),
              const SizedBox(height: 16),

              // Order Details
              _buildDetailRow(l.orderNumberLabel, orderNumber),
              _buildDetailRow(l.clothingTypeLabel, clothingType),
              _buildDetailRow(l.deliveryDateLabel, deliveryDate),
              _buildDetailRow(l.totalAmountLabel, totalAmount),
              _buildDetailRow(l.advanceAmountLabel, advanceAmount),
              _buildDetailRow(l.dueAmountLabel, dueAmount),
              _buildDetailRow(l.statusLabel, status),

              const SizedBox(height: 24),

              // Close Button
              CustomOvalButton(onPressed: () {}, text: l.printLabel),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: AppTheme.subtitleStyle.copyWith(
              fontSize: 11,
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
