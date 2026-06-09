import 'package:flutter/material.dart';
import 'package:iconly/iconly.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/view%20model/provider/client_provider.dart';
import 'package:tailor_managment_system/view/screen/customer/edit_customer_detail.dart';
import 'package:tailor_managment_system/view/screen/customer/historyorders_screen.dart';

class CustomerDetailScreen extends StatefulWidget {
  const CustomerDetailScreen({
    super.key,
    required this.clientId,
  });
  final String clientId;

  @override
  _CustomerDetailScreenState createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  @override
  void initState() {
    super.initState();
    // ✅ Screen load hote hi Provider se client fetch hoga
    Future.microtask(() {
      final clientProvider =
          Provider.of<ClientProvider>(context, listen: false);
      if (clientProvider.client == null) {
        clientProvider.fetchClients();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final clientProvider = Provider.of<ClientProvider>(context);
    final client = clientProvider.client;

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
        title: Text(
          client?.name ?? 'Loading...',
          style: AppTheme.headingStyle.copyWith(color: AppColors.textColor),
        ),
        centerTitle: true,
      ),
      body: clientProvider.isLoading
          ? const Center(
              child: CircularProgressIndicator()) // ✅ Loader jab tak data aaye
          : client == null
              ? const Center(
                  child: Text("Client not found")) // ✅ Agar client nahi mila
              : Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 16),
                      const Divider(
                          height: 1,
                          thickness: 1,
                          color: AppColors.subtitleColor),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 30,
                                backgroundColor:
                                    AppColors.primaryColor.withOpacity(0.5),
                                child: const Icon(
                                  IconlyLight.profile,
                                  size: 30,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Text(
                                client.name,
                                style: AppTheme.headingStyle.copyWith(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textColor,
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            icon: const Icon(IconlyLight.call,
                                color: AppColors.primaryColor),
                            onPressed: () {
                              print('Under Development');
                            },
                          ),
                        ],
                      ),
                      const Divider(
                          height: 32, thickness: 1, color: Colors.grey),
                      _buildDetailRow(
                        context,
                        label: 'Phone Number',
                        value: client.phone,
                      ),
                      const SizedBox(height: 20),
                      _buildDetailRow(
                        context,
                        label: 'Address',
                        value: client.address,
                      ),
                      const SizedBox(height: 20),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          /// EDIT CLIENT
                          _buildActionButton(
                            icon: IconlyLight.edit,
                            label: "Edit",
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => EditDetailScreen(
                                    customerId: client.id,
                                  ),
                                ),
                              );
                            },
                          ),

                          /// MEASUREMENTS
                          _buildActionButton(
                            icon: IconlyLight.time_circle,
                            label: "Measurements",
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                "/allMeasurements",
                                arguments: {"clientId": client.id},
                              );
                            },
                          ),

                          /// HISTORY
                          _buildActionButton(
                            icon: IconlyLight.time_circle,
                            label: "History",
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => HistoryOrdersScreen(
                                    clientId: client.id,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
    );
  }

Widget _buildActionButton({
  required IconData icon,
  required String label,
  required VoidCallback onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      width: 100,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.white.withOpacity(0.8),
            offset: const Offset(-4, -4),
            blurRadius: 8,
          ),
          BoxShadow(
            color: AppColors.primaryColor.withOpacity(0.2),
            offset: const Offset(2, 2),
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: AppColors.primaryColor,
            size: 26,
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: AppTheme.subtitleStyle.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.primaryColor,
            ),
          ),
        ],
      ),
    ),
  );
}

  Widget _buildDetailRow(BuildContext context,
      {required String label, required String value}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTheme.headingStyle
                .copyWith(fontSize: 14, color: AppColors.textColor),
          ),
        ),
        Text(
          value,
          style: AppTheme.subtitleStyle
              .copyWith(fontSize: 12, color: AppColors.subtitleColor),
        ),
      ],
    );
  }
}
