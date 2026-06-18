import 'package:fl_chart/fl_chart.dart';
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
import 'package:tailor_managment_system/view%20model/provider/client_provider.dart';
import 'package:tailor_managment_system/view%20model/provider/order_provider.dart';
import 'package:tailor_managment_system/view/widgets/app_refresh_view.dart';

// ---------------------------------------------------------------------------
// Analytics data container – ALL computations done here once per Provider
// rebuild so that individual widgets stay pure/cheap.
// ---------------------------------------------------------------------------
class _AnalyticsData {
  final double totalRevenue;
  final double collected;
  final double outstanding;
  final double revenueToday;
  final double revenueThisWeek;
  final double revenueThisMonth;
  final double avgOrderValue;

  final int totalOrders;
  final int pendingOrders;
  final int inProgressOrders;
  final int completedOrders;
  final int readyForDelivery;
  final int urgentOrders;
  final int ordersToday;
  final int ordersThisWeek;
  final int ordersThisMonth;

  final int todayDeliveries;
  final int upcomingDeliveries;
  final int completedDeliveries;
  final int delayedDeliveries;

  final int totalCustomers;
  final int activeCustomers;
  final int customersWithPending;

  final Map<DateTime, double> revenueByMonth;
  final Map<String, int> ordersByStatus;
  final List<MapEntry<String, int>> topItems;

  final MapEntry<DateTime, double>? bestRevenueMonth;
  final MapEntry<String, int>? topCustomerEntry;

  const _AnalyticsData({
    required this.totalRevenue,
    required this.collected,
    required this.outstanding,
    required this.revenueToday,
    required this.revenueThisWeek,
    required this.revenueThisMonth,
    required this.avgOrderValue,
    required this.totalOrders,
    required this.pendingOrders,
    required this.inProgressOrders,
    required this.completedOrders,
    required this.readyForDelivery,
    required this.urgentOrders,
    required this.ordersToday,
    required this.ordersThisWeek,
    required this.ordersThisMonth,
    required this.todayDeliveries,
    required this.upcomingDeliveries,
    required this.completedDeliveries,
    required this.delayedDeliveries,
    required this.totalCustomers,
    required this.activeCustomers,
    required this.customersWithPending,
    required this.revenueByMonth,
    required this.ordersByStatus,
    required this.topItems,
    required this.bestRevenueMonth,
    required this.topCustomerEntry,
  });

  double get completionRate =>
      totalOrders == 0 ? 0 : (completedOrders / totalOrders) * 100;
  double get collectionRate =>
      totalRevenue == 0 ? 0 : (collected / totalRevenue) * 100;

  static DateTime? _parseDate(String s) {
    try {
      return DateFormat('dd-MM-yyyy').parseStrict(s);
    } catch (_) {
      return null;
    }
  }

