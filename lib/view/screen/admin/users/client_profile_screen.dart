import 'dart:io';

import 'package:flutter/material.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:intl/intl.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/assets/images/assetspath.dart';
import 'package:tailor_managment_system/core/constant/apptheme/app_dimens.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/model/order_model.dart';
import 'package:tailor_managment_system/view%20model/provider/admin_provider.dart';
import 'package:tailor_managment_system/view%20model/services/admin_services.dart';

/// Admin: detailed business profile for a single shop owner.
class ClientProfileScreen extends StatefulWidget {
  final Client client;
  const ClientProfileScreen({super.key, required this.client});

  @override
  State<ClientProfileScreen> createState() => _ClientProfileScreenState();
}

class _ClientProfileScreenState extends State<ClientProfileScreen> {
  late final Future<ClientProfileStats> _future;

  @override
  void initState() {
    super.initState();
    _future = AdminServices().fetchClientProfileStats(widget.client.uid);
  }

  String _money(num v) => 'Rs ${NumberFormat.decimalPattern().format(v.round())}';

  @override
  Widget build(BuildContext context) {
    final c = widget.client;
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const HugeIcon(icon: HugeIcons.strokeRoundedArrowLeft01, color: AppColors.textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Client Profile',
            style: AppTheme.headingStyle.copyWith(color: AppColors.textColor)),
        centerTitle: true,
      ),
      body: FutureBuilder<ClientProfileStats>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final s = snap.data ?? ClientProfileStats();
          return ListView(
            padding: const EdgeInsets.all(AppDimens.screenPadding),
            children: [
              _header(c),
              const SizedBox(height: AppDimens.gap16),
              _subscriptionCard(s),
              const SizedBox(height: AppDimens.gap16),
              _kpiGrid(s),
              const SizedBox(height: AppDimens.gap16),
              _statusCard(s),
              const SizedBox(height: AppDimens.gap16),
              _recentCard(s),
              const SizedBox(height: AppDimens.gap24),
            ],
          );
        },
      ),
    );
  }

  Widget _surface({required Widget child}) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppDimens.gap16),
        decoration: BoxDecoration(
          color: AppColors.backgroundColor,
          borderRadius: BorderRadius.circular(AppDimens.radiusCard),
          boxShadow: AppDimens.cardShadow,
        ),
        child: child,
      );

  Widget _header(Client c) {
    final hasLocal =
        c.profileImage.isNotEmpty && File(c.profileImage).existsSync();
    return _surface(
      child: Row(
        children: [
          CircleAvatar(
            radius: 34,
            backgroundColor: AppColors.primaryColor.withOpacity(0.1),
            backgroundImage: hasLocal
                ? FileImage(File(c.profileImage))
                : const AssetImage(Assetspath.logo) as ImageProvider,
          ),
          const SizedBox(width: AppDimens.gap16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c.name,
                    style: AppTheme.headingStyle.copyWith(fontSize: 18)),
                const SizedBox(height: 4),
                _line(HugeIcons.strokeRoundedMail01, c.email),
                if (c.shopAddress.trim().isNotEmpty &&
                    c.shopAddress.toUpperCase() != 'N/A') ...[
                  const SizedBox(height: 2),
                  _line(HugeIcons.strokeRoundedLocation01, c.shopAddress),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _line(HugeIconData icon, String text) => Row(
        children: [
          HugeIcon(icon: icon, size: 14, color: AppColors.subtitleColor),
          const SizedBox(width: 6),
          Expanded(
            child: Text(text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.subtitleStyle.copyWith(fontSize: 13)),
          ),
        ],
      );

  Widget _subscriptionCard(ClientProfileStats s) {
    final plan = s.currentPlanName ?? 'No Plan';
    final status = s.currentStatus ?? '—';
    final isActive = status.toLowerCase() == 'active';
    return _surface(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppDimens.radiusInput),
            ),
            child: const HugeIcon(icon: HugeIcons.strokeRoundedTicketStar,
                color: AppColors.primaryColor),
          ),
          const SizedBox(width: AppDimens.gap16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(plan,
                    style: AppTheme.headingStyle.copyWith(fontSize: 16)),
                if (s.currentPlanPrice != null)
                  Text('Rs ${s.currentPlanPrice}',
                      style: AppTheme.subtitleStyle.copyWith(fontSize: 13)),
              ],
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: (isActive ? AppColors.successColor : AppColors.subtitleColor)
                  .withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppDimens.radiusPill),
            ),
            child: Text(
              status,
              style: AppTheme.subtitleStyle.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color:
                    isActive ? AppColors.successColor : AppColors.subtitleColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kpiGrid(ClientProfileStats s) {
    final items = [
      ['Customers', '${s.customers}', HugeIcons.strokeRoundedUser, AppColors.primaryColor],
      ['Orders', '${s.orders}', HugeIcons.strokeRoundedShoppingBag01, const Color(0xFF2196F3)],
      ['Revenue', _money(s.revenue), HugeIcons.strokeRoundedWallet01, AppColors.successColor],
      ['Collected', _money(s.collected), HugeIcons.strokeRoundedDownload04, AppColors.primaryColor],
      ['Outstanding', _money(s.outstanding), HugeIcons.strokeRoundedAlert02, const Color(0xFFEF4444)],
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: AppDimens.gap12,
      crossAxisSpacing: AppDimens.gap12,
      childAspectRatio: 1.8,
      children: [
        for (final it in items)
          _surface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                HugeIcon(
                    icon: it[2] as HugeIconData,
                    color: it[3] as Color,
                    size: 20),
                Text(it[1] as String,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.headingStyle.copyWith(fontSize: 17)),
                Text(it[0] as String,
                    style: AppTheme.subtitleStyle.copyWith(fontSize: 12)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _statusCard(ClientProfileStats s) {
    if (s.statusCounts.isEmpty) return const SizedBox.shrink();
    final entries = s.statusCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxV = entries.first.value;
    return _surface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Orders by status',
              style: AppTheme.headingStyle.copyWith(fontSize: 16)),
          const SizedBox(height: AppDimens.gap12),
          for (final e in entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(e.key,
                          style: AppTheme.subtitleStyle.copyWith(
                              fontSize: 13, color: AppColors.textColor)),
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
      ),
    );
  }

  Widget _recentCard(ClientProfileStats s) {
    return _surface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Recent activity',
              style: AppTheme.headingStyle.copyWith(fontSize: 16)),
          const SizedBox(height: AppDimens.gap12),
          if (s.recentOrders.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppDimens.gap12),
              child: Text('No orders yet', style: AppTheme.subtitleStyle),
            )
          else
            for (final OrderModel o in s.recentOrders)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    const HugeIcon(icon: HugeIcons.strokeRoundedShoppingBag01,
                        size: 18, color: AppColors.primaryColor),
                    const SizedBox(width: AppDimens.gap12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${o.userName} • ${o.clothingType}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.subtitleStyle.copyWith(
                                fontSize: 13, color: AppColors.textColor),
                          ),
                          Text('${o.status} · Due ${o.dueDate}',
                              style:
                                  AppTheme.subtitleStyle.copyWith(fontSize: 11)),
                        ],
                      ),
                    ),
                    Text(_money(o.totalAmount),
                        style: AppTheme.subtitleStyle.copyWith(
                            fontSize: 13, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
