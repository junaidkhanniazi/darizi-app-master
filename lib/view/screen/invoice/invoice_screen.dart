import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/view%20model/provider/client_provider.dart';
import 'package:tailor_managment_system/view/widgets/custom_button.dart';

class InvoiceScreen extends StatefulWidget {
  final String clientId;
  const InvoiceScreen({super.key, required this.clientId});

  @override
  State<InvoiceScreen> createState() => _InvoiceScreenState();
}

class _InvoiceScreenState extends State<InvoiceScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<ClientProvider>(context, listen: false)
          .fetchClientOrderForInvoice(widget.clientId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ClientProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Invoice',
          style: AppTheme.headingStyle.copyWith(color: AppColors.textColor),
        ),
        centerTitle: true,
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: _buildInvoiceDetails(provider),
                      ),
                      const SizedBox(width: 8),
                      _buildBillToDetails(provider),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Column(
                    children: [
                      Divider(color: AppColors.subtitleColor, thickness: 1),
                      Divider(color: AppColors.subtitleColor, thickness: 1),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildOrderDetailsTable(provider),
                  const SizedBox(height: 16),
                  _buildSummary(provider),
                  const SizedBox(height: 80),
                  CustomButton(
                    text: 'Share Invoice',
                    onPressed: () async {
                      final provider =
                          Provider.of<ClientProvider>(context, listen: false);

                      double subtotal = provider.items.fold(
                          0,
                          (sum, item) =>
                              sum +
                              (item['totalPrice']['value'] as num).toDouble());

                      provider.createAndSendInvoice(
                        clientId: widget.clientId,
                        items: provider.items,
                        subtotal: subtotal,
                        tax: 0,
                      );
                    },
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildInvoiceDetails(ClientProvider provider) {
    String invoiceNumber = provider.items.isNotEmpty
        ? provider.items.first['invoiceNumber'] as String
        : '#INV000';
    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(invoiceNumber, // ✅ Displaying dynamic Invoice Number
              style: AppTheme.headingStyle.copyWith(fontSize: 15)),
          const SizedBox(height: 4),
          Text('Date: ${DateFormat('dd MMM yyyy').format(DateTime.now())}',
              style: AppTheme.subtitleStyle.copyWith(fontSize: 13)),
          const SizedBox(height: 4),
          Text('Due: On Receipt',
              style: AppTheme.subtitleStyle.copyWith(
                color: AppColors.primaryColor,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              )),
          const SizedBox(height: 4),
          Text(
              'Balance: ${provider.items.fold(0.0, (sum, item) => sum + (item['remaningAmount']['value'] as num)).toStringAsFixed(2)}',
              style: AppTheme.headingStyle
                  .copyWith(fontSize: 13, color: AppColors.primaryColor)),
        ],
      ),
    );
  }

  Widget _buildBillToDetails(ClientProvider provider) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 8),
      margin: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Bill To', style: AppTheme.headingStyle.copyWith(fontSize: 13)),
          const SizedBox(height: 8),
          Text(provider.client?.name ?? 'N/A',
              style: AppTheme.headingStyle.copyWith(fontSize: 11)),
          const SizedBox(height: 4),
          Text(provider.client?.email ?? 'N/A',
              style: AppTheme.subtitleStyle.copyWith(fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildOrderDetailsTable(ClientProvider provider) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildTableHeaderCell('Description'),
              _buildTableHeaderCell('Total Price'),
              _buildTableHeaderCell('Adv. Paid'),
              _buildTableHeaderCell('Rem. Amt'),
            ],
          ),
          const Divider(color: AppColors.subtitleColor, thickness: 1),
          ...provider.items.map((item) {
            return Row(
              children: [
                Expanded(
                    child: Text(item['desc']['value'],
                        textAlign: TextAlign.center)),
                Expanded(
                    child: Text(item['totalPrice']['value'].toString(),
                        textAlign: TextAlign.center)),
                Expanded(
                    child: Text(item['advancedPaid']['value'].toString(),
                        textAlign: TextAlign.center)),
                Expanded(
                    child: Text(item['remaningAmount']['value'].toString(),
                        textAlign: TextAlign.center)),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSummary(ClientProvider provider) {
    double subTotal = provider.items.fold(0,
        (sum, item) => sum + (item['totalPrice']['value'] as num).toDouble());
    double tax = 0.00;
    double total = subTotal + tax;
    double balanceDue = provider.items.fold(
        0,
        (sum, item) =>
            sum + (item['remaningAmount']['value'] as num).toDouble());

    return Container(
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _buildSummaryRow('Subtotal', '$subTotal'),
          _buildSummaryRow('Tax (0%)', '$tax'),
          _buildSummaryRow('Total', '$total', isBold: true),
          _buildSummaryRow('Balance Due', '$balanceDue', isBold: true),
        ],
      ),
    );
  }

  Widget _buildTableHeaderCell(String title) {
    return Expanded(
      flex: 1,
      child: Text(
        title,
        style: AppTheme.headingStyle.copyWith(fontSize: 12),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildSummaryRow(String title, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: AppTheme.subtitleStyle.copyWith(
              fontSize: 14,
              color: AppColors.subtitleColor,
            ),
          ),
          Text(
            value,
            style: AppTheme.headingStyle.copyWith(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: AppColors.textColor,
            ),
          ),
        ],
      ),
    );
  }
}
