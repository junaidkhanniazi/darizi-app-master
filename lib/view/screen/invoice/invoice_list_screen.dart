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
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/view/widgets/bottom_nav_bar.dart';
import 'package:tailor_managment_system/view/widgets/custom_container.dart';
import 'package:tailor_managment_system/view/widgets/custom_drawer.dart';
import 'package:tailor_managment_system/view/widgets/empty_state.dart';
import 'package:tailor_managment_system/view%20model/provider/client_provider.dart';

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
  late Future<List<Map<String, String>>> _future;
  List<Map<String, String>> _allRows = []; // cached resolved rows (for export)

  static final DateFormat _stored = DateFormat('dd-MM-yyyy');

  @override
  void initState() {
    super.initState();
    // Fetch once; filtering happens in memory so typing/date changes don't refetch.
    final userId = Provider.of<ClientProvider>(context, listen: false).userId;
    _future =
        Provider.of<ClientProvider>(context, listen: false)
            .fetchClientsForInvoice(userId);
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
    b.writeln(
        'Customer,Phone,Order #,Item,Total,Advance,Due,Due Date,Status');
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
      Fluttertoast.showToast(msg: 'Export failed: $e');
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
            icon:
                const HugeIcon(icon: HugeIcons.strokeRoundedGridView, color: AppColors.textColor),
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
              icon: const HugeIcon(icon: HugeIcons.strokeRoundedSearch01, color: AppColors.textColor),
              onPressed: () => setState(() => isSearching = true),
            ),
          IconButton(
            tooltip: l.filterByDate,
            icon: HugeIcon(icon: HugeIcons.strokeRoundedFilter,
                color: _range != null
                    ? AppColors.primaryColor
                    : AppColors.textColor),
            onPressed: _pickDateRange,
          ),
          IconButton(
            tooltip: l.exportLabel,
            icon: const HugeIcon(icon: HugeIcons.strokeRoundedDownload04, color: AppColors.textColor),
            onPressed: _exportCsv,
          ),
        ],
      ),
      body: Column(
        children: [
          // Active date-range filter chip
          if (_range != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppDimens.gap16,
                  AppDimens.gap8, AppDimens.gap16, 0),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: InputChip(
                  avatar: const HugeIcon(icon: HugeIcons.strokeRoundedCalendar03, size: 18),
                  label: Text(l.dateRangeLabel(
                      fmt.format(_range!.start), fmt.format(_range!.end))),
                  onDeleted: () => setState(() => _range = null),
                  deleteIcon: const Icon(Icons.close, size: 18),
                  backgroundColor: AppColors.primaryColor.withOpacity(0.08),
                ),
              ),
            ),
          Expanded(
            child: FutureBuilder<List<Map<String, String>>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return EmptyState(
                    icon: HugeIcons.strokeRoundedInvoice01,
                    message: l.noClients,
                  );
                }

                _allRows = snapshot.data!;
                final filtered = _applyFilters(_allRows);

                if (filtered.isEmpty) {
                  return EmptyState(
                    icon: HugeIcons.strokeRoundedInvoice01,
                    message: l.noInvoices,
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(AppDimens.screenPadding),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final client = filtered[index];
                    return CustomContainer(
                      name: client['name']!,
                      phone: client['phone']!,
                      onWhatsApp: client['clientId'] == null
                          ? null
                          : () {
                              Provider.of<ClientProvider>(context,
                                      listen: false)
                                  .shareInvoiceForClient(
                                      client['clientId']!, context);
                            },
                      onDetailsPressed: () {
                        final clientId = client['clientId'];
                        if (clientId == null) return;

                        Future.microtask(() {
                          Provider.of<ClientProvider>(context, listen: false)
                              .fetchClientOrderForInvoice(clientId);
                        });

                        Navigator.pushNamed(
                          context,
                          AppRoutes.invoicescreen,
                          arguments: {'clientId': clientId},
                        );
                      },
                      buttonText: l.details,
                    );
                  },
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
        child: const HugeIcon(icon: HugeIcons.strokeRoundedAdd01, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: CustomNavBar(
        currentIndex: currentIndex,
        onItemSelected: (index) => setState(() => currentIndex = index),
      ),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: searchController,
      autofocus: true,
      decoration: InputDecoration(
        hintText: AppLocalizations.of(context).searchNameOrPhone,
        prefixIcon: const HugeIcon(icon: HugeIcons.strokeRoundedSearch01, color: Colors.grey),
        suffixIcon: IconButton(
          icon: const HugeIcon(icon: HugeIcons.strokeRoundedCancel01, color: Colors.grey),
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
