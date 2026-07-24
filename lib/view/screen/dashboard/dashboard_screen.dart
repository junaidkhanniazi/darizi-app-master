import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/approutes/approutes.dart';
import 'package:tailor_managment_system/core/constant/apptheme/app_dimens.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/core/constant/status_localizer.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/model/order_model.dart';
import 'package:tailor_managment_system/view%20model/provider/client_provider.dart';
import 'package:tailor_managment_system/view%20model/provider/order_provider.dart';
import 'package:tailor_managment_system/view/widgets/app_refresh_view.dart';
import 'package:tailor_managment_system/view/widgets/bottom_nav_bar.dart';
import 'package:tailor_managment_system/view/widgets/custom_drawer.dart';
import 'package:tailor_managment_system/view/widgets/custom_order_model.dart';
import 'package:tailor_managment_system/view/widgets/empty_state.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  int currentIndex = 0;
  String searchQuery = '';
  bool isSearching = false;
  late TabController _tabController;
  final TextEditingController searchController = TextEditingController();

  // Workflow tabs: Pending → Ready → Completed (accent from the status palette).
  static const _tabs = [
    _TabMeta('tabPending', AppColors.statusPending),
    _TabMeta('tabReadyForDelivery', AppColors.statusReady),
    _TabMeta('statusCompleted', AppColors.successColor),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(() => setState(() {}));
    Future.microtask(() {
      // Bind both live streams from the home screen so every module (orders,
      // invoices, customer pickers) reflects new customers/orders immediately.
      Provider.of<OrderProvider>(context, listen: false).bind();
      Provider.of<ClientProvider>(context, listen: false).bindClients();
    });
    searchController.addListener(() {
      setState(() => searchQuery = searchController.text.toLowerCase());
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    searchController.dispose();
    super.dispose();
  }

  List<OrderModel> _getTabOrders(OrderProvider p, int index) {
    switch (index) {
      case 0:
        return p.getPendingOrders();
      case 1:
        return p.getReadyOrders();
      case 2:
        return p.getCompletedOrders();
      default:
        return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final accent = _tabs[_tabController.index].color;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      drawer: const CustomDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(SolarIconsOutline.hamburgerMenu,
                color: AppColors.textColor),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        title: isSearching
            ? _buildSearchBar(l)
            : Text(l.appTitle,
                style: AppTheme.headingStyle
                    .copyWith(fontSize: 20, color: AppColors.textColor)),
        centerTitle: true,
        actions: [
          if (!isSearching) ...[
            IconButton(
              tooltip: l.analyticsTitle,
              icon: const Icon(SolarIconsOutline.chart,
                  color: AppColors.textColor,
                  size: 22),
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.ownerAnalytics),
            ),
            IconButton(
              icon: const Icon(SolarIconsOutline.magnifier,
                  color: AppColors.textColor,
                  size: 22),
              onPressed: () => setState(() => isSearching = true),
            ),
          ],
        ],
        bottom: isSearching
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(52),
                child: _buildTabBar(l, accent),
              ),
      ),
      body: Consumer<OrderProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(
                child:
                    CircularProgressIndicator(color: AppColors.primaryColor));
          }

          if (isSearching) {
            final all =
                provider.orders.where((o) => o.status != 'Completed').toList();
            return _buildOrderList(all, l);
          }

          return Column(
            children: [
              // ── Summary strip ──
              _buildSummaryStrip(provider, l),
              // ── Tab content ──
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: List.generate(_tabs.length, (i) {
                    return _buildOrderList(_getTabOrders(provider, i), l,
                        accentColor: _tabs[i].color);
                  }),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.addclient),
        backgroundColor: AppColors.primaryColor,
        elevation: 4,
        shape: const CircleBorder(),
        child: const Icon(SolarIconsOutline.addCircle, color: Colors.white, size: 24),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: CustomNavBar(
        currentIndex: currentIndex,
        onItemSelected: (i) => setState(() => currentIndex = i),
      ),
    );
  }

  // ── Custom tab bar ────────────────────────────────────────────────────────

  Widget _buildTabBar(AppLocalizations l, Color accent) {
    final labels = [
      l.tabPending,
      l.tabReadyForDelivery,
      l.statusCompleted,
    ];
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        indicatorSize: TabBarIndicatorSize.label,
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(width: 2.5, color: accent),
          insets: const EdgeInsets.symmetric(horizontal: 4),
        ),
        labelPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
        labelColor: accent,
        unselectedLabelColor: AppColors.subtitleColor,
        labelStyle: AppTheme.subtitleStyle
            .copyWith(fontWeight: FontWeight.w700, fontSize: 13),
        unselectedLabelStyle: AppTheme.subtitleStyle.copyWith(fontSize: 13),
        tabs: labels.map((t) => Tab(text: t)).toList(),
      ),
    );
  }

  // ── Summary strip (replaces old banner) ──────────────────────────────────

  Widget _buildSummaryStrip(OrderProvider p, AppLocalizations l) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(
          AppDimens.gap16, AppDimens.gap12, AppDimens.gap16, AppDimens.gap16),
      child: Row(
        children: [
          _stripStat(p.pendingOrdersCount.toString(), l.tabPending,
              AppColors.statusPending),
          _stripDivider(),
          _stripStat(p.readyOrdersCount.toString(), l.tabReadyForDelivery,
              AppColors.statusReady),
          _stripDivider(),
          _stripStat(p.completedOrdersCount.toString(), l.statusCompleted,
              AppColors.successColor),
          _stripDivider(),
          _stripStat(p.todayDeliveriesCount.toString(), l.tabTodayDeliveries,
              AppColors.statusToday),
          const Spacer(),
          // All orders pill
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, AppRoutes.allOrders),
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.gap12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primaryColor,
                borderRadius: BorderRadius.circular(AppDimens.radiusPill),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l.viewAllOrders,
                      style: AppTheme.subtitleStyle.copyWith(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(width: 4),
                  const Icon(SolarIconsOutline.altArrowRight,
                      color: Colors.white,
                      size: 13),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stripStat(String value, String label, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(value,
            style: AppTheme.headingStyle.copyWith(
                fontSize: 18, color: color, fontWeight: FontWeight.w800)),
        const SizedBox(height: 1),
        Text(label,
            style: AppTheme.subtitleStyle
                .copyWith(fontSize: 9, color: AppColors.subtitleColor)),
      ],
    );
  }

  Widget _stripDivider() => Container(
        height: 28,
        width: 1,
        margin: const EdgeInsets.symmetric(horizontal: AppDimens.gap12),
        color: Colors.grey.shade200,
      );

  // ── Search bar ────────────────────────────────────────────────────────────

  Widget _buildSearchBar(AppLocalizations l) {
    return TextField(
      controller: searchController,
      autofocus: true,
      style: AppTheme.subtitleStyle
          .copyWith(color: AppColors.textColor, fontSize: 15),
      decoration: InputDecoration(
        hintText: l.searchOrders,
        hintStyle: AppTheme.subtitleStyle.copyWith(fontSize: 15),
        prefixIcon: const Icon(SolarIconsOutline.magnifier,
            color: Colors.grey,
            size: 20),
        suffixIcon: IconButton(
          icon: const Icon(SolarIconsOutline.closeCircle,
              color: Colors.grey,
              size: 20),
          onPressed: () => setState(() {
            searchController.clear();
            isSearching = false;
          }),
        ),
        border: InputBorder.none,
      ),
    );
  }

  // ── Order list ────────────────────────────────────────────────────────────

  Widget _buildOrderList(List<OrderModel> orders, AppLocalizations l,
      {Color accentColor = AppColors.primaryColor}) {
    final filtered = orders.where((o) {
      if (searchQuery.isEmpty) return true;
      return o.userName.toLowerCase().contains(searchQuery) ||
          o.phoneNumber.toLowerCase().contains(searchQuery) ||
          o.clothingType.toLowerCase().contains(searchQuery) ||
          o.orderNumber.toLowerCase().contains(searchQuery);
    }).toList();

    if (filtered.isEmpty) {
      return EmptyState(
          icon: SolarIconsOutline.bag, message: l.noOrders);
    }

    return AppRefreshView(
      onRefresh: () =>
          Provider.of<OrderProvider>(context, listen: false).refresh(),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
            AppDimens.gap16, AppDimens.gap12, AppDimens.gap16, 80),
        itemCount: filtered.length,
        itemBuilder: (ctx, i) =>
            _DashboardOrderCard(order: filtered[i], accent: accentColor),
      ),
    );
  }
}

