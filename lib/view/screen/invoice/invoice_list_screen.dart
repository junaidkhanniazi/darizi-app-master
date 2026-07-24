import 'dart:io';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/approutes/approutes.dart';
import 'package:tailor_managment_system/core/constant/apptheme/app_dimens.dart';
import 'package:tailor_managment_system/core/constant/apptheme/app_text_styles.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/core/utils/app_error.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/view/widgets/bottom_nav_bar.dart';
import 'package:tailor_managment_system/view/widgets/custom_drawer.dart';
import 'package:tailor_managment_system/view/widgets/app_refresh_view.dart';
import 'package:tailor_managment_system/view/widgets/empty_state.dart';
import 'package:tailor_managment_system/view/widgets/skeletons.dart';
import 'package:tailor_managment_system/view%20model/provider/client_provider.dart';
import 'package:tailor_managment_system/view%20model/provider/order_provider.dart';

class InvoiceListScreen extends StatefulWidget {
  const InvoiceListScreen({super.key});

  @override
  _InvoiceListScreenState createState() => _InvoiceListScreenState();
}

class _InvoiceListScreenState extends State<InvoiceListScreen> {
  String searchQuery = "";
  bool isSearching = false;
  TextEditingController searchController = TextEditingController();
  int currentIndex = 2; // Invoices is the 3rd bottom-nav destination

  DateTimeRange? _range; // active date-range filter
  List<Map<String, String>> _allRows = []; // cached resolved rows (for export)

  static final DateFormat _stored = DateFormat('dd-MM-yyyy');

  @override
  void initState() {
    super.initState();
    // Bind the live orders stream so new/edited orders & invoices appear here
    // instantly. Filtering happens in memory so typing/date changes don't refetch.
    Future.microtask(
        () => Provider.of<OrderProvider>(context, listen: false).bind());
  }

  /// One invoice row per order, built from the live order list. Every figure the
  /// list/search/export needs already lives on [OrderModel].
  List<Map<String, String>> _rowsFromOrders(OrderProvider op) {
    return op.orders
        .map((o) => <String, String>{
              'name': o.userName.isEmpty ? 'Unknown' : o.userName,
              'phone': o.phoneNumber,
              'clientId': o.clientId,
              'dueDate': o.dueDate.isEmpty ? 'No Date' : o.dueDate,
              'clothingType': o.clothingType,
              'orderNumber': o.orderNumber,
              'total': o.totalAmount.toString(),
              'advance': o.advancedAmount.toString(),
              'due': o.dueAmount.toString(),
              'status': o.status,
            })
        .toList();
  }

  DateTime? _parseDue(String? s) {
    if (s == null) return null;
    try {
      return _stored.parseStrict(s);
    } catch (_) {
      return null;
    }
  }

  bool _withinRange(DateTime? d) {
    if (_range == null) return true;
    if (d == null) return false;
    final start = DateUtils.dateOnly(_range!.start);
    final end = DateUtils.dateOnly(_range!.end);
    final day = DateUtils.dateOnly(d);
    return !day.isBefore(start) && !day.isAfter(end);
  }

