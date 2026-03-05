import 'package:flutter/material.dart';
import 'package:iconly/iconly.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/approutes/approutes.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/model/order_model.dart';
import 'package:tailor_managment_system/view%20model/provider/order_provider.dart';
import 'package:tailor_managment_system/view/widgets/bottom_nav_bar.dart';
import 'package:tailor_managment_system/view/widgets/custom_drawer.dart';
import 'package:tailor_managment_system/view/widgets/custom_order_card.dart';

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
    return DefaultTabController(
      length: 4, // Number of tabs
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.backgroundColor,
          elevation: 0,
          leading: Builder(
            builder: (context) {
              return IconButton(
                icon: const Icon(IconlyLight.category,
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
                  'TailorBook.',
                  style: AppTheme.headingStyle
                      .copyWith(color: AppColors.textColor),
                ),
          centerTitle: true,
          actions: [
            if (!isSearching) // ✅ Show search icon when NOT searching
              IconButton(
                icon: const Icon(Icons.search, color: AppColors.textColor),
                onPressed: () {
                  setState(() {
                    isSearching = true;
                  });
                },
              ),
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
                    tabs: const [
                      Tab(text: 'Active'),
                      Tab(text: 'Past Due'),
                      Tab(text: 'Upcoming'),
                      Tab(text: 'Completed'),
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
          child: const Icon(
            IconlyBold.plus,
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
        hintText: "Search Orders...",
        prefixIcon: const Icon(Icons.search, color: Colors.grey),
        suffixIcon: IconButton(
          icon: const Icon(Icons.clear, color: Colors.grey),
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
    final filteredOrders = orders.where((order) {
      final orderTitle = order.userName.toLowerCase(); // Use dot notation
      return orderTitle.contains(searchQuery);
    }).toList();

    return filteredOrders.isEmpty
        ? const Center(
            child: Text("No orders found",
                style: TextStyle(color: AppColors.textColor)),
          )
        : ListView.builder(
            padding: const EdgeInsets.all(16.0),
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
