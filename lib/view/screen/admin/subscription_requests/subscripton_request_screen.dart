import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/view%20model/provider/user_subscription_provider.dart';
import 'package:tailor_managment_system/view/screen/admin/widgets/subscription_request_shimmer.dart';
import 'package:tailor_managment_system/view/widgets/custom_admin_drawer.dart';
import 'package:tailor_managment_system/view/widgets/custom_subscription_request_card.dart';

class SubscriptonRequestScreen extends StatefulWidget {
  const SubscriptonRequestScreen({super.key});

  @override
  State<SubscriptonRequestScreen> createState() =>
      _SubscriptonRequestScreenState();
}

class _SubscriptonRequestScreenState extends State<SubscriptonRequestScreen> {
  @override
  void initState() {
    super.initState();

    // Fetch orders from the provider when screen initializes
    Future.microtask(() {
      Provider.of<UserSubscriptionProvider>(context, listen: false)
          .fetchAllSubscriptions();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4, // Number of tabs
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.backgroundColor,
          elevation: 0,
          leading: Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu_rounded, color: AppColors.textColor),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
          title: Text(
            'Subscription Requests',
            style: AppTheme.headingStyle.copyWith(color: AppColors.textColor),
          ),
          centerTitle: true,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(50.0),
            child: Row(
              children: [
                Expanded(
                  child: TabBar(
                    labelColor: AppColors.primaryColor,
                    unselectedLabelColor: AppColors.subtitleColor,
                    indicatorColor: AppColors.primaryColor,
                    labelStyle: AppTheme.subtitleStyle.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    unselectedLabelStyle: AppTheme.subtitleStyle,
                    labelPadding: const EdgeInsets.symmetric(horizontal: 8.0),
                    tabs: const [
                      // Tab(text: 'All'),
                      Tab(text: 'Active'),
                      Tab(text: 'Inactive'),
                      Tab(text: 'Pending'),
                      Tab(text: 'Expired'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        drawer: const CustomAdminDrawer(),
        body: Consumer<UserSubscriptionProvider>(
          builder: (context, subscriptionProvider, child) {
            if (subscriptionProvider.isLoading) {
              return const SubscriptionRequestShimmer();
            }

            return TabBarView(
              children: [
                // _buildSubscriptionList(subscriptionProvider
                //     .getAllSubscriptions()), // All Subscriptions
                _buildSubscriptionList(
                    subscriptionProvider.getActiveSubscriptions()), // Active
                _buildSubscriptionList(subscriptionProvider
                    .getInactiveSubscriptions()), // Inactive
                _buildSubscriptionList(
                    subscriptionProvider.getPendingSubscriptions()), // Pending
                _buildSubscriptionList(
                    subscriptionProvider.getExpiredSubscriptions()), // Expired
              ],
            );
          },
        ),
      ),
    );
  }

  // Build Order List for each tab
  Widget _buildSubscriptionList(List userSubscriptionModel) {
    return userSubscriptionModel.isEmpty
        ? const Center(
            child: Text("No subscription found",
                style: TextStyle(color: AppColors.textColor)),
          )
        : ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: userSubscriptionModel.length,
            itemBuilder: (context, index) {
              final userSubscription = userSubscriptionModel[index];
              return CustomSubscriptionRequestCard(
                userSubscriptionModel: userSubscription,
              );
            },
          );
  }
}
