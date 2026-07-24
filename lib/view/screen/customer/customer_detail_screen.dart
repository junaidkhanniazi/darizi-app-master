import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:tailor_managment_system/core/constant/apptheme/app_dimens.dart';
import 'package:tailor_managment_system/core/constant/apptheme/app_text_styles.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/core/constant/nav_back_button.dart';
import 'package:tailor_managment_system/core/constant/order_status.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/model/client_model.dart';
import 'package:tailor_managment_system/model/order_model.dart';
import 'package:tailor_managment_system/view%20model/provider/client_provider.dart';
import 'package:tailor_managment_system/view%20model/provider/order_provider.dart';
import 'package:tailor_managment_system/core/constant/approutes/approutes.dart';
import 'package:tailor_managment_system/view/screen/customer/edit_customer_detail.dart';
import 'package:tailor_managment_system/view/screen/customer/historyorders_screen.dart';
import 'package:tailor_managment_system/view/widgets/app_refresh_view.dart';
import 'package:tailor_managment_system/view/widgets/custom_button.dart';

/// Redesigned customer profile: header, live KPI cards (orders, payments) and a
/// recent-orders section. All data is reactive — orders come from the live
/// [OrderProvider] stream and the client from the live [ClientProvider] list.
class CustomerDetailScreen extends StatefulWidget {
  const CustomerDetailScreen({super.key, required this.clientId});
  final String clientId;

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final cp = Provider.of<ClientProvider>(context, listen: false);
      cp.bindClients();
      cp.fetchClientById(widget.clientId);
      Provider.of<OrderProvider>(context, listen: false).bind();
    });
  }

  ClientModel? _resolveClient(ClientProvider cp) {
    for (final c in cp.clientList) {
      if (c.id == widget.clientId) return c;
    }
    return cp.client;
  }

  bool _isCompleted(OrderModel o) => o.status.toLowerCase().trim() == 'completed';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: AppColors.scaffoldBackground,
        elevation: 0,
        leading: IconButton(
          icon: Icon(backArrowIcon(context), color: AppColors.textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Consumer<ClientProvider>(
          builder: (_, cp, __) => Text(
            _resolveClient(cp)?.name ?? l.customersTitle,
            style: AppTheme.headingStyle
                .copyWith(color: AppColors.textColor, fontSize: 18),
          ),
        ),
        centerTitle: true,
      ),
      body: Consumer2<ClientProvider, OrderProvider>(
        builder: (context, cp, op, _) {
          final client = _resolveClient(cp);
          if (client == null) {
            if (cp.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            return Center(child: Text(l.clientNotFound));
          }

          final orders = op.orders
              .where((o) => o.clientId == widget.clientId)
              .toList()
            ..sort((a, b) => b.orderNumber.compareTo(a.orderNumber));

          final completed = orders.where(_isCompleted).length;
          final active = orders.length - completed;
          // Status-aware: a completed order counts as fully collected.
          final pending =
              orders.fold<double>(0, (s, o) => s + o.outstandingAmount);
          final paid =
              orders.fold<double>(0, (s, o) => s + o.collectedAmount);

          return AppRefreshView(
            onRefresh: () async {
              await cp.refreshClients();
              await op.refresh();
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppDimens.screenPadding),
              children: [
                _profileHeader(client, l),
                const SizedBox(height: AppDimens.gap16),
                _kpiGrid(l, orders.length, active, completed, paid, pending),
                const SizedBox(height: AppDimens.gap20),
                // Add ANOTHER order for this existing customer. Opens the same
                // measurement/order flow prefilled (and locked) with this
                // customer, so we never create a duplicate customer — every
                // new visit just adds an order to the same profile.
                CustomButton(
                  text: l.addNewOrder,
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppRoutes.addclient,
                    arguments: {'clientId': client.id},
                  ),
                ),
                const SizedBox(height: AppDimens.gap16),
                _quickActions(client, l),
                const SizedBox(height: AppDimens.gap24),
                Text(l.tabHistory, style: AppTextStyles.heading),
                const SizedBox(height: AppDimens.gap12),
                if (orders.isEmpty)
                  _emptyOrders(l)
                else
                  ...orders.take(5).map((o) => _orderRow(o, l)),
                if (orders.length > 5) ...[
                  const SizedBox(height: AppDimens.gap8),
                  Center(
                    child: TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              HistoryOrdersScreen(clientId: client.id),
                        ),
                      ),
                      child: Text(l.viewAllOrders),
                    ),
                  ),
                ],
                const SizedBox(height: AppDimens.gap24),
              ],
            ),
          );
        },
      ),
    );
  }

  // ── Profile header ─────────────────────────────────────────────────────────
  Widget _profileHeader(ClientModel client, AppLocalizations l) {
    final initial =
        client.name.trim().isNotEmpty ? client.name.trim()[0].toUpperCase() : '?';
    return Container(
      padding: const EdgeInsets.all(AppDimens.gap20),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(AppDimens.radiusSheet),
        boxShadow: AppDimens.cardShadow,
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: Colors.white.withOpacity(0.25),
            child: Text(initial,
                style: AppTextStyles.custom(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
          ),
          const SizedBox(width: AppDimens.gap16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(client.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.custom(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
                if (_hasValue(client.phone)) ...[
                  const SizedBox(height: AppDimens.gap6),
                  _headerLine(SolarIconsOutline.phone, client.phone),
                ],
                if (_hasValue(client.address)) ...[
                  const SizedBox(height: AppDimens.gap4),
                  _headerLine(SolarIconsOutline.mapPoint, client.address),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerLine(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.white.withOpacity(0.9)),
        const SizedBox(width: AppDimens.gap6),
        Expanded(
          child: Text(text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.custom(
                  fontSize: 13, color: Colors.white.withOpacity(0.95))),
        ),
      ],
    );
  }

  // ── KPI grid ───────────────────────────────────────────────────────────────
  Widget _kpiGrid(AppLocalizations l, int total, int active, int completed,
      double paid, double pending) {
    return Column(
      children: [
        Row(
          children: [
            _kpiCard(SolarIconsOutline.bag, l.totalOrders, '$total',
                AppColors.primaryColor),
            const SizedBox(width: AppDimens.gap12),
            _kpiCard(SolarIconsOutline.stopwatch, l.tabInProgress, '$active',
                AppColors.statusInProgress),
            const SizedBox(width: AppDimens.gap12),
            _kpiCard(SolarIconsOutline.checkSquare, l.statusCompleted,
                '$completed', AppColors.successColor),
          ],
        ),
        const SizedBox(height: AppDimens.gap12),
        Row(
          children: [
            _kpiCard(SolarIconsOutline.billList, l.invoicesTitle, '$total',
                AppColors.accentViolet),
            const SizedBox(width: AppDimens.gap12),
            _kpiCard(SolarIconsOutline.dangerTriangle, l.amountOutstanding,
                'Rs ${pending.toStringAsFixed(0)}', AppColors.warningColor),
            const SizedBox(width: AppDimens.gap12),
            _kpiCard(SolarIconsOutline.wallet, l.amountCollected,
                'Rs ${paid.toStringAsFixed(0)}', AppColors.successColor),
          ],
        ),
      ],
    );
  }

  Widget _kpiCard(IconData icon, String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
            vertical: AppDimens.gap16, horizontal: AppDimens.gap8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimens.radiusCard),
          boxShadow: AppDimens.cardShadow,
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(AppDimens.gap8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(AppDimens.radiusSmall),
              ),
              child: Icon(icon, size: AppDimens.iconMd, color: color),
            ),
            const SizedBox(height: AppDimens.gap8),
            FittedBox(
              child: Text(value,
                  style: AppTextStyles.custom(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textColor)),
            ),
            const SizedBox(height: 2),
            Text(label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.custom(
                    fontSize: 11, color: AppColors.subtitleColor)),
          ],
        ),
      ),
    );
  }

  // ── Quick actions ────────────────────────────────────────────────────────
  Widget _quickActions(ClientModel client, AppLocalizations l) {
    return Row(
      children: [
        _action(SolarIconsOutline.pen, l.commonEdit, () {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => EditDetailScreen(customerId: client.id)),
          );
        }),
        const SizedBox(width: AppDimens.gap12),
        _action(SolarIconsOutline.chart, l.measurementsTitle, () {
          Navigator.pushNamed(context, "/allMeasurements",
              arguments: {"clientId": client.id});
        }),
        const SizedBox(width: AppDimens.gap12),
        _action(SolarIconsOutline.stopwatch, l.tabHistory, () {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => HistoryOrdersScreen(clientId: client.id)),
          );
        }),
      ],
    );
  }

  Widget _action(IconData icon, String label, VoidCallback onTap) {
    return Expanded(
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppDimens.radiusCard),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: AppDimens.gap16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppDimens.radiusCard),
              boxShadow: AppDimens.cardShadow,
            ),
            child: Column(
              children: [
                Icon(icon, color: AppColors.primaryColor, size: AppDimens.iconLg),
                const SizedBox(height: AppDimens.gap6),
                Text(label,
                    style: AppTextStyles.custom(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryColor)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Recent order row ─────────────────────────────────────────────────────
  Widget _orderRow(OrderModel o, AppLocalizations l) {
    final isPaid = o.dueAmount <= 0;
    final statusColor = _statusColor(o.status);
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimens.gap10),
      padding: const EdgeInsets.all(AppDimens.gap12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        boxShadow: AppDimens.cardShadow,
      ),
      child: Row(
        children: [
          Container(width: 4, height: 40, color: statusColor),
          const SizedBox(width: AppDimens.gap12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(o.orderNumber.isEmpty ? o.clothingType : o.orderNumber,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.custom(
                        fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(o.status, style: AppTextStyles.caption),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('Rs ${o.totalAmount.toStringAsFixed(0)}',
                  style: AppTextStyles.custom(
                      fontSize: 13, fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(isPaid ? l.paymentStatusPaid : l.amountOutstanding,
                  style: AppTextStyles.custom(
                      fontSize: 11,
                      color:
                          isPaid ? AppColors.successColor : AppColors.warningColor)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _emptyOrders(AppLocalizations l) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.gap24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        boxShadow: AppDimens.cardShadow,
      ),
      child: Column(
        children: [
          const Icon(SolarIconsOutline.bag,
              size: 40, color: AppColors.mutedColor),
          const SizedBox(height: AppDimens.gap12),
          Text(l.noOrders,
              style: AppTextStyles.caption, textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase().trim()) {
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

  bool _hasValue(String? value) {
    final v = value?.trim() ?? '';
    return v.isNotEmpty && v.toUpperCase() != 'N/A';
  }
}