  factory _AnalyticsData.compute(
      List<OrderModel> orders, int totalClientCount) {
    final now = DateTime.now();
    final today = DateUtils.dateOnly(now);
    final weekStart = today.subtract(Duration(days: today.weekday - 1));
    final monthStart = DateTime(now.year, now.month, 1);

    double totalRevenue = 0, collected = 0, outstanding = 0;
    double revenueToday = 0, revenueThisWeek = 0, revenueThisMonth = 0;
    int pendingOrders = 0,
        inProgressOrders = 0,
        completedOrders = 0,
        readyForDelivery = 0,
        urgentOrders = 0;
    int ordersToday = 0, ordersThisWeek = 0, ordersThisMonth = 0;
    int todayDeliveries = 0,
        upcomingDeliveries = 0,
        completedDeliveries = 0,
        delayedDeliveries = 0;

    final Map<DateTime, double> revenueByMonth = {};
    final Map<String, int> ordersByStatus = {};
    final Map<String, int> byItem = {};
    final Map<String, int> byCustomer = {};
    final Map<String, String> customerNames = {};
    final Set<String> activeClientIds = {};
    final Set<String> pendingClientIds = {};

    for (final o in orders) {
      final canon = OrderStatus.canonical(o.status);
      final bool done = canon == OrderStatus.completed;

      totalRevenue += o.totalAmount;
      // Completion settles the balance: a completed order's total counts as
      // collected and nothing stays outstanding.
      collected += o.collectedAmount;
      outstanding += o.outstandingAmount;

      if (o.isUrgent) urgentOrders++;

      ordersByStatus[canon] = (ordersByStatus[canon] ?? 0) + 1;

      if (canon == OrderStatus.pending) pendingOrders++;
      if (canon == OrderStatus.ready) readyForDelivery++;
      if (canon == OrderStatus.completed) completedOrders++;

      final dueDate = _parseDate(o.dueDate);
      if (dueDate != null) {
        final due = DateUtils.dateOnly(dueDate);
        final monthKey = DateTime(dueDate.year, dueDate.month);
        revenueByMonth[monthKey] =
            (revenueByMonth[monthKey] ?? 0) + o.totalAmount;

        if (!done) {
          if (due == today) todayDeliveries++;
          if (due.isAfter(today)) upcomingDeliveries++;
          if (due.isBefore(today)) delayedDeliveries++;
        } else {
          completedDeliveries++;
        }

        if (due == today) {
          revenueToday += o.totalAmount;
          ordersToday++;
        }
        if (!due.isBefore(weekStart)) {
          revenueThisWeek += o.totalAmount;
          ordersThisWeek++;
        }
        if (!due.isBefore(monthStart)) {
          revenueThisMonth += o.totalAmount;
          ordersThisMonth++;
        }
      }

      final t = o.clothingType.trim().isEmpty ? '—' : o.clothingType.trim();
      byItem[t] = (byItem[t] ?? 0) + 1;

      if (o.clientId.isNotEmpty) {
        activeClientIds.add(o.clientId);
        byCustomer[o.clientId] = (byCustomer[o.clientId] ?? 0) + 1;
        customerNames[o.clientId] = o.userName;
        if (o.outstandingAmount > 0) pendingClientIds.add(o.clientId);
      }
    }

    final topItems = (byItem.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value)))
        .take(5)
        .toList();

    MapEntry<DateTime, double>? bestMonth;
    for (final e in revenueByMonth.entries) {
      if (bestMonth == null || e.value > bestMonth.value) bestMonth = e;
    }

    MapEntry<String, int>? topCustomerEntry;
    MapEntry<String, int>? topRaw;
    for (final e in byCustomer.entries) {
      if (topRaw == null || e.value > topRaw.value) topRaw = e;
    }
    if (topRaw != null) {
      final name = customerNames[topRaw.key] ?? topRaw.key;
      topCustomerEntry = MapEntry(name, topRaw.value);
    }

    return _AnalyticsData(
      totalRevenue: totalRevenue,
      collected: collected,
      outstanding: outstanding,
      revenueToday: revenueToday,
      revenueThisWeek: revenueThisWeek,
      revenueThisMonth: revenueThisMonth,
      avgOrderValue: orders.isEmpty ? 0 : totalRevenue / orders.length,
      totalOrders: orders.length,
      pendingOrders: pendingOrders,
      inProgressOrders: inProgressOrders,
      completedOrders: completedOrders,
      readyForDelivery: readyForDelivery,
      urgentOrders: urgentOrders,
      ordersToday: ordersToday,
      ordersThisWeek: ordersThisWeek,
      ordersThisMonth: ordersThisMonth,
      todayDeliveries: todayDeliveries,
      upcomingDeliveries: upcomingDeliveries,
      completedDeliveries: completedDeliveries,
      delayedDeliveries: delayedDeliveries,
      totalCustomers: totalClientCount,
      activeCustomers: activeClientIds.length,
      customersWithPending: pendingClientIds.length,
      revenueByMonth: revenueByMonth,
      ordersByStatus: ordersByStatus,
      topItems: topItems,
      bestRevenueMonth: bestMonth,
      topCustomerEntry: topCustomerEntry,
    );
  }
}

// ---------------------------------------------------------------------------
// Root Screen
// ---------------------------------------------------------------------------
class OwnerAnalyticsScreen extends StatefulWidget {
  const OwnerAnalyticsScreen({super.key});

