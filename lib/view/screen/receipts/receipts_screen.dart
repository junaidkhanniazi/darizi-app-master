import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/model/order_model.dart';
import 'package:tailor_managment_system/view%20model/provider/order_provider.dart';
import 'package:tailor_managment_system/view/widgets/custom_oval_button.dart';
import 'package:tailor_managment_system/view/widgets/receipt_model.dart';

class ReceiptScreen extends StatelessWidget {
  const ReceiptScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Receipts',
          style: AppTheme.headingStyle.copyWith(color: AppColors.textColor),
        ),
        centerTitle: true,
      ),
      body: Consumer<OrderProvider>(
        builder: (context, orderProvider, child) {
          if (orderProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final orders = orderProvider.orders;

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              return _buildCustomerContainer(context, order);
            },
          );
        },
      ),
    );
  }

  Widget _buildCustomerContainer(BuildContext context, OrderModel order) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Customer Name
          Text(
            order.userName,
            style: AppTheme.headingStyle.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          // Detail Button
          CustomOvalButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => ReceiptModel(
                    personName: order.userName,
                    phoneNumber:
                        order.phoneNumber, // Display the actual phone number
                    orderNumber:
                        order.orderNumber, // Format order number as "ORD-123"
                    deliveryDate: order.dueDate,
                    totalAmount: "Rs: ${order.totalAmount}",
                    advanceAmount: "Rs: ${order.advancedAmount}",
                    dueAmount: "Rs: ${order.dueAmount}", // Pass dueAmount
                    status: order.status, // Display status
                    clothingType: order
                        .clothingType, // Display clothing type of the order
                  ),
                );
              },
              text: 'Details')
        ],
      ),
    );
  }
}
