import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:tailor_managment_system/core/constant/approutes/approutes.dart';
import 'package:tailor_managment_system/core/constant/apptheme/app_dimens.dart';
import 'package:tailor_managment_system/core/constant/apptheme/app_text_styles.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/core/constant/order_status.dart';
import 'package:tailor_managment_system/core/constant/status_localizer.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/model/order_model.dart';
import 'package:tailor_managment_system/view%20model/provider/client_provider.dart';
import 'package:tailor_managment_system/view%20model/provider/order_provider.dart';

class OrderDetailsModel extends StatefulWidget {
  final OrderModel order;

  const OrderDetailsModel({super.key, required this.order});

  @override
  State<OrderDetailsModel> createState() => _OrderDetailsModelState();
}

class _OrderDetailsModelState extends State<OrderDetailsModel> {
  late String _selected;
  bool _saving = false;

  OrderModel get order => widget.order;

  @override
  void initState() {
    super.initState();
    _selected = OrderStatus.canonical(order.status);
  }

  void _openCustomerProfile() {
    final clientId = order.clientId.trim();
    if (clientId.isEmpty) return;
    Navigator.of(context).pop();
    Provider.of<ClientProvider>(context, listen: false)
        .fetchClientById(clientId);
    Navigator.pushNamed(context, AppRoutes.customerdetailscreen,
        arguments: {'clientId': clientId});
  }

  Future<void> _save(AppLocalizations l) async {
    setState(() => _saving = true);
    final ok = await Provider.of<OrderProvider>(context, listen: false)
        .updateOrderStatus(order.clientId, order.orderId, _selected);
    if (!mounted) return;
    setState(() => _saving = false);

    Fluttertoast.showToast(
      msg: ok ? l.statusUpdated : l.statusUpdateFailed,
      backgroundColor:
          ok ? AppColors.successColor : AppColors.errorColor,
      textColor: Colors.white,
    );
    if (ok) Navigator.of(context).pop();
  }

  IconData _iconFor(String status) {
    switch (status) {
      case OrderStatus.ready:
        return SolarIconsOutline.box;
      case OrderStatus.completed:
        return SolarIconsOutline.checkSquare;
      default:
        return SolarIconsOutline.clockCircle;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final hasClientId = order.clientId.trim().isNotEmpty;
    final current = OrderStatus.canonical(order.status);

    return Dialog(
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimens.radiusSheet)),
      backgroundColor: AppColors.backgroundColor,
      child: ConstrainedBox(
        constraints:
            BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.9),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimens.gap20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: hasClientId ? _openCustomerProfile : null,
                child: CircleAvatar(
                  radius: 32,
                  backgroundColor: AppColors.primarySurface,
                  child: Text(
                    order.userName.trim().isNotEmpty
                        ? order.userName.trim()[0].toUpperCase()
                        : '?',
                    style: AppTextStyles.custom(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryColor),
                  ),
                ),
              ),
              const SizedBox(height: AppDimens.gap12),
              GestureDetector(
                onTap: hasClientId ? _openCustomerProfile : null,
                child: Text(order.userName,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.custom(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: hasClientId
                            ? AppColors.primaryColor
                            : AppColors.textColor)),
              ),
              if (order.clothingType.trim().isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(order.clothingType, style: AppTextStyles.caption),
              ],
              const SizedBox(height: AppDimens.gap16),
              const Divider(height: 1, color: AppColors.divider),
              const SizedBox(height: AppDimens.gap8),
              _detailRow(l.orderNumberLabel, order.orderNumber),
              _detailRow(l.priceLabel, 'Rs ${order.totalAmount.toStringAsFixed(0)}'),
              _detailRow(l.dueDateLabel, order.dueDate),
              _detailRow(
                  l.statusLabel, localizedOrderStatus(context, current)),
              const SizedBox(height: AppDimens.gap16),

              // ── Status workflow cards ──────────────────────────────────────
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(l.updateStatusTitle, style: AppTextStyles.label),
              ),
              const SizedBox(height: AppDimens.gap8),
              Row(
                children: [
                  for (int i = 0; i < OrderStatus.workflow.length; i++) ...[
                    if (i > 0) const SizedBox(width: AppDimens.gap8),
                    Expanded(child: _statusCard(OrderStatus.workflow[i], l)),
                  ],
                ],
              ),
              const SizedBox(height: AppDimens.gap20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: (_saving || _selected == current)
                      ? null
                      : () => _save(l),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppDimens.radiusCard)),
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : Text(l.updateStatusTitle,
                          style: AppTheme.buttonTextStyle),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusCard(String status, AppLocalizations l) {
    final selected = _selected == status;
    final color = OrderStatus.color(status);
    return GestureDetector(
      onTap: () => setState(() => _selected = status),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(
            vertical: AppDimens.gap12, horizontal: AppDimens.gap4),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.12) : AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimens.radiusCard),
          border: Border.all(
            color: selected ? color : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(_iconFor(status),
                color: selected ? color : AppColors.subtitleColor,
                size: AppDimens.iconMd),
            const SizedBox(height: AppDimens.gap6),
            Text(
              localizedOrderStatus(context, status),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.custom(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? color : AppColors.subtitleColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimens.gap6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: AppTextStyles.caption),
          Flexible(
            child: Text(value,
                textAlign: TextAlign.end,
                style: AppTextStyles.custom(
                    fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