  @override
  State<OwnerAnalyticsScreen> createState() => _OwnerAnalyticsScreenState();
}

class _OwnerAnalyticsScreenState extends State<OwnerAnalyticsScreen>
    with SingleTickerProviderStateMixin {
  DateTimeRange? _range;
  late final TabController _tabController;

  // Shared brand chart palette (single source of truth in AppColors).
  static const List<Color> _palette = AppColors.chartPalette;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    Future.microtask(() {
      final op = Provider.of<OrderProvider>(context, listen: false);
      final cp = Provider.of<ClientProvider>(context, listen: false);
      op.bind();
      cp.bindClients();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  /// Wraps a tab in pull-to-refresh that re-syncs the live order/client streams.
  Widget _refreshable(Widget child) {
    return AppRefreshView(
      onRefresh: () async {
        await Provider.of<OrderProvider>(context, listen: false).refresh();
        await Provider.of<ClientProvider>(context, listen: false)
            .refreshClients();
      },
      child: child,
    );
  }

  bool _inRange(OrderModel o) {
    if (_range == null) return true;
    final d = _AnalyticsData._parseDate(o.dueDate);
    if (d == null) return false;
    final day = DateUtils.dateOnly(d);
    return !day.isBefore(DateUtils.dateOnly(_range!.start)) &&
        !day.isAfter(DateUtils.dateOnly(_range!.end));
  }

  Future<void> _pickRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDateRange: _range,
    );
    if (picked != null) setState(() => _range = picked);
  }

  String _money(num v) =>
      'Rs ${NumberFormat.decimalPattern().format(v.round())}';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final fmt = DateFormat('dd MMM yyyy', lang);

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(backArrowIcon(context), color: AppColors.textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(l.analyticsTitle,
            style: AppTheme.headingStyle.copyWith(color: AppColors.textColor)),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: l.filterByDate,
            icon: Icon(SolarIconsOutline.filter,
                color: _range != null
                    ? AppColors.primaryColor
                    : AppColors.textColor),
            onPressed: _pickRange,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            indicatorColor: AppColors.primaryColor,
            labelColor: AppColors.primaryColor,
            unselectedLabelColor: AppColors.subtitleColor,
            labelStyle: AppTheme.subtitleStyle
                .copyWith(fontWeight: FontWeight.w600, fontSize: 13),
            unselectedLabelStyle: AppTheme.subtitleStyle.copyWith(fontSize: 13),
            tabs: [
              Tab(text: l.revenueSection),
              Tab(text: l.orderSection),
              Tab(text: l.customerSection),
              Tab(text: l.deliverySection),
              Tab(text: l.businessInsights),
            ],
          ),
        ),
      ),
      body: Consumer2<OrderProvider, ClientProvider>(
        builder: (context, orderProvider, clientProvider, _) {
          if (orderProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final filtered = orderProvider.orders.where(_inRange).toList();
          final data = _AnalyticsData.compute(
              filtered, clientProvider.clientList.length);

          return Column(
            children: [
              if (_range != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: InputChip(
                      avatar: const Icon(SolarIconsOutline.calendar, size: 16),
                      label: Text(
                        l.dateRangeLabel(
                            fmt.format(_range!.start), fmt.format(_range!.end)),
                        style: AppTheme.subtitleStyle.copyWith(fontSize: 12),
                      ),
                      onDeleted: () => setState(() => _range = null),
                      deleteIcon: const Icon(Icons.close, size: 16),
                      backgroundColor: AppColors.primaryColor.withOpacity(0.08),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                  ),
                ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _refreshable(
                        _RevenueTab(data: data, money: _money, palette: _palette)),
                    _refreshable(
                        _OrderTab(data: data, money: _money, palette: _palette)),
                    _refreshable(_CustomerTab(data: data, money: _money)),
                    _refreshable(_DeliveryTab(data: data)),
                    _refreshable(_InsightsTab(
                        data: data, money: _money, palette: _palette)),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared helpers
// ---------------------------------------------------------------------------

/// Section card wrapper.
Widget _sectionCard({required String title, required Widget child}) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(AppDimens.gap16),
    decoration: BoxDecoration(
      color: AppColors.backgroundColor,
      borderRadius: BorderRadius.circular(AppDimens.radiusCard),
      boxShadow: AppDimens.cardShadow,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title,
            style: AppTheme.headingStyle
                .copyWith(fontSize: 15, color: AppColors.textColor)),
        const SizedBox(height: AppDimens.gap16),
        child,
      ],
    ),
  );
}

/// KPI card – uses mainAxisSize.min so it never overflows regardless of grid
/// cell height. The grid provides mainAxisExtent so we fix the height exactly.
Widget _kpiCard(
  String label,
  String value,
  IconData icon,
  Color color,
) {
  return Container(
    padding: const EdgeInsets.all(AppDimens.gap12),
    decoration: BoxDecoration(
      color: AppColors.backgroundColor,
      borderRadius: BorderRadius.circular(AppDimens.radiusCard),
      boxShadow: AppDimens.cardShadow,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(AppDimens.radiusInput),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(height: 7),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTheme.headingStyle
              .copyWith(fontSize: 16, color: AppColors.textColor),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTheme.subtitleStyle.copyWith(fontSize: 11),
        ),
      ],
    ),
  );
}

