import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/approutes/approutes.dart';
import 'package:tailor_managment_system/core/constant/apptheme/app_dimens.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/model/order_model.dart';
import 'package:tailor_managment_system/view%20model/provider/client_provider.dart';
import 'package:tailor_managment_system/view/widgets/custom_container.dart';
import 'package:tailor_managment_system/view/widgets/empty_state.dart';

class HistoryOrdersScreen extends StatefulWidget {
  final String clientId;
  const HistoryOrdersScreen({super.key, required this.clientId});

  @override
  _HistoryOrdersScreenState createState() => _HistoryOrdersScreenState();
}

class _HistoryOrdersScreenState extends State<HistoryOrdersScreen> {
  List<OrderModel> _orders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> debugPrintClientFieldTypes(String clientId) async {
    final doc = await FirebaseFirestore.instance
        .collection('clients')
        .doc(clientId)
        .get();
    final data = doc.data();
    if (data == null) {
      print("⚠️ No data for client $clientId");
      return;
    }
    print("🕵️‍♂️ Inspecting client “$clientId” fields:");
    data.forEach((key, value) {
      print(" • $key → value: $value, Dart type: ${value.runtimeType}");
    });
  }

  Future<void> _fetchOrders() async {
    final clientProvider = Provider.of<ClientProvider>(context, listen: false);
    List<OrderModel> fetchedOrders =
        await clientProvider.fetchOrdersByClientId(widget.clientId);
    setState(() {
      _orders = fetchedOrders;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        title: Text(
          AppLocalizations.of(context).orderHistory,
          style: AppTheme.headingStyle.copyWith(color: AppColors.textColor),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _orders.isEmpty
              ? EmptyState(
                  icon: HugeIcons.strokeRoundedShoppingBag01,
                  message: AppLocalizations.of(context).noOrders,
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(AppDimens.screenPadding),
                  itemCount: _orders.length,
                  itemBuilder: (context, index) {
                    final order = _orders[index];
                    return CustomContainer(
                      name: order
                          .clothingType, // Displaying clothing type as order name
                      phone: order.phoneNumber,
                      onDetailsPressed: () {},
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // 1️⃣ Print out every field’s runtime type for this client
          await debugPrintClientFieldTypes(widget.clientId);

          // 2️⃣ Then navigate as usual
          print("Navigating with clientId: ${widget.clientId}");
          Navigator.pushNamed(
            context,
            AppRoutes.addclient,
            arguments: {'clientId': widget.clientId},
          );
        },
        backgroundColor: AppColors.primaryColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        ),
        child: const HugeIcon(icon: HugeIcons.strokeRoundedAdd01,
          color: Colors.white,
          size: 30,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
