import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/approutes/approutes.dart';
import 'package:tailor_managment_system/core/constant/apptheme/app_dimens.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/view%20model/provider/client_provider.dart';
import 'package:tailor_managment_system/view/widgets/app_refresh_view.dart';
import 'package:tailor_managment_system/view/widgets/bottom_nav_bar.dart';
import 'package:tailor_managment_system/view/widgets/custom_container.dart';
import 'package:tailor_managment_system/view/widgets/custom_drawer.dart';
import 'package:tailor_managment_system/view/widgets/empty_state.dart';
import 'package:tailor_managment_system/view/widgets/skeletons.dart';

class CustomerScreen extends StatefulWidget {
  const CustomerScreen({super.key});

  @override
  _CustomerScreenState createState() => _CustomerScreenState();
}

class _CustomerScreenState extends State<CustomerScreen> {
  String searchQuery = "";
  bool isSearching = false; // ✅ Track if search is active
  TextEditingController searchController = TextEditingController();
  int currentIndex = 1; // Customers is the 2nd bottom-nav destination

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration.zero, () {
      if (mounted) {
        Provider.of<ClientProvider>(context, listen: false).bindClients();
      }
    });

    searchController.addListener(() {
      setState(() {
        searchQuery = searchController.text.toLowerCase();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      drawer: const CustomDrawer(),
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(SolarIconsOutline.hamburgerMenu,
                color: AppColors.textColor),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: isSearching
            ? _buildSearchBar() // ✅ Show full search bar when searching
            : Text(
                AppLocalizations.of(context).customersTitle,
                style:
                    AppTheme.headingStyle.copyWith(color: AppColors.textColor),
              ),
        centerTitle: true,
        actions: [
          if (!isSearching) // ✅ Show search icon when NOT searching
            IconButton(
              icon: const Icon(SolarIconsOutline.magnifier,
                  color: AppColors.textColor),
              onPressed: () {
                setState(() {
                  isSearching = true;
                });
              },
            ),
        ],
      ),
      body: Consumer<ClientProvider>(
        builder: (context, clientProvider, child) {
          if (clientProvider.isLoading && clientProvider.clientList.isEmpty) {
            return const ListSkeleton();
          }

          // Match on name OR phone number.
          final filteredClients = clientProvider.clientList.where((customer) {
            final q = searchQuery;
            return customer.name.toLowerCase().contains(q) ||
                customer.phone.toLowerCase().contains(q);
          }).toList();

          if (filteredClients.isEmpty) {
            return EmptyState(
              icon: SolarIconsOutline.user,
              message: AppLocalizations.of(context).noCustomers,
            );
          }

          return AppRefreshView(
            onRefresh: () => clientProvider.refreshClients(),
            child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppDimens.screenPadding),
            itemCount: filteredClients.length,
            itemBuilder: (context, index) {
              final customer = filteredClients[index];
              return CustomContainer(
                name: customer.name,
                phone: customer.phone,
                // ── Name/avatar tap → customer profile (same as Details) ──
                onCustomerTap: () {
                  Provider.of<ClientProvider>(context, listen: false)
                      .fetchClientById(customer.id);
                  Navigator.pushNamed(
                    context,
                    AppRoutes.customerdetailscreen,
                    arguments: {'clientId': customer.id},
                  );
                },
                onDetailsPressed: () {
                  Provider.of<ClientProvider>(context, listen: false)
                      .fetchClientById(customer.id);
                  print(customer.id);
                  Navigator.pushNamed(
                    context,
                    AppRoutes.customerdetailscreen,
                    arguments: {'clientId': customer.id}, // Pass the clientId
                  );
                },
                buttonText: AppLocalizations.of(context).details,
              );
            },
          ),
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
        child: const Icon(SolarIconsOutline.addCircle, color: Colors.white),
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
    );
  }

  // ✅ Full AppBar Search Bar with Close Button
  Widget _buildSearchBar() {
    return TextField(
      controller: searchController,
      autofocus: true,
      decoration: InputDecoration(
        hintText: AppLocalizations.of(context).searchNameOrPhone,
        prefixIcon: const Icon(SolarIconsOutline.magnifier, color: Colors.grey),
        suffixIcon: IconButton(
          icon: const Icon(SolarIconsOutline.closeCircle, color: Colors.grey),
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
}