/// Responsive 2- or 3-column KPI grid. Uses SliverGridDelegateWithFixedCrossAxisCount
/// + mainAxisExtent so the height is explicit and can never overflow.
class _KpiGrid extends StatelessWidget {
  final List<Widget> cards;
  const _KpiGrid({required this.cards});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final cols = w > 500 ? 3 : 2;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        mainAxisSpacing: AppDimens.gap10,
        crossAxisSpacing: AppDimens.gap10,
        mainAxisExtent: 112, // fixed height – no overflow possible
      ),
      itemCount: cards.length,
      itemBuilder: (_, i) => cards[i],
    );
  }
}

Widget _progressRow(String label, double fraction, Color color) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: AppDimens.gap4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(label,
                  style: AppTheme.subtitleStyle.copyWith(fontSize: 13),
                  overflow: TextOverflow.ellipsis),
            ),
            Text('${(fraction.clamp(0.0, 1.0) * 100).toStringAsFixed(1)}%',
                style: AppTheme.subtitleStyle
                    .copyWith(fontSize: 13, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: fraction.clamp(0.0, 1.0),
            minHeight: 8,
            backgroundColor: color.withOpacity(0.1),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    ),
  );
}

Widget _emptyData(AppLocalizations l) => Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimens.gap24),
      child:
          Center(child: Text(l.notEnoughData, style: AppTheme.subtitleStyle)),
    );

// ---------------------------------------------------------------------------
// Tab 1 – Revenue
// ---------------------------------------------------------------------------
class _RevenueTab extends StatelessWidget {
  final _AnalyticsData data;
  final String Function(num) money;
  final List<Color> palette;

  const _RevenueTab(
      {required this.data, required this.money, required this.palette});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(AppDimens.screenPadding),
      children: [
        _KpiGrid(cards: [
          _kpiCard(l.revenueTotal, money(data.totalRevenue),
              SolarIconsOutline.wallet, AppColors.primaryColor),
          _kpiCard(l.amountCollected, money(data.collected),
              SolarIconsOutline.download, AppColors.successColor),
          _kpiCard(l.amountOutstanding, money(data.outstanding),
              SolarIconsOutline.dangerTriangle, AppColors.errorColor),
          _kpiCard(l.revenueToday, money(data.revenueToday),
              SolarIconsOutline.sun, AppColors.primaryColor),
          _kpiCard(l.revenueThisWeek, money(data.revenueThisWeek),
              SolarIconsOutline.calendar, AppColors.accentViolet),
          _kpiCard(l.revenueThisMonth, money(data.revenueThisMonth),
              SolarIconsOutline.chart, AppColors.statusInProgress),
        ]),
        const SizedBox(height: AppDimens.gap16),
        _sectionCard(
          title: l.revenueByMonth,
          child: data.revenueByMonth.isEmpty
              ? _emptyData(l)
              : _RevenueBarChart(data: data.revenueByMonth, money: money),
        ),
        const SizedBox(height: AppDimens.gap16),
        _sectionCard(
          title: l.collectionProgress,
          child: Column(
            children: [
              _progressRow(
                  l.amountCollected,
                  data.totalRevenue == 0
                      ? 0
                      : data.collected / data.totalRevenue,
                  AppColors.successColor),
              const SizedBox(height: AppDimens.gap8),
              _progressRow(
                  l.amountOutstanding,
                  data.totalRevenue == 0
                      ? 0
                      : data.outstanding / data.totalRevenue,
                  AppColors.errorColor),
            ],
          ),
        ),
        const SizedBox(height: AppDimens.gap24),
      ],
    );
  }
}

