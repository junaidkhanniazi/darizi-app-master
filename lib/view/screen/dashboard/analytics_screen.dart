import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/apptheme/app_dimens.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/core/constant/nav_back_button.dart';
import 'package:tailor_managment_system/core/constant/status_localizer.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/model/order_model.dart';
import 'package:tailor_managment_system/view%20model/provider/order_provider.dart';

/// Owner business analytics: KPIs, revenue trend, status mix, top items —
/// all computed in-memory from the shop's orders, with a date-range filter.
class OwnerAnalyticsScreen extends StatefulWidget {
  const OwnerAnalyticsScreen({super.key});

  @override
  State<OwnerAnalyticsScreen> createState() => _OwnerAnalyticsScreenState();
}

class _OwnerAnalyticsScreenState extends State<OwnerAnalyticsScreen> {
  DateTimeRange? _range;

  // Chart palette — local to analytics (data-viz only; not brand tokens).
  static const List<Color> _palette = [
    AppColors.primaryColor,
    AppColors.successColor,
    Color(0xFF2196F3),
    Color(0xFFF59E0B),
    Color(0xFF9CA3AF),
    Color(0xFFEF4444),
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final p = Provider.of<OrderProvider>(context, listen: false);
      if (p.orders.isEmpty) p.fetchOrders();
    });
  }

  DateTime? _parse(String s) {
    try {
      return DateFormat('dd-MM-yyyy').parseStrict(s);
    } catch (_) {
      return null;
    }
  }

  String _money(num v) => 'Rs ${NumberFormat.decimalPattern().format(v.round())}';

  Future<void> _pickRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDateRange: _range,
    );
    if (picked != null) setState(() => _range = picked);
  }

  bool _inRange(OrderModel o) {
    if (_range == null) return true;
    final d = _parse(o.dueDate);
    if (d == null) return false;
    final day = DateUtils.dateOnly(d);
    return !day.isBefore(DateUtils.dateOnly(_range!.start)) &&
        !day.isAfter(DateUtils.dateOnly(_range!.end));
  }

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
          icon: HugeIcon(icon: backArrowIcon(context), color: AppColors.textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(l.analyticsTitle,
            style: AppTheme.headingStyle.copyWith(color: AppColors.textColor)),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: l.filterByDate,
            icon: HugeIcon(icon: HugeIcons.strokeRoundedFilter,
                color:
                    _range != null ? AppColors.primaryColor : AppColors.textColor),
            onPressed: _pickRange,
          ),
        ],
      ),
      body: Consumer<OrderProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final orders = provider.orders.where(_inRange).toList();

          final revenue =
              orders.fold<double>(0, (s, o) => s + o.totalAmount);
          final collected =
              orders.fold<double>(0, (s, o) => s + o.advancedAmount);
          final outstanding =
              orders.fold<double>(0, (s, o) => s + o.dueAmount);
          final completed =
              orders.where((o) => o.status == 'Completed').length;
          final avg = orders.isEmpty ? 0.0 : revenue / orders.length;

          return ListView(
            padding: const EdgeInsets.all(AppDimens.screenPadding),
            children: [
              // Active range chip
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: InputChip(
                  avatar: const HugeIcon(icon: HugeIcons.strokeRoundedCalendar03, size: 18),
                  label: Text(_range == null
                      ? l.allTime
                      : l.dateRangeLabel(
                          fmt.format(_range!.start), fmt.format(_range!.end))),
                  onDeleted:
                      _range == null ? null : () => setState(() => _range = null),
                  deleteIcon: _range == null
                      ? null
                      : const Icon(Icons.close, size: 18),
                  backgroundColor: AppColors.primaryColor.withOpacity(0.08),
                ),
              ),
              const SizedBox(height: AppDimens.gap16),

              // KPI grid
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: AppDimens.gap12,
                crossAxisSpacing: AppDimens.gap12,
                childAspectRatio: 1.7,
                children: [
                  _kpi(l.revenueTotal, _money(revenue), HugeIcons.strokeRoundedWallet01,
                      AppColors.primaryColor),
                  _kpi(l.amountCollected, _money(collected),
                      HugeIcons.strokeRoundedDownload04, AppColors.successColor),
                  _kpi(l.amountOutstanding, _money(outstanding),
                      HugeIcons.strokeRoundedAlert02, const Color(0xFFEF4444)),
                  _kpi(l.totalOrders, '${orders.length}', HugeIcons.strokeRoundedShoppingBag01,
                      const Color(0xFF2196F3)),
                  _kpi(l.completedLabel, '$completed', HugeIcons.strokeRoundedCheckmarkSquare02,
                      AppColors.successColor),
                  _kpi(l.avgOrderValue, _money(avg), HugeIcons.strokeRoundedAnalytics01,
                      AppColors.primaryColor),
                ],
              ),
              const SizedBox(height: AppDimens.gap16),

              _card(l.revenueByMonth, _revenueChart(orders, l)),
              const SizedBox(height: AppDimens.gap16),
              _card(l.ordersByStatus, _statusChart(context, orders, l)),
              const SizedBox(height: AppDimens.gap16),
              _card(l.topItems, _topItems(orders, l)),
              const SizedBox(height: AppDimens.gap24),
            ],
          );
        },
      ),
    );
  }

  // --- building blocks -----------------------------------------------------

  Widget _kpi(String label, String value, HugeIconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.gap16),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        boxShadow: AppDimens.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppDimens.radiusInput),
            ),
            child: HugeIcon(icon: icon, color: color, size: 20),
          ),
          Text(value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.headingStyle.copyWith(fontSize: 18)),
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.subtitleStyle.copyWith(fontSize: 12)),
        ],
      ),
    );
  }

  Widget _card(String title, Widget child) {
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
        children: [
          Text(title, style: AppTheme.headingStyle.copyWith(fontSize: 16)),
          const SizedBox(height: AppDimens.gap16),
          child,
        ],
      ),
    );
  }

  Widget _empty(AppLocalizations l) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AppDimens.gap24),
        child: Center(
            child: Text(l.notEnoughData, style: AppTheme.subtitleStyle)),
      );

  /// Revenue grouped by month (last up to 6 buckets present).
  Widget _revenueChart(List<OrderModel> orders, AppLocalizations l) {
    final Map<DateTime, double> byMonth = {};
    for (final o in orders) {
      final d = _parse(o.dueDate);
      if (d == null) continue;
      final key = DateTime(d.year, d.month);
      byMonth[key] = (byMonth[key] ?? 0) + o.totalAmount;
    }
    if (byMonth.isEmpty) return _empty(l);

    final keys = byMonth.keys.toList()..sort();
    final shown = keys.length > 6 ? keys.sublist(keys.length - 6) : keys;
    final maxY = shown.map((k) => byMonth[k]!).fold<double>(0, (a, b) => a > b ? a : b);
    final monthFmt = DateFormat('MMM');

    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxY == 0 ? 1 : maxY * 1.2,
          gridData: const FlGridData(show: false),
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
                  toY: byMonth[shown[i]]!,
                  color: AppColors.primaryColor,
                  width: 18,
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(6)),
                ),
              ]),
          ],
        ),
      ),
    );
  }

  /// Orders-by-status donut with a legend.
  Widget _statusChart(
      BuildContext context, List<OrderModel> orders, AppLocalizations l) {
    if (orders.isEmpty) return _empty(l);
    final Map<String, int> byStatus = {};
    for (final o in orders) {
      byStatus[o.status] = (byStatus[o.status] ?? 0) + 1;
    }
    final entries = byStatus.entries.toList();
    return Row(
      children: [
        SizedBox(
          height: 140,
          width: 140,
          child: PieChart(
            PieChartData(
              centerSpaceRadius: 36,
              sectionsSpace: 2,
              sections: [
                for (int i = 0; i < entries.length; i++)
                  PieChartSectionData(
                    value: entries[i].value.toDouble(),
                    color: _palette[i % _palette.length],
                    title: '${entries[i].value}',
                    radius: 28,
                    titleStyle: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppDimens.gap16),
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
                          color: _palette[i % _palette.length],
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: AppDimens.gap8),
                      Expanded(
                        child: Text(
                          localizedOrderStatus(context, entries[i].key),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.subtitleStyle.copyWith(fontSize: 13),
                        ),
                      ),
                      Text('${entries[i].value}',
                          style: AppTheme.subtitleStyle.copyWith(
                              fontSize: 13, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// Top garment types by count (horizontal bars).
  Widget _topItems(List<OrderModel> orders, AppLocalizations l) {
    if (orders.isEmpty) return _empty(l);
    final Map<String, int> byType = {};
    for (final o in orders) {
      final t = o.clothingType.trim().isEmpty ? '—' : o.clothingType.trim();
      byType[t] = (byType[t] ?? 0) + 1;
    }
    final sorted = byType.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = sorted.take(5).toList();
    final maxV = top.first.value;

    return Column(
      children: [
        for (final e in top)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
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
                          style: AppTheme.subtitleStyle
                              .copyWith(fontSize: 13, color: AppColors.textColor)),
                    ),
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
