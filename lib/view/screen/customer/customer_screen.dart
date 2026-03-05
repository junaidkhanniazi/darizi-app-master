import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/approutes/approutes.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/view%20model/provider/client_provider.dart';
import 'package:tailor_managment_system/view/widgets/custom_container.dart';

class CustomerScreen extends StatefulWidget {
  const CustomerScreen({super.key});

  @override
  _CustomerScreenState createState() => _CustomerScreenState();
}

class _CustomerScreenState extends State<CustomerScreen> {
  String searchQuery = "";
  bool isSearching = false; // ✅ Track if search is active
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration.zero, () {
      if (mounted) {
        Provider.of<ClientProvider>(context, listen: false).fetchClients();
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
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        title: isSearching
            ? _buildSearchBar() // ✅ Show full search bar when searching
            : Text(
                'Customers',
                style:
                    AppTheme.headingStyle.copyWith(color: AppColors.textColor),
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
      ),
      body: Consumer<ClientProvider>(
        builder: (context, clientProvider, child) {
          if (clientProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final filteredClients = clientProvider.clientList.where((customer) {
            final customerName =
                customer.name.toLowerCase(); // ✅ Use dot notation
            return customerName.contains(searchQuery);
          }).toList();

          if (filteredClients.isEmpty) {
            return const Center(
              child: Text("No customers found",
                  style: TextStyle(color: AppColors.textColor)),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: filteredClients.length,
            itemBuilder: (context, index) {
              final customer = filteredClients[index];
              return CustomContainer(
                name: customer.name,
                phone: customer.phone,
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
                buttonText: 'Details',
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
        hintText: "Search Customers...",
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
}