class _RevenueBarChart extends StatelessWidget {
  final Map<DateTime, double> data;
  final String Function(num) money;
  const _RevenueBarChart({required this.data, required this.money});

  @override
  Widget build(BuildContext context) {
    final keys = data.keys.toList()..sort();
    final shown = keys.length > 6 ? keys.sublist(keys.length - 6) : keys;
    final maxY =
        shown.map((k) => data[k]!).fold<double>(0, (a, b) => a > b ? a : b);
    final monthFmt = DateFormat('MMM');

    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxY == 0 ? 1 : maxY * 1.25,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) => FlLine(
              color: Colors.grey.withOpacity(0.15),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final i = value.toInt();
                  if (i < 0 || i >= shown.length) return const SizedBox();
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(monthFmt.format(shown[i]),
                        style: AppTheme.subtitleStyle.copyWith(fontSize: 11)),
                  );
                },
              ),
            ),
          ),
          barGroups: [
            for (int i = 0; i < shown.length; i++)
              BarChartGroupData(x: i, barRods: [
                BarChartRodData(
                  toY: data[shown[i]]!,
                  gradient: const LinearGradient(
                    colors: [AppColors.infoColor, AppColors.primaryColor],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                  width: 22,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(6)),
                ),
              ]),
          ],
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, _, rod, __) => BarTooltipItem(
                money(rod.toY),
                const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Tab 2 – Orders
// ---------------------------------------------------------------------------
class _OrderTab extends StatelessWidget {
  final _AnalyticsData data;
  final String Function(num) money;
  final List<Color> palette;

  const _OrderTab(
      {required this.data, required this.money, required this.palette});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(AppDimens.screenPadding),
      children: [
        _KpiGrid(cards: [
          _kpiCard(l.kpiTotalOrders, '${data.totalOrders}',
              SolarIconsOutline.bag, AppColors.primaryColor),
          _kpiCard(l.kpiPendingOrders, '${data.pendingOrders}',
              SolarIconsOutline.stopwatch, AppColors.statusPending),
          _kpiCard(l.readyForDelivery, '${data.readyForDelivery}',
              SolarIconsOutline.box, AppColors.statusReady),
          _kpiCard(l.kpiCompleted, '${data.completedOrders}',
              SolarIconsOutline.checkSquare, AppColors.successColor),
          _kpiCard(l.urgentOrders, '${data.urgentOrders}',
              SolarIconsOutline.dangerTriangle, AppColors.errorColor),
        ]),
        const SizedBox(height: AppDimens.gap16),
        _sectionCard(
          title: l.ordersThisWeek,
          child: Row(
            children: [
              Expanded(
                  child: _miniStat(l.ordersToday, '${data.ordersToday}',
                      AppColors.primaryColor)),
              Expanded(
                  child: _miniStat(l.ordersThisWeek, '${data.ordersThisWeek}',
                      AppColors.accentViolet)),
              Expanded(
                  child: _miniStat(l.ordersThisMonth, '${data.ordersThisMonth}',
                      AppColors.successColor)),
            ],
          ),
        ),
        const SizedBox(height: AppDimens.gap16),
        _sectionCard(
          title: l.ordersByStatus,
          child: data.ordersByStatus.isEmpty
              ? _emptyData(l)
              : _StatusDonutChart(
                  byStatus: data.ordersByStatus, palette: palette),
        ),
        const SizedBox(height: AppDimens.gap16),
        _sectionCard(
          title: l.completionRate,
          child: _progressRow(l.kpiCompleted, data.completionRate / 100,
              AppColors.successColor),
        ),
        const SizedBox(height: AppDimens.gap16),
        _sectionCard(
          title: l.topItems,
          child: data.topItems.isEmpty
              ? _emptyData(l)
              : _TopItemsBars(items: data.topItems),
        ),
        const SizedBox(height: AppDimens.gap24),
      ],
    );
  }

  Widget _miniStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(value,
            style: AppTheme.headingStyle.copyWith(fontSize: 22, color: color)),
        const SizedBox(height: 4),
        Text(label,
            style: AppTheme.subtitleStyle.copyWith(fontSize: 11),
            textAlign: TextAlign.center),
      ],
    );
  }
}