// ── Per-tab metadata ──────────────────────────────────────────────────────────

class _TabMeta {
  final String key;
  final Color color;
  const _TabMeta(this.key, this.color);
}

// ── Dashboard Order Card ──────────────────────────────────────────────────────

class _DashboardOrderCard extends StatelessWidget {
  final OrderModel order;
  final Color accent;

  const _DashboardOrderCard({
    required this.order,
    required this.accent,
  });

  /// Navigate to customer profile. Safe — does nothing if clientId is empty.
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

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final initial = order.userName.trim().isEmpty
        ? '?'
        : order.userName.trim()[0].toUpperCase();
    final hasClientId = order.clientId.trim().isNotEmpty;

    return GestureDetector(
      // ── Existing card-tap: opens OrderDetailsModel dialog ──
      onTap: () => showDialog(
        context: context,
        builder: (_) => OrderDetailsModel(order: order),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: AppDimens.gap12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppDimens.radiusCard),
          boxShadow: AppDimens.cardShadow,
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Left accent bar ──
              Container(
                width: 4,
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(AppDimens.radiusCard),
                    bottomLeft: Radius.circular(AppDimens.radiusCard),
                  ),
                ),
              ),
              // ── Content ──
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppDimens.gap12),
                  child: Row(
                    children: [
                      // ── Avatar + name: tappable → customer profile ──
                      GestureDetector(
                        // Stop the outer GestureDetector from firing when
                        // the owner taps on the avatar/name area.
                        onTap: hasClientId
                            ? () {
                                // Absorb the event so the parent dialog
                                // doesn't also open.
                              }
                            : null,
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: accent.withOpacity(0.10),
                            borderRadius:
                                BorderRadius.circular(AppDimens.radiusCard),
                          ),
                          alignment: Alignment.center,
                          child: Text(initial,
                              style: AppTheme.headingStyle.copyWith(
                                  fontSize: 18,
                                  color: accent,
                                  fontWeight: FontWeight.w700)),
                        ),
                      ),
                      const SizedBox(width: AppDimens.gap12),
                      // Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                // ── Customer name: tappable → profile ──
                                Expanded(
                                  child: GestureDetector(
                                    onTap: hasClientId
                                        ? () => _openCustomerProfile(context)
                                        : null,
                                    // Prevent card's onTap from triggering.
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
                                            decorationColor: AppColors
                                                .primaryColor
                                                .withOpacity(0.5))),
                                  ),
                                ),
                                if (order.isUrgent)
                                  Container(
                                    margin: const EdgeInsets.only(left: 6),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.errorSurface,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text('Urgent',
                                        style: AppTheme.subtitleStyle.copyWith(
                                            fontSize: 9,
                                            color: AppColors.errorColor,
                                            fontWeight: FontWeight.w700)),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(order.clothingType,
                                style: AppTheme.subtitleStyle.copyWith(
                                    fontSize: 12,
                                    color: AppColors.subtitleColor)),
                            const SizedBox(height: AppDimens.gap8),
                            Row(
                              children: [
                                // Due date
                                Icon(SolarIconsOutline.calendar,
                                    size: 11,
                                    color: AppColors.subtitleColor),
                                const SizedBox(width: 3),
                                Text(order.dueDate,
                                    style: AppTheme.subtitleStyle.copyWith(
                                        fontSize: 11,
                                        color: AppColors.subtitleColor)),
                                const Spacer(),
                                // Amount
                                Text(
                                    'Rs ${order.totalAmount.toStringAsFixed(0)}',
                                    style: AppTheme.subtitleStyle.copyWith(
                                        fontSize: 12,
                                        color: AppColors.textColor,
                                        fontWeight: FontWeight.w700)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Arrow
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Icon(Directionality.of(context) == TextDirection.rtl
                              ? SolarIconsOutline.altArrowLeft
                              : SolarIconsOutline.altArrowRight,
                          size: 16,
                          color: AppColors.subtitleColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
