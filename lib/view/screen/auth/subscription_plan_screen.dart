import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/assets/images/assetspath.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/view%20model/provider/admin_provider.dart';
import 'package:tailor_managment_system/view%20model/provider/auth_provider.dart';

class SubscriptionPlanScreen extends StatefulWidget {
  final String userId;
  const SubscriptionPlanScreen({super.key, required this.userId});

  @override
  State<SubscriptionPlanScreen> createState() => _SubscriptionPlanScreenState();
}

class _SubscriptionPlanScreenState extends State<SubscriptionPlanScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => Provider.of<AdminProvider>(context, listen: false)
        .fetchSubscriptions(userId: widget.userId));
  }

  void _buySubscription(String subscriptionId, String planName,
      String planDuration, String planPrice, BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    authProvider.buySubscription(
      subscriptionId: subscriptionId,
      subscriptionName: planName,
      subscriptionDuration: planDuration,
      subscriptionPrice: planPrice,
      context: context,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Title or prompt above the row of subscription cards
              Center(
                child: Image.asset(
                  Assetspath.logo,
                  width: 200,
                  height: 180,
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  AppLocalizations.of(context).selectPlanSignup,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 26,
                        color: AppColors.textColor,
                      ),
                ),
              ),
              const SizedBox(height: 16),
              Consumer<AdminProvider>(
                builder: (context, adminProvider, child) {
                  if (adminProvider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (adminProvider.subscriptionList.isEmpty) {
                    return Center(
                        child: Text(
                            AppLocalizations.of(context).noPlansAvailable));
                  }

                  return Column(
                    children:
                        adminProvider.subscriptionList.map((subscription) {
                      return _buildSubscriptionCard(
                        id: subscription.id,
                        title: subscription.planName,
                        price: subscription.planPrice,
                        planDuration: subscription.planDuration,
                        features: subscription.planDetails,
                        backgroundColor:
                            subscription.planName.toLowerCase() == 'premium'
                                ? AppColors.primaryColor
                                : AppColors.backgroundColor,
                        textColor:
                            subscription.planName.toLowerCase() == 'premium'
                                ? AppColors.backgroundColor
                                : AppColors.primaryColor,
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Function to build each subscription card
  Widget _buildSubscriptionCard({
    required String id,
    required String title,
    required String price,
    required String planDuration,
    required List<String> features,
    required Color backgroundColor,
    required Color textColor,
  }) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.9,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 2, spreadRadius: 0),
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
                  title,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 20),
                  decoration: BoxDecoration(
                    color: textColor,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    children: [
                      Text(
                        price == "0"
                            ? AppLocalizations.of(context).freeUpper
                            : price,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: backgroundColor,
                        ),
                      ),
                      Text(
                        planDuration,
                        style: TextStyle(fontSize: 12, color: backgroundColor),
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
              children: features
                  .map(
                    (feature) => _buildFeature(
                      feature,
                      textColor: textColor,
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: textColor,
              foregroundColor: backgroundColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            onPressed: () {
              _buySubscription(id, title, planDuration, price, context);
            },
            child: Text(AppLocalizations.of(context).commonContinue),
          ),
          const SizedBox(height: 16)
        ],
      ),
    );
  }

  Widget _buildFeature(
    String featureText, {
    required Color textColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const HugeIcon(icon: HugeIcons.strokeRoundedCheckmarkSquare02,
            color: Color(0xFF00B856),
            size: 18,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              featureText,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
              style: TextStyle(
                fontSize: 14,
                color: textColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
