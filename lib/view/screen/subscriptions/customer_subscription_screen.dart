import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/app_dimens.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/model/subscription_model.dart';
import 'package:tailor_managment_system/model/user_subscription_model.dart';
import 'package:tailor_managment_system/view%20model/provider/admin_provider.dart';
import 'package:tailor_managment_system/view%20model/provider/auth_provider.dart';
import 'package:tailor_managment_system/view/widgets/customer_subscription_card.dart';
import 'package:tailor_managment_system/view/widgets/empty_state.dart';

class CustomerSubscriptionScreen extends StatefulWidget {
  final String userId;
  const CustomerSubscriptionScreen({super.key, required this.userId});

  @override
  State<CustomerSubscriptionScreen> createState() =>
      CustomerSubscriptionScreenState();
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

class CustomerSubscriptionScreenState
    extends State<CustomerSubscriptionScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch subscriptions when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AdminProvider>(context, listen: false)
          .fetchUserSubscriptions(widget.userId);
      Provider.of<AdminProvider>(context, listen: false).getSubscriptions();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DefaultTabController(
      length: 3, // Number of tabs
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.backgroundColor,
          elevation: 0,
          title: Text(
            l.subscriptionsTitle,
            style: AppTheme.headingStyle.copyWith(color: AppColors.textColor),
          ),
          centerTitle: true,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(50.0),
            child: TabBar(
              labelColor: AppColors.primaryColor,
              unselectedLabelColor: AppColors.subtitleColor,
              indicatorColor: AppColors.primaryColor,
              labelStyle: AppTheme.subtitleStyle.copyWith(
                fontWeight: FontWeight.bold,
              ),
              unselectedLabelStyle: AppTheme.subtitleStyle,
              labelPadding: const EdgeInsets.symmetric(horizontal: 8.0),
              tabs: [
                Tab(text: l.tabCurrent),
                Tab(text: l.tabHistory),
                Tab(text: l.tabAllPlans),
              ],
            ),
          ),
        ),
        body: Consumer<AdminProvider>(
          builder: (context, adminProvider, child) {
            if (adminProvider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            final currentPlanName = adminProvider.activeSubscriptions.isNotEmpty
                ? adminProvider.activeSubscriptions.first.subscription?.planName
                : null;

            return TabBarView(
              children: [
                _buildSubscriptionList(adminProvider.activeSubscriptions,
                    'current'), // Current Plans
                _buildSubscriptionList(
                    adminProvider.pastSubscriptions, 'history'), // History
                _buildSubscriptionPlans(
                  adminProvider.availableSubscriptionsList,
                  currentPlanName,
                )
              ],
            );
          },
        ),
      ),
    );
  }

  // Build Order List for each tab
  Widget _buildSubscriptionList(
      List<UserSubscriptionModel> subscriptions, String option) {
    return subscriptions.isEmpty
        ? EmptyState(
            icon: HugeIcons.strokeRoundedTicketStar,
            message: AppLocalizations.of(context).noSubscriptions,
          )
        : ListView.builder(
            padding: const EdgeInsets.all(AppDimens.screenPadding),
            itemCount: subscriptions.length,
            itemBuilder: (context, index) {
              final subscription = subscriptions[index];
              return CustomerSubscriptionCard(
                userSubscriptionModel: subscription,
                tabOption: option,
              );
            },
          );
  }

  Widget _buildSubscriptionPlans(
      List<SubscriptionModel> subscriptionsList, String? currentPlanName) {
    if (subscriptionsList.isEmpty) {
      return EmptyState(
        icon: HugeIcons.strokeRoundedTicketStar,
        message: AppLocalizations.of(context).noPlansAvailable,
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimens.screenPadding),
      child: Column(
        // Show every plan (including Free) so the owner sees all available
        // tiers; the active one is marked as the current plan below.
        children: subscriptionsList.map((subscription) {
          final isCurrentPlan = subscription.planName == currentPlanName;

          return _buildSubscriptionCard(
            id: subscription.id,
            title: subscription.planName,
            price: subscription.planPrice,
            planDuration: subscription.planDuration,
            features: subscription.planDetails,
            backgroundColor: subscription.planName.toLowerCase() == 'premium'
                ? AppColors.primaryColor
                : AppColors.backgroundColor,
            textColor: subscription.planName.toLowerCase() == 'premium'
                ? AppColors.backgroundColor
                : AppColors.primaryColor,
            isCurrentPlan: isCurrentPlan,
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSubscriptionCard({
    required String id,
    required String title,
    required String price,
    required String planDuration,
    required List<String> features,
    required Color backgroundColor,
    required Color textColor,
    required bool isCurrentPlan,
  }) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.9,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppDimens.radiusSheet),
        boxShadow: AppDimens.cardShadow,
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
                        price,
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
            onPressed: isCurrentPlan
                ? null
                : () {
                    _buySubscription(id, title, planDuration, price, context);
                  },
            child: Text(isCurrentPlan
                ? AppLocalizations.of(context).currentPlan
                : AppLocalizations.of(context).commonContinue),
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
