import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/approutes/approutes.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/view%20model/provider/admin_provider.dart';
import 'package:tailor_managment_system/view/screen/admin/widgets/client_list_shimmer.dart';
import 'package:tailor_managment_system/view/widgets/custom_admin_drawer.dart';
import 'package:tailor_managment_system/view/widgets/custome_client_card.dart';
import 'package:tailor_managment_system/view/widgets/empty_state.dart';

class UserDetails extends StatefulWidget {
  const UserDetails({super.key});

  @override
  State<UserDetails> createState() => _UserDetailsState();
}

class _UserDetailsState extends State<UserDetails> {
  String searchQuery = "";
  bool isSearching = false; // ✅ Track if search is active
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AdminProvider>(context, listen: false).fetchUsers();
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
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const HugeIcon(icon: HugeIcons.strokeRoundedGridView, color: AppColors.textColor),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: isSearching
            ? _buildSearchBar() // ✅ Show full search bar when searching
            : Text(
                'Clients',
                style:
                    AppTheme.headingStyle.copyWith(color: AppColors.textColor),
              ),
        centerTitle: true,
        actions: [
          if (!isSearching) // ✅ Show search icon when NOT searching
            IconButton(
              icon: const HugeIcon(icon: HugeIcons.strokeRoundedSearch01, color: AppColors.textColor),
              onPressed: () {
                setState(() {
                  isSearching = true;
                });
              },
            ),
        ],
      ),
      drawer: const CustomAdminDrawer(),
      body: Consumer<AdminProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const ClientListShimmer();
          }
          // Filter clients by name OR email.
          final filteredClients = provider.clients.where((client) {
            return client.name.toLowerCase().contains(searchQuery) ||
                client.email.toLowerCase().contains(searchQuery);
          }).toList();

          if (filteredClients.isEmpty) {
            return const EmptyState(
              icon: HugeIcons.strokeRoundedUser,
              message: "No clients found",
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: filteredClients.length,
            itemBuilder: (context, index) {
              return CustomClientCard(
                client: filteredClients[index],
                icon: HugeIcons.strokeRoundedDelete02,
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.adminClientProfile,
                  arguments: {'client': filteredClients[index]},
                ),
              );
            },
          );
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
        hintText: "Search name or email...",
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
      onChanged: (value) {
        setState(() {
          searchQuery = value.toLowerCase();
        });
      },
    );
  }
}