class _StatusDonutChart extends StatelessWidget {
  final Map<String, int> byStatus;
  final List<Color> palette;
  const _StatusDonutChart({required this.byStatus, required this.palette});

  @override
  Widget build(BuildContext context) {
    final entries = byStatus.entries.toList();
    return Row(
      children: [
        SizedBox(
          height: 150,
          width: 150,
          child: PieChart(
            PieChartData(
              centerSpaceRadius: 40,
              sectionsSpace: 2,
              sections: [
                for (int i = 0; i < entries.length; i++)
                  PieChartSectionData(
                    value: entries[i].value.toDouble(),
                    color: palette[i % palette.length],
                    title: '${entries[i].value}',
                    radius: 30,
                    titleStyle: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppDimens.gap12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = 0; i < entries.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                            color: palette[i % palette.length],
                            shape: BoxShape.circle),
                      ),
                      const SizedBox(width: AppDimens.gap8),
                      Expanded(
                        child: Text(
                          localizedOrderStatus(context, entries[i].key),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.subtitleStyle.copyWith(fontSize: 12),
                        ),
                      ),
                      Text('${entries[i].value}',
                          style: AppTheme.subtitleStyle.copyWith(
                              fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TopItemsBars extends StatelessWidget {
  final List<MapEntry<String, int>> items;
  const _TopItemsBars({required this.items});

  @override
  Widget build(BuildContext context) {
    final maxV = items.isEmpty ? 1 : items.first.value;
    return Column(
      children: [
        for (final e in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(e.key,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.subtitleStyle.copyWith(
                              fontSize: 13, color: AppColors.textColor)),
                    ),
                    const SizedBox(width: 8),
                    Text('${e.value}',
                        style: AppTheme.subtitleStyle.copyWith(
                            fontSize: 13, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: maxV == 0 ? 0 : e.value / maxV,
                    minHeight: 8,
                    backgroundColor: AppColors.primaryColor.withOpacity(0.1),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.primaryColor),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Tab 3 – Customers
// ---------------------------------------------------------------------------
class _CustomerTab extends StatelessWidget {
  final _AnalyticsData data;
  final String Function(num) money;
  const _CustomerTab({required this.data, required this.money});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(AppDimens.screenPadding),
      children: [
        _KpiGrid(cards: [
          _kpiCard(l.totalCustomers, '${data.totalCustomers}',
              SolarIconsOutline.usersGroupRounded, AppColors.primaryColor),
          _kpiCard(l.activeCustomers, '${data.activeCustomers}',
              SolarIconsOutline.userCheckRounded, AppColors.successColor),
          _kpiCard(l.customersWithPending, '${data.customersWithPending}',
              SolarIconsOutline.dangerTriangle, AppColors.errorColor),
        ]),
        const SizedBox(height: AppDimens.gap16),
        _sectionCard(
          title: l.customerSection,
          child: Column(
            children: [
              _progressRow(
                  l.activeCustomers,
                  data.totalCustomers == 0
                      ? 0
                      : data.activeCustomers / data.totalCustomers,
                  AppColors.successColor),
              const SizedBox(height: AppDimens.gap8),
              _progressRow(
                  l.customersWithPending,
                  data.totalCustomers == 0
                      ? 0
                      : data.customersWithPending / data.totalCustomers,
                  AppColors.errorColor),
            ],
          ),
        ),
        const SizedBox(height: AppDimens.gap16),
        _sectionCard(
          title: l.paymentSection,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(l.amountCollected,
                      style: AppTheme.subtitleStyle.copyWith(fontSize: 13)),
                  Text(money(data.collected),
                      style: AppTheme.headingStyle.copyWith(
                          fontSize: 15, color: AppColors.successColor)),
                ],
              ),
              const SizedBox(height: AppDimens.gap12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(l.amountOutstanding,
                      style: AppTheme.subtitleStyle.copyWith(fontSize: 13)),
                  Text(money(data.outstanding),
                      style: AppTheme.headingStyle.copyWith(
                          fontSize: 15, color: AppColors.errorColor)),
                ],
              ),
              const SizedBox(height: AppDimens.gap12),
              _progressRow(l.collectionProgress, data.collectionRate / 100,
                  AppColors.successColor),
            ],
          ),
        ),
        const SizedBox(height: AppDimens.gap24),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Tab 4 – Deliveries
// ---------------------------------------------------------------------------
class _DeliveryTab extends StatelessWidget {
  final _AnalyticsData data;
  const _DeliveryTab({required this.data});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(AppDimens.screenPadding),
      children: [
        _KpiGrid(cards: [
          _kpiCard(l.kpiTodayDeliveries, '${data.todayDeliveries}',
              SolarIconsOutline.box, AppColors.primaryColor),
          _kpiCard(l.upcomingDeliveries, '${data.upcomingDeliveries}',
              SolarIconsOutline.calendar, AppColors.accentViolet),
          _kpiCard(l.completedDeliveries, '${data.completedDeliveries}',
              SolarIconsOutline.checkSquare, AppColors.successColor),
          _kpiCard(l.delayedDeliveries, '${data.delayedDeliveries}',
              SolarIconsOutline.dangerTriangle, AppColors.errorColor),
        ]),
        const SizedBox(height: AppDimens.gap16),
        _sectionCard(
          title: l.deliverySection,
          child: Column(
            children: [
              _DeliveryStatRow(
                  label: l.kpiTodayDeliveries,
                  count: data.todayDeliveries,
                  color: AppColors.primaryColor),
              const Divider(height: 20),
              _DeliveryStatRow(
                  label: l.upcomingDeliveries,
                  count: data.upcomingDeliveries,
                  color: AppColors.accentViolet),
              const Divider(height: 20),
              _DeliveryStatRow(
                  label: l.readyForDelivery,
                  count: data.readyForDelivery,
                  color: AppColors.successColor),
              const Divider(height: 20),
              _DeliveryStatRow(
                  label: l.delayedDeliveries,
                  count: data.delayedDeliveries,
                  color: AppColors.errorColor),
            ],
          ),
        ),
        const SizedBox(height: AppDimens.gap24),
      ],
    );
  }
}

class _DeliveryStatRow extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  const _DeliveryStatRow(
      {required this.label, required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 6,
          height: 32,
          decoration: BoxDecoration(
              color: color, borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(width: AppDimens.gap12),
        Expanded(
          child: Text(label,
              style: AppTheme.subtitleStyle
                  .copyWith(fontSize: 14, color: AppColors.textColor)),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(AppDimens.radiusPill),
          ),
          child: Text('$count',
              style:
                  AppTheme.headingStyle.copyWith(fontSize: 15, color: color)),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Tab 5 – Business Insights
// ---------------------------------------------------------------------------
class _InsightsTab extends StatelessWidget {
  final _AnalyticsData data;
  final String Function(num) money;
  final List<Color> palette;
  const _InsightsTab(
      {required this.data, required this.money, required this.palette});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final monthFmt = DateFormat('MMMM yyyy');
    final nf = NumberFormat.decimalPattern();

    final insights = <_InsightItem>[];

    if (data.bestRevenueMonth != null) {
      insights.add(_InsightItem(
        icon: SolarIconsOutline.chart,
        color: AppColors.successColor,
        title: l.insightHighestMonth(
          monthFmt.format(data.bestRevenueMonth!.key),
          nf.format(data.bestRevenueMonth!.value.round()),
        ),
      ));
    }
    if (data.topCustomerEntry != null) {
      insights.add(_InsightItem(
        icon: SolarIconsOutline.userCheckRounded,
        color: AppColors.primaryColor,
        title: l.insightTopCustomer(
            data.topCustomerEntry!.key, data.topCustomerEntry!.value),
      ));
    }
    if (data.customersWithPending > 0) {
      insights.add(_InsightItem(
        icon: SolarIconsOutline.dangerTriangle,
        color: AppColors.errorColor,
        title: l.insightPendingBalance(data.customersWithPending),
      ));
    }
    if (data.readyForDelivery > 0) {
      insights.add(_InsightItem(
        icon: SolarIconsOutline.box,
        color: AppColors.accentViolet,
        title: l.insightReadyDelivery(data.readyForDelivery),
      ));
    }
    if (data.totalOrders > 0) {
      insights.add(_InsightItem(
        icon: SolarIconsOutline.checkSquare,
        color: AppColors.successColor,
        title: l.insightCompletionRate(data.completionRate.toStringAsFixed(1)),
      ));
    }
    if (data.delayedDeliveries > 0) {
      insights.add(_InsightItem(
        icon: SolarIconsOutline.stopwatch,
        color: AppColors.errorColor,
        title: '${data.delayedDeliveries} ${l.delayedDeliveries.toLowerCase()}',
      ));
    }
    if (data.urgentOrders > 0) {
      insights.add(_InsightItem(
        icon: SolarIconsOutline.dangerTriangle,
        color: AppColors.statusInProgress,
        title: '${data.urgentOrders} ${l.urgentOrders.toLowerCase()}',
      ));
    }

    return ListView(
      padding: const EdgeInsets.all(AppDimens.screenPadding),
      children: [
        _KpiGrid(cards: [
          _kpiCard(l.revenueTotal, money(data.totalRevenue),
              SolarIconsOutline.wallet, AppColors.primaryColor),
          _kpiCard(l.kpiTotalOrders, '${data.totalOrders}',
              SolarIconsOutline.bag, AppColors.infoColor),
          _kpiCard(l.totalCustomers, '${data.totalCustomers}',
              SolarIconsOutline.usersGroupRounded, AppColors.accentViolet),
          _kpiCard(
              l.completionRate,
              '${data.completionRate.toStringAsFixed(1)}%',
              SolarIconsOutline.chart,
              AppColors.successColor),
          _kpiCard(l.avgOrderValue, money(data.avgOrderValue),
              SolarIconsOutline.widget, AppColors.statusInProgress),
          _kpiCard(l.delayedDeliveries, '${data.delayedDeliveries}',
              SolarIconsOutline.dangerTriangle, AppColors.errorColor),
        ]),
        const SizedBox(height: AppDimens.gap16),
        _sectionCard(
          title: l.businessInsights,
          child: insights.isEmpty
              ? _emptyData(l)
              : Column(
                  children: insights.map((i) => _InsightCard(item: i)).toList(),
                ),
        ),
        const SizedBox(height: AppDimens.gap24),
      ],
    );
  }
}

class _InsightItem {
  final IconData icon;
  final Color color;
  final String title;
  const _InsightItem(
      {required this.icon, required this.color, required this.title});
}

class _InsightCard extends StatelessWidget {
  final _InsightItem item;
  const _InsightCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimens.gap8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: item.color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppDimens.radiusInput),
            ),
            child: Icon(item.icon, color: item.color, size: 18),
          ),
          const SizedBox(width: AppDimens.gap12),
          Expanded(
            child: Text(item.title,
                style: AppTheme.subtitleStyle
                    .copyWith(fontSize: 14, color: AppColors.textColor)),
          ),
        ],
      ),
    );
  }
}
