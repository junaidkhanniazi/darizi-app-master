import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/view%20model/provider/admin_provider.dart';
import 'package:tailor_managment_system/view/screen/admin/widgets/dashboard_shimmer.dart';
import 'package:tailor_managment_system/view/widgets/custom_admin_drawer.dart';
import 'package:tailor_managment_system/view/widgets/custom_dashboard_cards.dart';
import 'package:tailor_managment_system/view/widgets/custome_client_card.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Refetch on every entry so newly-approved subscriptions, new users and
      // new orders are reflected without restarting the app. The aggregation is
      // heavy (it walks every shop), so we re-pull on navigation rather than
      // holding an always-on stream.
      Provider.of<AdminProvider>(context, listen: false).refreshDashboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    final adminProvider = Provider.of<AdminProvider>(context);

    return Scaffold(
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
          'Admin Dashboard',
          style: AppTheme.headingStyle.copyWith(color: AppColors.textColor),
        ),
        centerTitle: true,
      ),
      drawer: const CustomAdminDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: adminProvider.isLoading
            ? const DashboardShimmer()
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    children: [
                      CustomDashboardCard(
                        title: 'Total Users',
                        value: adminProvider.totalUsers,
                        icon: Icons.people,
                      ),
                      CustomDashboardCard(
                        title: 'Subscribed Users',
                        value: adminProvider.subscribedUsers,
                        icon: Icons.subscriptions,
                      ),
                      CustomDashboardCard(
                        title: 'Total Earnings',
                        value: adminProvider.totalEarnings
                            .toInt(), // or format however you like
                        icon: Icons.money,
                      ),
                      CustomDashboardCard(
                        title: 'Total Orders',
                        value: adminProvider.totalOrders,
                        icon: Icons.shopping_cart,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Clients Details',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  adminProvider.clients.isEmpty
                      ? const Center(
                          child: Text("No client found",
                              style: TextStyle(color: AppColors.textColor)),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: adminProvider.clients.length > 5
                              ? 5
                              : adminProvider.clients.length,
                          itemBuilder: (context, index) => CustomClientCard(
                            client: adminProvider.clients[index],
                          ),
                        ),
                ],
              ),
      ),
    );
  }
}
