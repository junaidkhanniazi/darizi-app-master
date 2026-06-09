import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/model/order_model.dart';
import 'package:tailor_managment_system/view/widgets/custom_order_model.dart';

class CustomOrderCard extends StatelessWidget {
  final OrderModel order;

  const CustomOrderCard({
    super.key,
    required this.order,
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
          // Profile Image
          CircleAvatar(
            radius: 30,
            backgroundImage: const AssetImage(
                'assets/images/logo.png'), // Replace with actual asset
            backgroundColor: Colors.grey[200],
          ),
          const SizedBox(width: 16),
          // Order Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.userName,
                  style: AppTheme.headingStyle.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  order.clothingType,
                  style: AppTheme.subtitleStyle.copyWith(
                    fontSize: 14,
                    color: AppColors.textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.circle,
                      size: 10,
                      color: order.status == 'Received'
                          ? Colors.blue
                          : AppColors.subtitleColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      order.status,
                      style: AppTheme.subtitleStyle.copyWith(
                        fontSize: 12,
                        color: AppColors.subtitleColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  order.totalAmount.toString(),
                  style: AppTheme.subtitleStyle.copyWith(
                    fontSize: 12,
                    color: AppColors.textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Due On ${order.dueDate}',
                  style: AppTheme.subtitleStyle.copyWith(
                    fontSize: 10,
                    color: AppColors.subtitleColor,
                  ),
                ),
              ],
            ),
          ),
          // View Button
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
                  'View',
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

  // Show order details on button click
  void _showOrderDetailsDialog(BuildContext context, OrderModel order) {
    showDialog(
      context: context,
      builder: (context) {
        return OrderDetailsModel(
          order: order,
        );
      },
    );
  }
}