  /// Combined search (name OR phone) + date-range filter. Used by both the
  /// list and the CSV export so they always agree.
  List<Map<String, String>> _applyFilters(List<Map<String, String>> rows) {
    return rows.where((r) {
      final q = searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          (r['name'] ?? '').toLowerCase().contains(q) ||
          (r['phone'] ?? '').toLowerCase().contains(q);
      final matchesDate = _withinRange(_parseDue(r['dueDate']));
      return matchesQuery && matchesDate;
    }).toList();
  }

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDateRange: _range,
    );
    if (picked != null) {
      setState(() => _range = picked);
    }
  }

  // --- CSV export ----------------------------------------------------------

  String _csvCell(String? v) {
    final s = v ?? '';
    if (s.contains(',') || s.contains('"') || s.contains('\n')) {
      return '"${s.replaceAll('"', '""')}"';
    }
    return s;
  }

  String _buildCsv(List<Map<String, String>> rows) {
    final b = StringBuffer();
    b.writeln('Customer,Phone,Order #,Item,Total,Advance,Due,Due Date,Status');
    for (final r in rows) {
      b.writeln([
        r['name'],
        r['phone'],
        r['orderNumber'],
        r['clothingType'],
        r['total'],
        r['advance'],
        r['due'],
        r['dueDate'],
        r['status'],
      ].map(_csvCell).join(','));
    }
    return b.toString();
  }

  Future<void> _exportCsv() async {
    final l = AppLocalizations.of(context);
    final rows = _applyFilters(_allRows);
    if (rows.isEmpty) {
      Fluttertoast.showToast(msg: l.nothingToExport);
      return;
    }
    try {
      final dir = await getTemporaryDirectory();
      final stamp = DateFormat('yyyyMMdd_HHmmss')
          .format(DateTime.now()); // file name only
      final file = File('${dir.path}/invoices_$stamp.csv');
      await file.writeAsString(_buildCsv(rows));
      await Share.shareXFiles([XFile(file.path)], subject: l.invoicesTitle);
    } catch (e) {
      Fluttertoast.showToast(
          msg: friendlyError(e, fallback: 'Export failed. Please try again.'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final fmt = DateFormat('dd MMM yyyy', lang);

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
            ? _buildSearchBar()
            : Text(
                l.invoicesTitle,
                style:
                    AppTheme.headingStyle.copyWith(color: AppColors.textColor),
              ),
        centerTitle: true,
        actions: [
          if (!isSearching)
            IconButton(
              icon: const Icon(SolarIconsOutline.magnifier,
                  color: AppColors.textColor),
              onPressed: () => setState(() => isSearching = true),
            ),
          IconButton(
            tooltip: l.filterByDate,
            icon: Icon(SolarIconsOutline.filter,
                color: _range != null
                    ? AppColors.primaryColor
                    : AppColors.textColor),
            onPressed: _pickDateRange,
          ),
          IconButton(
            tooltip: l.exportLabel,
            icon: const Icon(SolarIconsOutline.download,
                color: AppColors.textColor),
            onPressed: _exportCsv,
          ),
        ],
      ),
      body: Column(
        children: [
          // Active date-range filter chip
          if (_range != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppDimens.gap16, AppDimens.gap8, AppDimens.gap16, 0),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: InputChip(
                  avatar: const Icon(SolarIconsOutline.calendar, size: 18),
                  label: Text(l.dateRangeLabel(
                      fmt.format(_range!.start), fmt.format(_range!.end))),
                  onDeleted: () => setState(() => _range = null),
                  deleteIcon: const Icon(Icons.close, size: 18),
                  backgroundColor: AppColors.primaryColor.withOpacity(0.08),
                ),
              ),
            ),
          Expanded(
            child: Consumer<OrderProvider>(
              builder: (context, op, _) {
                if (op.isLoading && op.orders.isEmpty) {
                  return const ListSkeleton();
                }

                _allRows = _rowsFromOrders(op);
                if (_allRows.isEmpty) {
                  return EmptyState(
                    icon: SolarIconsOutline.billList,
                    message: l.noClients,
                  );
                }

                final filtered = _applyFilters(_allRows);

                if (filtered.isEmpty) {
                  return EmptyState(
                    icon: SolarIconsOutline.billList,
                    message: l.noInvoices,
                  );
                }

                return AppRefreshView(
                  onRefresh: () => op.refresh(),
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(AppDimens.gap16,
                        AppDimens.gap12, AppDimens.gap16, AppDimens.gap24),
                    itemCount: filtered.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Padding(
                          padding:
                              const EdgeInsets.only(bottom: AppDimens.gap12),
                          child: Text(
                            '${filtered.length} ${filtered.length == 1 ? l.invoiceTitle : l.invoicesTitle}',
                            style: AppTextStyles.label,
                          ),
                        );
                      }
                      return _invoiceCard(filtered[index - 1], l, fmt);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.addclient),
        backgroundColor: AppColors.primaryColor,
        elevation: 6.0,
        shape: const CircleBorder(),
        child: const Icon(SolarIconsOutline.addCircle, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: CustomNavBar(
        currentIndex: currentIndex,
        onItemSelected: (index) => setState(() => currentIndex = index),
      ),
    );
  }

  /// Premium invoice row: avatar, customer + order info, amount and a payment
  /// status pill. Tapping opens the invoice; the WhatsApp chip messages them.
  Widget _invoiceCard(
      Map<String, String> row, AppLocalizations l, DateFormat fmt) {
    final name = (row['name'] ?? '').trim();
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    final total = double.tryParse(row['total'] ?? '') ?? 0;
    final advance = double.tryParse(row['advance'] ?? '') ?? 0;
    final due = double.tryParse(row['due'] ?? '') ?? 0;
    final clientId = row['clientId'];
    final phone = row['phone'] ?? '';

    final bool isPaid = due <= 0;
    final bool isPartial = !isPaid && advance > 0;
    final Color statusColor = isPaid
        ? AppColors.successColor
        : (isPartial ? AppColors.warningColor : AppColors.errorColor);
    final String statusText = isPaid
        ? l.paymentStatusPaid
        : l.balanceAmount('Rs ${due.toStringAsFixed(0)}');

    final dueDate = _parseDue(row['dueDate']);
    final clothing = (row['clothingType'] ?? '').trim();
    final orderNo = (row['orderNumber'] ?? '').trim();

    return Container(
      margin: const EdgeInsets.only(bottom: AppDimens.gap12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        boxShadow: AppDimens.cardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: clientId == null
              ? null
              : () {
                  Future.microtask(() {
                    Provider.of<ClientProvider>(context, listen: false)
                        .fetchClientOrderForInvoice(clientId);
                  });
                  Navigator.pushNamed(context, AppRoutes.invoicescreen,
                      arguments: {'clientId': clientId});
                },
          child: Padding(
            padding: const EdgeInsets.all(AppDimens.gap16),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: AppColors.primarySurface,
                      child: Text(initial,
                          style: AppTextStyles.heading
                              .copyWith(color: AppColors.primaryColor)),
                    ),
                    const SizedBox(width: AppDimens.gap12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name.isEmpty ? 'Unknown' : name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.heading),
                          if (orderNo.isNotEmpty || clothing.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                                [orderNo, clothing]
                                    .where((s) => s.isNotEmpty)
                                    .join('  •  '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.caption),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: AppDimens.gap8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('Rs ${total.toStringAsFixed(0)}',
                            style: AppTextStyles.value
                                .copyWith(color: AppColors.primaryColor)),
                        const SizedBox(height: 2),
                        Text(l.total, style: AppTextStyles.caption),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: AppDimens.gap12),
                const Divider(height: 1, color: AppColors.divider),
                const SizedBox(height: AppDimens.gap10),
                Row(
                  children: [
                    // Payment status pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppDimens.gap10, vertical: AppDimens.gap4),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.12),
                        borderRadius:
                            BorderRadius.circular(AppDimens.radiusPill),
                      ),
                      child: Text(statusText,
                          style: AppTextStyles.custom(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: statusColor)),
                    ),
                    const Spacer(),
                    if (dueDate != null) ...[
                      const Icon(SolarIconsOutline.calendar,
                          size: 14, color: AppColors.subtitleColor),
                      const SizedBox(width: AppDimens.gap4),
                      Text(fmt.format(dueDate), style: AppTextStyles.caption),
                    ],
                    if (phone.isNotEmpty) ...[
                      const SizedBox(width: AppDimens.gap8),
                      InkWell(
                        onTap: () =>
                            Provider.of<ClientProvider>(context, listen: false)
                                .openWhatsAppForClient(phone, context),
                        borderRadius:
                            BorderRadius.circular(AppDimens.radiusPill),
                        child: const Padding(
                          padding: EdgeInsets.all(AppDimens.gap4),
                          child: Icon(SolarIconsOutline.chatRound,
                              size: 20, color: AppColors.whatsappGreen),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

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
              searchQuery = "";
              isSearching = false;
            });
          },
        ),
        border: InputBorder.none,
      ),
      style: const TextStyle(fontSize: 16),
      onChanged: (value) => setState(() => searchQuery = value.toLowerCase()),
    );
  }
}
