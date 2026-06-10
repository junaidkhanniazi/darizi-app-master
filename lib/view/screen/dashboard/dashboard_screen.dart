import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/approutes/approutes.dart';
import 'package:tailor_managment_system/core/constant/apptheme/app_dimens.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/model/order_model.dart';
import 'package:tailor_managment_system/view%20model/provider/order_provider.dart';
import 'package:tailor_managment_system/view/widgets/bottom_nav_bar.dart';
import 'package:tailor_managment_system/view/widgets/custom_drawer.dart';
import 'package:tailor_managment_system/view/widgets/custom_order_card.dart';
import 'package:tailor_managment_system/view/widgets/empty_state.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int currentIndex = 0;
  String searchQuery = "";
  bool isSearching = false; // ✅ Track if search is active
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<OrderProvider>(context, listen: false).fetchOrders();
    });

    searchController.addListener(() {
      setState(() {
        searchQuery = searchController.text.toLowerCase();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DefaultTabController(
      length: 4, // Number of tabs
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.backgroundColor,
          elevation: 0,
          leading: Builder(
            builder: (context) {
              return IconButton(
                icon: const HugeIcon(icon: HugeIcons.strokeRoundedGridView,
                    color: AppColors.textColor),
                onPressed: () {
                  Scaffold.of(context).openDrawer(); // Open the drawer
                },
              );
            },
          ),
          title: isSearching
              ? _buildSearchBar() // ✅ Show full search bar when searching
              : Text(
                  l.appTitle,
                  style: AppTheme.headingStyle
                      .copyWith(color: AppColors.textColor),
                ),
          centerTitle: true,
          actions: [
            if (!isSearching) ...[
              IconButton(
                tooltip: l.analyticsTitle,
                icon: const HugeIcon(icon: HugeIcons.strokeRoundedAnalytics01, color: AppColors.textColor),
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.ownerAnalytics),
              ),
              IconButton(
                icon:
                    const HugeIcon(icon: HugeIcons.strokeRoundedSearch01, color: AppColors.textColor),
                onPressed: () {
                  setState(() {
                    isSearching = true;
                  });
                },
              ),
            ],
          ],
          bottom: isSearching
              ? null // ✅ Hide TabBar when searching
              : PreferredSize(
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
                      Tab(text: l.tabActive),
                      Tab(text: l.tabPastDue),
                      Tab(text: l.tabUpcoming),
                      Tab(text: l.tabCompleted),
                    ],
                  ),
                ),
        ),
        drawer: const CustomDrawer(),
        body: Consumer<OrderProvider>(
          builder: (context, orderProvider, child) {
            if (orderProvider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            return TabBarView(
              children: [
                _buildOrderList(
                    orderProvider.getActiveOrders()), // Active Orders
                _buildOrderList(
                    orderProvider.getPastDueOrders()), // Past Due Orders
                _buildOrderList(
                    orderProvider.getUpcomingOrders()), // Upcoming Orders
                _buildOrderList(
                    orderProvider.getCompletedOrders()), // Completed Orders
              ],
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.pushNamed(context, AppRoutes.addclient);
          },
          backgroundColor: AppColors.primaryColor,
          elevation: 6.0,
          shape: const CircleBorder(),
          child: const HugeIcon(icon: HugeIcons.strokeRoundedAdd01,
            color: Colors.white,
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        bottomNavigationBar: CustomNavBar(
          currentIndex: currentIndex,
          onItemSelected: (index) {
            setState(() {
              currentIndex = index;
            });
          },
        ),
      ),
    );
  }

  // ✅ Full AppBar Search Bar with Close Button
  Widget _buildSearchBar() {
    return TextField(
      controller: searchController,
      autofocus: true,
      decoration: InputDecoration(
        hintText: AppLocalizations.of(context).searchOrders,
        prefixIcon: const HugeIcon(icon: HugeIcons.strokeRoundedSearch01, color: Colors.grey),
        suffixIcon: IconButton(
          icon: const HugeIcon(icon: HugeIcons.strokeRoundedCancel01, color: Colors.grey),
          onPressed: () {
            setState(() {
              searchController.clear();
              isSearching = false; // ✅ Close search
            });
          },
        ),
        border: InputBorder.none,
      ),
      style: const TextStyle(fontSize: 16),
    );
  }

  // ✅ Build Order List with Search Filter
  Widget _buildOrderList(List<OrderModel> orders) {
    // Match on customer name, phone number, or garment type.
    final filteredOrders = orders.where((order) {
      final q = searchQuery;
      return order.userName.toLowerCase().contains(q) ||
          order.phoneNumber.toLowerCase().contains(q) ||
          order.clothingType.toLowerCase().contains(q);
    }).toList();

    return filteredOrders.isEmpty
        ? EmptyState(
            icon: HugeIcons.strokeRoundedShoppingBag01,
            message: AppLocalizations.of(context).noOrders,
          )
        : ListView.builder(
            padding: const EdgeInsets.all(AppDimens.screenPadding),
            itemCount: filteredOrders.length,
            itemBuilder: (context, index) {
              final order = filteredOrders[index];
              return CustomOrderCard(
                order: order,
              );
            },
          );
  }
}
