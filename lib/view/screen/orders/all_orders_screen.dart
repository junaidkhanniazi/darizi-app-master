import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/app_dimens.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/core/constant/nav_back_button.dart';
import 'package:tailor_managment_system/core/constant/order_status.dart';
import 'package:tailor_managment_system/core/constant/status_localizer.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/model/order_model.dart';
import 'package:tailor_managment_system/view%20model/provider/order_provider.dart';
import 'package:tailor_managment_system/view/widgets/app_refresh_view.dart';
import 'package:tailor_managment_system/view/widgets/custom_order_model.dart';
import 'package:tailor_managment_system/view/widgets/empty_state.dart';
import 'package:tailor_managment_system/view%20model/provider/client_provider.dart';
import 'package:tailor_managment_system/core/constant/approutes/approutes.dart';

enum _SortOption { newestFirst, oldestFirst, deliveryDate, customerName }

enum _PaymentFilter { all, paid, partial, due }

class AllOrdersScreen extends StatefulWidget {
  const AllOrdersScreen({super.key});
  @override
  State<AllOrdersScreen> createState() => _AllOrdersScreenState();
}

class _AllOrdersScreenState extends State<AllOrdersScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';
  _SortOption _sortOption = _SortOption.newestFirst;
  String? _filterStatus;
  _PaymentFilter _paymentFilter = _PaymentFilter.all;
  DateTimeRange? _dateRange;
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _orderNumCtrl = TextEditingController();

  bool get _hasActiveFilters =>
      _filterStatus != null ||
      _paymentFilter != _PaymentFilter.all ||
      _dateRange != null ||
      _nameCtrl.text.isNotEmpty ||
      _phoneCtrl.text.isNotEmpty ||
      _orderNumCtrl.text.isNotEmpty;

  static final DateFormat _fmt = DateFormat('dd-MM-yyyy');
  static final DateFormat _displayFmt = DateFormat('dd MMM yyyy');

  DateTime? _parse(String s) {
    try {
      return _fmt.parseStrict(s);
    } catch (_) {
      return null;
    }
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<OrderProvider>(context, listen: false).bind();
    });
    _searchCtrl.addListener(() =>
        setState(() => _searchQuery = _searchCtrl.text.toLowerCase().trim()));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _orderNumCtrl.dispose();
    super.dispose();
  }

  // ── Filter + Sort pipeline ────────────────────────────────────────────────

  List<OrderModel> _process(List<OrderModel> raw) {
    Iterable<OrderModel> it = raw;
    if (_searchQuery.isNotEmpty) {
      it = it.where((o) =>
          o.userName.toLowerCase().contains(_searchQuery) ||
          o.phoneNumber.toLowerCase().contains(_searchQuery) ||
          o.orderNumber.toLowerCase().contains(_searchQuery));
    }
    final name = _nameCtrl.text.trim().toLowerCase();
    if (name.isNotEmpty) {
      it = it.where((o) => o.userName.toLowerCase().contains(name));
    }
    final phone = _phoneCtrl.text.trim();
    if (phone.isNotEmpty) it = it.where((o) => o.phoneNumber.contains(phone));
    final num = _orderNumCtrl.text.trim().toLowerCase();
    if (num.isNotEmpty) {
      it = it.where((o) => o.orderNumber.toLowerCase().contains(num));
    }
    if (_filterStatus != null) {
      // Compare on the canonical stage so legacy stored values still match.
      it = it.where((o) => OrderStatus.canonical(o.status) == _filterStatus);
    }
    if (_dateRange != null) {
      it = it.where((o) {
        final d = _parse(o.dueDate);
        if (d == null) return false;
        final day = DateUtils.dateOnly(d);
        return !day.isBefore(DateUtils.dateOnly(_dateRange!.start)) &&
            !day.isAfter(DateUtils.dateOnly(_dateRange!.end));
      });
    }
    if (_paymentFilter != _PaymentFilter.all) {
      it = it.where((o) {
        switch (_paymentFilter) {
          case _PaymentFilter.paid:
            return o.dueAmount <= 0;
          case _PaymentFilter.partial:
            return o.advancedAmount > 0 && o.dueAmount > 0;
          case _PaymentFilter.due:
            return o.advancedAmount <= 0;
          case _PaymentFilter.all:
            return true;
        }
      });
    }
    final list = it.toList();
    switch (_sortOption) {
      case _SortOption.newestFirst:
        list.sort((a, b) => (_parse(b.dueDate) ?? DateTime(2100))
            .compareTo(_parse(a.dueDate) ?? DateTime(2100)));
        break;
      case _SortOption.oldestFirst:
        list.sort((a, b) => (_parse(a.dueDate) ?? DateTime(2100))
            .compareTo(_parse(b.dueDate) ?? DateTime(2100)));
        break;
      case _SortOption.deliveryDate:
        list.sort((a, b) => (_parse(a.dueDate) ?? DateTime(2100))
            .compareTo(_parse(b.dueDate) ?? DateTime(2100)));
        break;
      case _SortOption.customerName:
        list.sort((a, b) =>
            a.userName.toLowerCase().compareTo(b.userName.toLowerCase()));
        break;
    }
    return list;
  }

  // ── Status color ──────────────────────────────────────────────────────────

  Color _statusColor(String status) => OrderStatus.color(status);

  // ── Filter sheet ──────────────────────────────────────────────────────────

  void _showFilterSheet() {
    String? sheetStatus = _filterStatus;
    _PaymentFilter sheetPayment = _paymentFilter;
    DateTimeRange? sheetRange = _dateRange;
    final nameC = TextEditingController(text: _nameCtrl.text);
    final phoneC = TextEditingController(text: _phoneCtrl.text);
    final orderC = TextEditingController(text: _orderNumCtrl.text);
    final l = AppLocalizations.of(context);

    const statuses = OrderStatus.workflow;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppDimens.radiusSheet)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => DraggableScrollableSheet(
          initialChildSize: 0.88,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (_, sc) => Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: AppDimens.gap16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(l.filterTitle,
                        style: AppTheme.headingStyle.copyWith(
                            fontSize: 18, color: AppColors.textColor)),
                    TextButton(
                      onPressed: () => setSheet(() {
                        sheetStatus = null;
                        sheetPayment = _PaymentFilter.all;
                        sheetRange = null;
                        nameC.clear();
                        phoneC.clear();
                        orderC.clear();
                      }),
                      child: Text(l.filterClear,
                          style: AppTheme.subtitleStyle.copyWith(
                              color: AppColors.primaryColor,
                              fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView(
                  controller: sc,
                  padding: EdgeInsets.only(
                    left: AppDimens.gap16,
                    right: AppDimens.gap16,
                    top: AppDimens.gap16,
                    bottom:
                        MediaQuery.of(ctx).viewInsets.bottom + AppDimens.gap24,
                  ),
                  children: [
                    // Name + Phone side by side
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _filterSection(l.filterCustomerName,
                              _sheetField(nameC, l.filterCustomerName)),
                        ),
                        const SizedBox(width: AppDimens.gap12),
                        Expanded(
                          child: _filterSection(
                              l.filterPhoneNumber,
                              _sheetField(phoneC, l.filterPhoneNumber,
                                  type: TextInputType.phone)),
                        ),
                      ],
                    ),
                    _filterSection(l.filterOrderNumber,
                        _sheetField(orderC, l.filterOrderNumber)),

                    // Status chips
                    _filterSectionLabel(l.filterOrderStatus),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: AppDimens.gap8,
                      runSpacing: AppDimens.gap8,
                      children: statuses.map((s) {
                        final sel = sheetStatus == s;
                        final c = _statusColor(s);
                        return GestureDetector(
                          onTap: () =>
                              setSheet(() => sheetStatus = sel ? null : s),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 7),
                            decoration: BoxDecoration(
                              color: sel ? c : c.withOpacity(0.08),
                              borderRadius:
                                  BorderRadius.circular(AppDimens.radiusPill),
                              border: Border.all(
                                color: sel ? c : c.withOpacity(0.35),
                                width: sel ? 1.5 : 0.8,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: sel ? Colors.white : c,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Text(localizedOrderStatus(ctx, s),
                                    style: AppTheme.subtitleStyle.copyWith(
                                        fontSize: 12,
                                        color: sel ? Colors.white : c,
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppDimens.gap16),

                    // Date range
                    _filterSectionLabel(l.filterDeliveryDate),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () async {
                        final p = await showDateRangePicker(
                          context: ctx,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                          initialDateRange: sheetRange,
                        );
                        if (p != null) setSheet(() => sheetRange = p);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppDimens.gap16,
                            vertical: AppDimens.gap12),
                        decoration: BoxDecoration(
                          color: sheetRange != null
                              ? AppColors.primaryColor.withOpacity(0.06)
                              : AppColors.scaffoldBackground,
                          borderRadius:
                              BorderRadius.circular(AppDimens.radiusCard),
                          border: Border.all(
                            color: sheetRange != null
                                ? AppColors.primaryColor
                                : Colors.grey.shade200,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(SolarIconsOutline.calendar,
                              size: 18,
                              color: sheetRange != null
                                  ? AppColors.primaryColor
                                  : AppColors.subtitleColor,
                            ),
                            const SizedBox(width: AppDimens.gap12),
                            Expanded(
                              child: Text(
                                sheetRange == null
                                    ? l.filterDateRange
                                    : '${DateFormat('dd MMM yyyy').format(sheetRange!.start)}  →  ${DateFormat('dd MMM yyyy').format(sheetRange!.end)}',
                                style: AppTheme.subtitleStyle.copyWith(
                                  fontSize: 13,
                                  color: sheetRange != null
                                      ? AppColors.primaryColor
                                      : AppColors.subtitleColor,
                                ),
                              ),
                            ),
                            if (sheetRange != null)
                              GestureDetector(
                                onTap: () => setSheet(() => sheetRange = null),
                                child: const Icon(SolarIconsOutline.closeCircle,
                                    size: 16,
                                    color: AppColors.subtitleColor),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppDimens.gap16),

                    // Payment
                    _filterSectionLabel(l.filterPaymentStatus),
                    const SizedBox(height: 8),
                    Row(
                      children: _PaymentFilter.values.map((pf) {
                        final sel = sheetPayment == pf;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setSheet(() => sheetPayment = pf),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              margin: EdgeInsets.only(
                                  right: pf != _PaymentFilter.due ? 8 : 0),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: sel
                                    ? AppColors.primaryColor
                                    : AppColors.scaffoldBackground,
                                borderRadius:
                                    BorderRadius.circular(AppDimens.radiusCard),
                                border: Border.all(
                                    color: sel
                                        ? AppColors.primaryColor
                                        : Colors.grey.shade200),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                _paymentLabel(ctx, pf),
                                style: AppTheme.subtitleStyle.copyWith(
                                    fontSize: 12,
                                    color: sel
                                        ? Colors.white
                                        : AppColors.textColor,
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppDimens.gap24),

                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryColor,
                          shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(AppDimens.radiusCard)),
                          elevation: 0,
                        ),
                        onPressed: () {
                          setState(() {
                            _filterStatus = sheetStatus;
                            _paymentFilter = sheetPayment;
                            _dateRange = sheetRange;
                            _nameCtrl.text = nameC.text;
                            _phoneCtrl.text = phoneC.text;
                            _orderNumCtrl.text = orderC.text;
                          });
                          Navigator.pop(ctx);
                        },
                        child: Text(l.filterApply,
                            style: AppTheme.buttonTextStyle),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filterSection(String label, Widget child) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _filterSectionLabel(label),
          const SizedBox(height: 8),
          child,
          const SizedBox(height: AppDimens.gap16),
        ],
      );

  Widget _filterSectionLabel(String text) => Text(text,
      style: AppTheme.subtitleStyle.copyWith(
          color: AppColors.textColor,
          fontWeight: FontWeight.w700,
          fontSize: 13));

  Widget _sheetField(TextEditingController ctrl, String hint,
      {TextInputType type = TextInputType.text}) {
    return TextField(
      controller: ctrl,
      keyboardType: type,
      style: AppTheme.subtitleStyle
          .copyWith(color: AppColors.textColor, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppTheme.subtitleStyle.copyWith(fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(
            horizontal: AppDimens.gap12, vertical: 12),
        filled: true,
        fillColor: AppColors.scaffoldBackground,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusCard),
            borderSide: BorderSide(color: Colors.grey.shade200)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusCard),
            borderSide: BorderSide(color: Colors.grey.shade200)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusCard),
            borderSide:
                const BorderSide(color: AppColors.primaryColor, width: 1.5)),
      ),
    );
  }

  // ── Sort sheet ────────────────────────────────────────────────────────────

  void _showSortSheet() {
    final l = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppDimens.radiusSheet)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(
            AppDimens.gap16, 12, AppDimens.gap16, AppDimens.gap24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2)),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(l.sortLabel,
                  style: AppTheme.headingStyle
                      .copyWith(fontSize: 18, color: AppColors.textColor)),
            ),
            const SizedBox(height: 8),
            ..._SortOption.values.map((opt) {
              final selected = _sortOption == opt;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: selected
                            ? AppColors.primaryColor
                            : Colors.grey.shade300,
                        width: 2),
                    color: selected ? AppColors.primaryColor : Colors.white,
                  ),
                  child: selected
                      ? const Icon(Icons.check, size: 12, color: Colors.white)
                      : null,
                ),
                title: Text(_sortLabel(l, opt),
                    style: AppTheme.subtitleStyle.copyWith(
                        color: selected
                            ? AppColors.primaryColor
                            : AppColors.textColor,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w400,
                        fontSize: 14)),
                onTap: () {
                  setState(() => _sortOption = opt);
                  Navigator.pop(ctx);
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  String _sortLabel(AppLocalizations l, _SortOption opt) {
    switch (opt) {
      case _SortOption.newestFirst:
        return l.sortNewestFirst;
      case _SortOption.oldestFirst:
        return l.sortOldestFirst;
      case _SortOption.deliveryDate:
        return l.sortByDeliveryDate;
      case _SortOption.customerName:
        return l.sortByCustomerName;
    }
  }

  String _paymentLabel(BuildContext ctx, _PaymentFilter f) {
    final l = AppLocalizations.of(ctx);
    switch (f) {
      case _PaymentFilter.all:
        return l.allTime;
      case _PaymentFilter.paid:
        return l.paymentStatusPaid;
      case _PaymentFilter.partial:
        return l.paymentStatusPartial;
      case _PaymentFilter.due:
        return l.paymentStatusDue;
    }
  }

  // ── build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(backArrowIcon(context), color: AppColors.textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(l.allOrdersTitle,
            style: AppTheme.headingStyle
                .copyWith(fontSize: 20, color: AppColors.textColor)),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: l.sortLabel,
            icon: const Icon(SolarIconsOutline.sortVertical,
                color: AppColors.textColor,
                size: 22),
            onPressed: _showSortSheet,
          ),
          IconButton(
            tooltip: l.filterTitle,
            icon: Icon(SolarIconsOutline.filter,
              color: _hasActiveFilters
                  ? AppColors.primaryColor
                  : AppColors.textColor,
              size: 22,
            ),
            onPressed: _showFilterSheet,
          ),
        ],
      ),
      body: Consumer<OrderProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(
                child:
                    CircularProgressIndicator(color: AppColors.primaryColor));
          }
          final filtered = _process(provider.orders);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildKpiGrid(provider, l),
              _buildSearchBar(l),
              if (_hasActiveFilters) _buildFilterChips(l),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppDimens.gap16, 10, AppDimens.gap16, 4),
                child: Text(
                  '${filtered.length} ${filtered.length == 1 ? 'order' : 'orders'}',
                  style: AppTheme.subtitleStyle
                      .copyWith(fontSize: 11, color: AppColors.subtitleColor),
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? EmptyState(
                        icon: SolarIconsOutline.bag,
                        message: _hasActiveFilters || _searchQuery.isNotEmpty
                            ? l.noOrdersFound
                            : l.noOrders,
                      )
                    : AppRefreshView(
                        onRefresh: () => Provider.of<OrderProvider>(context,
                                listen: false)
                            .refresh(),
                        child: ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(
                              12, 4, 12, AppDimens.gap24),
                          itemCount: filtered.length,
                          itemBuilder: (ctx, i) =>
                              _AllOrderCard(order: filtered[i]),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ── KPI Grid — 2×2 + 1 full-width ────────────────────────────────────────

  Widget _buildKpiGrid(OrderProvider p, AppLocalizations l) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(
          AppDimens.gap16, AppDimens.gap12, AppDimens.gap16, AppDimens.gap12),
      child: Column(
        children: [
          // Row 1: Total + Pending
          Row(children: [
            Expanded(
                child: _kpiTile(
              label: l.kpiTotalOrders,
              value: p.totalOrdersCount,
              color: AppColors.primaryColor,
              icon: SolarIconsOutline.bag,
            )),
            const SizedBox(width: AppDimens.gap8),
            Expanded(
                child: _kpiTile(
              label: l.kpiPendingOrders,
              value: p.pendingOrdersCount,
              color: AppColors.statusPending,
              icon: SolarIconsOutline.clockCircle,
            )),
          ]),
          const SizedBox(height: AppDimens.gap8),
          // Row 2: Ready + Completed
          Row(children: [
            Expanded(
                child: _kpiTile(
              label: l.statusReady,
              value: p.readyOrdersCount,
              color: AppColors.statusReady,
              icon: SolarIconsOutline.box,
            )),
            const SizedBox(width: AppDimens.gap8),
            Expanded(
                child: _kpiTile(
              label: l.kpiCompleted,
              value: p.completedOrdersCount,
              color: AppColors.successColor,
              icon: SolarIconsOutline.checkSquare,
            )),
          ]),
          const SizedBox(height: AppDimens.gap8),
          // Row 3: Today's Deliveries — full width
          _kpiTile(
            label: l.kpiTodayDeliveries,
            value: p.todayDeliveriesCount,
            color: AppColors.statusReady,
            icon: SolarIconsOutline.calendarMark,
            fullWidth: true,
          ),
        ],
      ),
    );
  }

  Widget _kpiTile({
    required String label,
    required int value,
    required Color color,
    required IconData icon,
    bool fullWidth = false,
  }) {
    final tile = Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.07),
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(child: Icon(icon, color: color, size: 17)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$value',
                    style: AppTheme.headingStyle.copyWith(
                        fontSize: 22,
                        color: color,
                        fontWeight: FontWeight.w800)),
                Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.subtitleStyle.copyWith(
                        fontSize: 11, color: AppColors.subtitleColor)),
              ],
            ),
          ),
        ],
      ),
    );
    return fullWidth ? SizedBox(width: double.infinity, child: tile) : tile;
  }

  // ── Search bar ────────────────────────────────────────────────────────────

  Widget _buildSearchBar(AppLocalizations l) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(
          AppDimens.gap16, AppDimens.gap8, AppDimens.gap16, AppDimens.gap12),
      child: TextField(
        controller: _searchCtrl,
        style: AppTheme.subtitleStyle
            .copyWith(color: AppColors.textColor, fontSize: 14),
        decoration: InputDecoration(
          hintText: l.searchHint,
          hintStyle: AppTheme.subtitleStyle.copyWith(fontSize: 13),
          prefixIcon: const Icon(SolarIconsOutline.magnifier,
              color: AppColors.subtitleColor,
              size: 18),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(SolarIconsOutline.closeCircle,
                      color: AppColors.subtitleColor,
                      size: 16),
                  onPressed: () {
                    _searchCtrl.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(
              vertical: 0, horizontal: AppDimens.gap12),
          filled: true,
          fillColor: AppColors.scaffoldBackground,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimens.radiusCard),
              borderSide: BorderSide(color: Colors.grey.shade200)),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimens.radiusCard),
              borderSide: BorderSide(color: Colors.grey.shade200)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimens.radiusCard),
              borderSide:
                  const BorderSide(color: AppColors.primaryColor, width: 1.5)),
        ),
      ),
    );
  }

  // ── Active filter chips ───────────────────────────────────────────────────

  Widget _buildFilterChips(AppLocalizations l) {
    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(
            AppDimens.gap16, 0, AppDimens.gap16, AppDimens.gap12),
        child: Row(
          children: [
            if (_filterStatus != null)
              _chip(localizedOrderStatus(context, _filterStatus!),
                  () => setState(() => _filterStatus = null)),
            if (_paymentFilter != _PaymentFilter.all)
              _chip(_paymentLabel(context, _paymentFilter),
                  () => setState(() => _paymentFilter = _PaymentFilter.all)),
            if (_dateRange != null)
              _chip(
                  '${DateFormat('dd MMM').format(_dateRange!.start)} – ${DateFormat('dd MMM').format(_dateRange!.end)}',
                  () => setState(() => _dateRange = null)),
            if (_nameCtrl.text.isNotEmpty)
              _chip(_nameCtrl.text, () => setState(() => _nameCtrl.clear())),
            if (_phoneCtrl.text.isNotEmpty)
              _chip(_phoneCtrl.text, () => setState(() => _phoneCtrl.clear())),
            if (_orderNumCtrl.text.isNotEmpty)
              _chip(_orderNumCtrl.text,
                  () => setState(() => _orderNumCtrl.clear())),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, VoidCallback onRemove) {
    return Container(
      margin: const EdgeInsets.only(right: AppDimens.gap8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(AppDimens.radiusPill),
        border: Border.all(
            color: AppColors.primaryColor.withOpacity(0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label,
              style: AppTheme.subtitleStyle.copyWith(
                  fontSize: 11,
                  color: AppColors.primaryColor,
                  fontWeight: FontWeight.w600)),
          const SizedBox(width: 5),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(SolarIconsOutline.closeCircle,
                color: AppColors.primaryColor,
                size: 12),
          ),
        ],
      ),
    );
  }
}

