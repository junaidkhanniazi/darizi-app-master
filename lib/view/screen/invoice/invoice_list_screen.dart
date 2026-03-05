import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/approutes/approutes.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/view/widgets/custom_container.dart';
import 'package:tailor_managment_system/view%20model/provider/client_provider.dart';

class InvoiceListScreen extends StatefulWidget {
  const InvoiceListScreen({super.key});

  @override
  _InvoiceListScreenState createState() => _InvoiceListScreenState();
}

class _InvoiceListScreenState extends State<InvoiceListScreen> {
  String searchQuery = "";
  bool isSearching = false; // ✅ Track if search is active
  TextEditingController searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    // Fetch the logged-in user's userId
    final userId = Provider.of<ClientProvider>(context, listen: false).userId;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textColor),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: isSearching
            ? _buildSearchBar() // ✅ Show full search bar when searching
            : Text(
                'Invoices',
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
      body: FutureBuilder<List<Map<String, String>>>(
        future: Provider.of<ClientProvider>(context, listen: false)
            .fetchClientsForInvoice(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No clients available.'));
          } else {
            final clients = snapshot.data!;

            // ✅ Filter clients based on search query
            final filteredClients = clients.where((client) {
              final clientName = client['name']?.toLowerCase() ?? '';
              return clientName.contains(searchQuery);
            }).toList();

            if (filteredClients.isEmpty) {
              return const Center(
                child: Text("No invoices found",
                    style: TextStyle(color: AppColors.textColor)),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: filteredClients.length,
              itemBuilder: (context, index) {
                final client = filteredClients[index];
                return CustomContainer(
                  name: client['name']!,
                  phone: client['phone']!, // Display phone number
                  onDetailsPressed: () {
                    print('client is $client');

                    final clientId = client['clientId'];
                    if (clientId == null) {
                      print('Error: clientId is null');
                      return;
                    }

                    // Delay execution to avoid calling notifyListeners() during build
                    Future.microtask(() {
                      Provider.of<ClientProvider>(context, listen: false)
                          .fetchClientOrderForInvoice(clientId);
                    });

                    print('Client Id: $clientId');

                    Navigator.pushNamed(
                      context,
                      AppRoutes.invoicescreen,
                      arguments: {'clientId': clientId}, // Send client ID here
                    );
                  },
                  buttonText: 'Details',
                );
              },
            );
          }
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
        hintText: "Search Invoices...",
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
      onChanged: (value) {
        setState(() {
          searchQuery = value.toLowerCase();
        });
      },
    );
  }
}
