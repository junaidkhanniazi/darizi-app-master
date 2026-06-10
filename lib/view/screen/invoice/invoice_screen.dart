import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/core/constant/nav_back_button.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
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
    final l = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: HugeIcon(icon: backArrowIcon(context), color: AppColors.textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          l.invoiceTitle,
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
                  const Divider(color: AppColors.subtitleColor, thickness: 1),
                  const SizedBox(height: 16),
                  _buildOrderDetailsTable(provider),
                  const SizedBox(height: 16),
                  _buildSummary(provider),
                  const SizedBox(height: 60),
                  // Share the invoice PDF on WhatsApp (generated in memory — no
                  // download). Opens the share sheet with WhatsApp; the owner
                  // picks the client to send it to.
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF25D366),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: const HugeIcon(icon: HugeIcons.strokeRoundedBubbleChat),
                      label: Text(l.shareOnWhatsApp),
                      onPressed: () {
                        Provider.of<ClientProvider>(context, listen: false)
                            .shareInvoiceForClient(widget.clientId, context);
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  CustomButton(
                    text: l.shareInvoice,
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
                  const SizedBox(height: 24),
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
          Text(
              AppLocalizations.of(context).invoiceDate(DateFormat('dd MMM yyyy',
                      Localizations.localeOf(context).languageCode)
                  .format(DateTime.now())),
              style: AppTheme.subtitleStyle.copyWith(fontSize: 13)),
          const SizedBox(height: 4),
          Text(AppLocalizations.of(context).dueOnReceipt,
              style: AppTheme.subtitleStyle.copyWith(
                color: AppColors.primaryColor,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              )),
          const SizedBox(height: 4),
          Text(
              AppLocalizations.of(context).balanceAmount(provider.items
                  .fold(0.0,
                      (sum, item) => sum + (item['remaningAmount']['value'] as num))
                  .toStringAsFixed(2)),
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
          Text(AppLocalizations.of(context).billTo,
              style: AppTheme.headingStyle.copyWith(fontSize: 13)),
          const SizedBox(height: 8),
          Text(provider.client?.name ?? 'N/A',
              style: AppTheme.headingStyle.copyWith(fontSize: 11)),
          const SizedBox(height: 4),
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
              _buildTableHeaderCell(AppLocalizations.of(context).invDescription),
              _buildTableHeaderCell(AppLocalizations.of(context).invTotalPrice),
              _buildTableHeaderCell(AppLocalizations.of(context).invAdvPaid),
              _buildTableHeaderCell(AppLocalizations.of(context).invRemAmt),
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
    // Tax is always 0 in this app, so Subtotal == Total — show only the
    // figures the owner actually needs: Total and Balance Due.
    double total = provider.items.fold(0,
        (sum, item) => sum + (item['totalPrice']['value'] as num).toDouble());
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
          _buildSummaryRow(AppLocalizations.of(context).total, '$total',
              isBold: true),
          _buildSummaryRow(
              AppLocalizations.of(context).balanceDue, '$balanceDue',
              isBold: true),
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