// ── All Orders Card ───────────────────────────────────────────────────────────

class _AllOrderCard extends StatelessWidget {
  final OrderModel order;
  const _AllOrderCard({required this.order});

  static final DateFormat _inFmt = DateFormat('dd-MM-yyyy');
  static final DateFormat _outFmt = DateFormat('dd MMM yyyy');

  /// Navigate to the customer's profile screen.
  /// Safe — does nothing when clientId is empty or null.
  void _openCustomerProfile(BuildContext context) {
    final clientId = order.clientId.trim();
    if (clientId.isEmpty) return;
    Provider.of<ClientProvider>(context, listen: false)
        .fetchClientById(clientId);
    Navigator.pushNamed(
      context,
      AppRoutes.customerdetailscreen,
      arguments: {'clientId': clientId},
    );
  }

  String _fmtDate(String raw) {
    try {
      return _outFmt.format(_inFmt.parseStrict(raw));
    } catch (_) {
      return raw;
    }
  }

  Color _statusColor(String s) {
    switch (s.toLowerCase().trim()) {
      case 'completed':
        return AppColors.successColor;
      case 'received':
      case 'pending':
        return AppColors.statusPending;
      case 'active':
      case 'in progress':
      case 'stitching':
        return AppColors.statusInProgress;
      case 'ready':
      case 'ready for delivery':
        return AppColors.statusReady;
      case 'past due':
        return AppColors.statusPastDue;
      default:
        return AppColors.subtitleColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final sc = _statusColor(order.status);
    final initial = order.userName.trim().isEmpty
        ? '?'
        : order.userName.trim()[0].toUpperCase();
    final isPaid = order.dueAmount <= 0;
    final hasClientId = order.clientId.trim().isNotEmpty;

    // Subtitle line: clothing type + order number
    final subtitle = [
      order.clothingType,
      if (order.orderNumber.isNotEmpty) '#${order.orderNumber}',
    ].join('  ·  ');

    return GestureDetector(
      // ── Existing card tap: opens OrderDetailsModel dialog ──
      onTap: () => showDialog(
        context: context,
        builder: (_) => OrderDetailsModel(order: order),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            // ── Header ──────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Avatar
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: sc.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    alignment: Alignment.center,
                    child: Text(initial,
                        style: AppTheme.headingStyle.copyWith(
                            fontSize: 19,
                            color: sc,
                            fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(width: 12),
                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Name row + total amount
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // ── Customer name: tappable → customer profile ──
                            Expanded(
                              child: GestureDetector(
                                onTap: hasClientId
                                    ? () => _openCustomerProfile(context)
                                    : null,
                                behavior: HitTestBehavior.opaque,
                                child: Text(order.userName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.headingStyle.copyWith(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: hasClientId
                                            ? AppColors.primaryColor
                                            : AppColors.textColor,
                                        decoration: hasClientId
                                            ? TextDecoration.underline
                                            : TextDecoration.none,
                                        decorationColor: AppColors.primaryColor
                                            .withOpacity(0.5))),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text('Rs ${order.totalAmount.toStringAsFixed(0)}',
                                style: AppTheme.headingStyle.copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textColor)),
                          ],
                        ),
                        const SizedBox(height: 3),
                        // Clothing type + order number
                        Text(subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.subtitleStyle.copyWith(
                                fontSize: 11, color: AppColors.subtitleColor)),
                        const SizedBox(height: 7),
                        // Status + urgent badge
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: sc.withOpacity(0.10),
                                borderRadius:
                                    BorderRadius.circular(AppDimens.radiusPill),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 5,
                                    height: 5,
                                    decoration: BoxDecoration(
                                        color: sc, shape: BoxShape.circle),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                      localizedOrderStatus(
                                          context, order.status),
                                      style: AppTheme.subtitleStyle.copyWith(
                                          fontSize: 11,
                                          color: sc,
                                          fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                            if (order.isUrgent) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 3),
                                decoration: BoxDecoration(
                                    color: AppColors.errorSurface,
                                    borderRadius: BorderRadius.circular(5)),
                                child: Text('Urgent',
                                    style: AppTheme.subtitleStyle.copyWith(
                                        fontSize: 10,
                                        color: AppColors.errorColor,
                                        fontWeight: FontWeight.w700)),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Footer ──────────────────────────────────────────────────────
            Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius:
                    const BorderRadius.vertical(bottom: Radius.circular(14)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: Row(
                children: [
                  // Due date
                  Icon(SolarIconsOutline.calendar,
                      size: 13,
                      color: AppColors.subtitleColor),
                  const SizedBox(width: 4),
                  Text(_fmtDate(order.dueDate),
                      style: AppTheme.subtitleStyle.copyWith(
                          fontSize: 11, color: AppColors.subtitleColor)),
                  const Spacer(),
                  // Payment status
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isPaid
                          ? AppColors.successColor.withOpacity(0.10)
                          : AppColors.warningColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                    ),
                    child: Text(
                      isPaid
                          ? l.paymentStatusPaid
                          : 'Rs ${order.dueAmount.toStringAsFixed(0)} due',
                      style: AppTheme.subtitleStyle.copyWith(
                          fontSize: 11,
                          color: isPaid
                              ? AppColors.successColor
                              : AppColors.warningColor,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
