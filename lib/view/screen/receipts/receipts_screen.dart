import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/app_dimens.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/core/constant/nav_back_button.dart';
import 'package:tailor_managment_system/core/constant/status_localizer.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/model/order_model.dart';
import 'package:tailor_managment_system/view%20model/provider/order_provider.dart';
import 'package:tailor_managment_system/view/widgets/custom_oval_button.dart';
import 'package:tailor_managment_system/view/widgets/empty_state.dart';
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
          icon: HugeIcon(icon: backArrowIcon(context), color: AppColors.textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          AppLocalizations.of(context).receiptsTitle,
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

          if (orders.isEmpty) {
            return EmptyState(
              icon: HugeIcons.strokeRoundedInvoice01,
              message: AppLocalizations.of(context).noInvoices,
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppDimens.screenPadding),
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
      margin: const EdgeInsets.only(bottom: AppDimens.gap12),
      padding: const EdgeInsets.all(AppDimens.gap16),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        boxShadow: AppDimens.cardShadow,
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
                    status: localizedOrderStatus(
                        context, order.status), // Display status
                    clothingType: order
                        .clothingType, // Display clothing type of the order
                  ),
                );
              },
              text: AppLocalizations.of(context).details)
        ],
      ),
    );
  }
}
