import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/approutes/approutes.dart';
import 'package:tailor_managment_system/model/subscription_model.dart';

class CustomSubscriptionCard extends StatelessWidget {
  final SubscriptionModel subscription;

  const CustomSubscriptionCard({
    super.key,
    required this.subscription,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        print(subscription);
        Navigator.pushNamed(
          context,
          AppRoutes.editSubscription,
          arguments: {'subscription': subscription},
        );
      },
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9, // Card width
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.backgroundColor, // Change color based on status
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    subscription.planName,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(vertical: 8, horizontal: 20),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor, // Example color
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Rs. ${subscription.planPrice}',
                          style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AppColors.backgroundColor),
                        ),
                        Text(
                          subscription.planDuration,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.backgroundColor),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: subscription.planDetails
                    .map(
                      (feature) => _buildFeature(
                        feature,
                        textColor: Colors.black,
                        isAvailable: true,
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeature(
    String featureText, {
    required Color textColor,
    bool isAvailable = true,
  }) {
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(
              isAvailable ? Icons.check : Icons.close,
              color: isAvailable ? AppColors.successColor : AppColors.errorColor,
              size: 18,
            ), // Example icon
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                featureText,
                overflow: TextOverflow.ellipsis,
                maxLines: 3,
                style: TextStyle(
                  fontSize: 14,
                  color: textColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ));
  }
}
