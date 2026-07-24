import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/app_icons.dart';
import 'package:tailor_managment_system/core/constant/apptheme/app_dimens.dart';
import 'package:tailor_managment_system/core/constant/apptheme/apptheme.dart';
import 'package:tailor_managment_system/core/constant/nav_back_button.dart';
import 'package:tailor_managment_system/l10n/generated/app_localizations.dart';
import 'package:tailor_managment_system/view%20model/provider/auth_provider.dart';
import 'package:tailor_managment_system/view%20model/provider/client_provider.dart';
import 'package:tailor_managment_system/view%20model/provider/shop_branding_provider.dart';

class InvoiceScreen extends StatefulWidget {
  final String clientId;
  const InvoiceScreen({super.key, required this.clientId});

  @override
  State<InvoiceScreen> createState() => _InvoiceScreenState();
}

class _InvoiceScreenState extends State<InvoiceScreen> {
  bool _isSharingInvoice = false;
  bool _isOpeningWhatsApp = false;

  // ── Brand colors — sourced from AppColors (single source of truth). The
  // header/accent is the brand primary; "due" uses the semantic warning color
  // and "paid" the semantic success color. No off-brand teal/green literals.
  static const Color _greenish = AppColors.primaryColor; // header/accent
  static const Color _orangeText = AppColors.warningColor;
  static const Color _orangeFill = AppColors.warningSurface;
  static const Color _orangeBorder = AppColors.warningColor;
  static const Color _greenText = AppColors.successDark;
  static const Color _greenFill = AppColors.successSurface;
  static const Color _green = AppColors.successDark;

  // withOpacity() cannot be const – keep these as regular fields
  final Color _greenBorder = AppColors.successColor.withOpacity(0.5);
  final Color _white70 = Colors.white.withOpacity(0.7);
  final Color _white75 = Colors.white.withOpacity(0.75);
  final Color _whiteDivider = Colors.white.withOpacity(0.2);

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<ClientProvider>(context, listen: false)
          .fetchClientOrderForInvoice(widget.clientId);
      Provider.of<ShopBrandingProvider>(context, listen: false).loadLogo();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ClientProvider>(context);
    final branding = Provider.of<ShopBrandingProvider>(context);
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
        title: Text(
          l.invoiceTitle,
          style: AppTheme.headingStyle
              .copyWith(color: AppColors.textColor, fontSize: 18),
        ),
        centerTitle: true,
      ),
      // Only blank the screen on the FIRST load. Once the invoice is on screen,
      // a Share action toggling the provider's isLoading must NOT replace the
      // page with a spinner (that looked like the screen was reopening) — the
      // action buttons carry their own loading state instead.
      body: provider.isLoading && provider.items.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : provider.items.isEmpty
              ? _buildNothingDue(l)
              : SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimens.screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Paper invoice card ──────────────────────────────────
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppDimens.radiusCard),
                      border:
                          Border.all(color: AppColors.cardColor, width: 0.5),
                      boxShadow: AppDimens.cardShadow,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeader(provider, branding, fmt, l),
                        Padding(
                          padding: const EdgeInsets.all(AppDimens.gap16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildBillRow(provider, l),
                              const SizedBox(height: 14),
                              _buildOrderTable(provider, l),
                              const SizedBox(height: 14),
                              _buildSummaryCard(provider, l),
                            ],
                          ),
                        ),
                        _buildFooter(provider, l),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimens.gap20),
                  _buildActionButtons(provider, branding, l),
                  const SizedBox(height: AppDimens.gap24),
                ],
              ),
            ),
    );
  }

  // ── Empty state: no unpaid orders to bill ─────────────────────────────────
  Widget _buildNothingDue(AppLocalizations l) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.gap24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(SolarIconsOutline.checkSquare,
                size: 48, color: AppColors.successColor),
            const SizedBox(height: AppDimens.gap12),
            Text(
              l.invoiceNothingDue,
              textAlign: TextAlign.center,
              style: AppTheme.subtitleStyle
                  .copyWith(fontSize: 14, color: AppColors.subtitleColor),
            ),
          ],
        ),
      ),
    );
  }

  // ── Blue header with logo ─────────────────────────────────────────────────

  Widget _buildHeader(
    ClientProvider provider,
    ShopBrandingProvider branding,
    DateFormat fmt,
    AppLocalizations l,
  ) {
    final invoiceNumber = provider.items.isNotEmpty
        ? provider.items.first['invoiceNumber'] as String
        : '#INV000';

    // Try to get shop name from branding; fall back to a hardcoded label.
    // Add a `shopName` getter to ShopBrandingProvider if you want a dynamic name.
    final String shopName = _getShopName(branding);
    final String shopInitial =
        shopName.trim().isNotEmpty ? shopName.trim()[0].toUpperCase() : 'S';

    return Container(
      color: _greenish,
      padding: const EdgeInsets.fromLTRB(
          AppDimens.gap16, AppDimens.gap16, AppDimens.gap16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo + shop name
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildLogoWidget(branding, shopInitial),
              const SizedBox(width: AppDimens.gap12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shopName,
                      style: AppTheme.headingStyle.copyWith(
                        fontSize: 15,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _getTagline(),
                      style: AppTheme.subtitleStyle.copyWith(
                        fontSize: 11,
                        color: _white75,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.gap12),
          Divider(height: 1, color: _whiteDivider),
          const SizedBox(height: AppDimens.gap10),
          // Invoice number + date
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Invoice No.',
                    style: AppTheme.subtitleStyle
                        .copyWith(fontSize: 11, color: _white70),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    invoiceNumber,
                    style: AppTheme.headingStyle
                        .copyWith(fontSize: 15, color: Colors.white),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _HeaderMetaRow(
                    label: 'Date',
                    value: fmt.format(DateTime.now()),
                    labelColor: _white70,
                  ),
                  const SizedBox(height: 4),
                  _HeaderMetaRow(
                    label: 'Due',
                    value: _getDueText(provider, fmt, l),
                    labelColor: _white70,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Shop name = the name the owner entered at signup (from their user profile).
  String _getShopName(ShopBrandingProvider branding) {
    final name =
        Provider.of<AuthProvider>(context, listen: false).currentUser?.shopName;
    return (name != null && name.trim().isNotEmpty) ? name.trim() : 'My Shop';
  }

  /// Owner-editable tagline (Profile → Shop Tagline). Falls back to a default.
  String _getTagline() {
    final tagline =
        Provider.of<AuthProvider>(context, listen: false).currentUser?.shopTagline;
    return (tagline != null && tagline.trim().isNotEmpty)
        ? tagline.trim()
        : 'Professional Stitching Services';
  }

  /// Representative due date for the invoice header: the latest delivery date
  /// among the orders on this invoice (dd-MM-yyyy in storage). Falls back to the
  /// generic "on receipt" label when no valid date is present.
  String _getDueText(ClientProvider provider, DateFormat fmt, AppLocalizations l) {
    DateTime? latest;
    for (final item in provider.items) {
      final d = _tryParseDueDate((item['dueDate'] ?? '').toString());
      if (d != null && (latest == null || d.isAfter(latest))) latest = d;
    }
    return latest != null ? fmt.format(latest) : l.dueOnReceipt;
  }

  DateTime? _tryParseDueDate(String raw) {
    if (raw.trim().isEmpty) return null;
    try {
      return DateFormat('dd-MM-yyyy').parseStrict(raw.trim());
    } catch (_) {
      try {
        return DateTime.parse(raw.trim());
      } catch (_) {
        return null;
      }
    }
  }

  Widget _buildLogoWidget(ShopBrandingProvider branding, String initial) {
    if (branding.hasLogo && branding.logoFile != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          branding.logoFile!,
          width: 44,
          height: 44,
          fit: BoxFit.contain,
        ),
      );
    }
    // Fallback – initials only, no border/background
    return SizedBox(
      width: 44,
      height: 44,
      child: Center(
        child: Text(
          initial,
          style: AppTheme.headingStyle.copyWith(
            fontSize: 22,
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
  // ── Bill to + Balance due ─────────────────────────────────────────────────

  Widget _buildBillRow(ClientProvider provider, AppLocalizations l) {
    final client = provider.client;
    final double balanceDue = provider.items.fold(
      0.0,
      (sum, item) => sum + (item['remaningAmount']['value'] as num).toDouble(),
    );
    final bool hasDue = balanceDue > 0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(AppDimens.gap12),
            decoration: BoxDecoration(
              color: AppColors.cardColor,
              borderRadius: BorderRadius.circular(AppDimens.radiusInput),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.billTo,
                  style: AppTheme.subtitleStyle.copyWith(
                    fontSize: 10,
                    color: AppColors.subtitleColor,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  client?.name ?? 'N/A',
                  style: AppTheme.headingStyle
                      .copyWith(fontSize: 13, color: AppColors.textColor),
                ),
                if ((client?.phone ?? '').isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(client!.phone,
                      style: AppTheme.subtitleStyle.copyWith(
                          fontSize: 11, color: AppColors.subtitleColor)),
                ],
                if ((client?.address ?? '').isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(client!.address,
                      style: AppTheme.subtitleStyle.copyWith(
                          fontSize: 11, color: AppColors.subtitleColor)),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(width: AppDimens.gap10),
        Container(
          padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.gap12, vertical: AppDimens.gap10),
          decoration: BoxDecoration(
            color: hasDue ? _orangeFill : _greenFill,
            borderRadius: BorderRadius.circular(AppDimens.radiusInput),
            border: Border.all(
              color: hasDue ? _orangeBorder : _greenBorder,
              width: 0.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                l.balanceDue,
                style: AppTheme.subtitleStyle.copyWith(
                  fontSize: 10,
                  color: hasDue ? _orangeText : _greenText,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Rs. ${balanceDue.toStringAsFixed(0)}',
                style: AppTheme.headingStyle.copyWith(
                  fontSize: 18,
                  color: hasDue ? _orangeText : _greenText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Order items table ─────────────────────────────────────────────────────

  Widget _buildOrderTable(ClientProvider provider, AppLocalizations l) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.cardColor, width: 0.5),
        borderRadius: BorderRadius.circular(AppDimens.radiusInput),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            color: _greenish,
            padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.gap10, vertical: 7),
            child: Row(
              children: [
                Expanded(
                    flex: 36, child: _THeader(l.invDescription, right: false)),
                Expanded(flex: 22, child: _THeader(l.invTotalPrice)),
                Expanded(flex: 21, child: _THeader(l.invAdvPaid)),
                Expanded(flex: 21, child: _THeader(l.invRemAmt)),
              ],
            ),
          ),
          ...provider.items.asMap().entries.map((entry) {
            final i = entry.key;
            final item = entry.value;
            final remVal = (item['remaningAmount']['value'] as num).toDouble();

            return Container(
              color: i.isEven ? Colors.white : AppColors.cardColor,
              padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.gap10, vertical: 9),
              child: Row(
                children: [
                  Expanded(
                    flex: 36,
                    child: Text(
                      item['desc']['value'].toString(),
                      style: AppTheme.subtitleStyle
                          .copyWith(fontSize: 12, color: AppColors.textColor),
                    ),
                  ),
                  Expanded(
                    flex: 22,
                    child: Text(
                      'Rs. ${item['totalPrice']['value']}',
                      textAlign: TextAlign.right,
                      style: AppTheme.subtitleStyle.copyWith(
                          fontSize: 12,
                          color: AppColors.textColor,
                          fontWeight: FontWeight.w500),
                    ),
                  ),
                  Expanded(
                    flex: 21,
                    child: Text(
                      'Rs. ${item['advancedPaid']['value']}',
                      textAlign: TextAlign.right,
                      style: AppTheme.subtitleStyle.copyWith(
                          fontSize: 12,
                          color: _green,
                          fontWeight: FontWeight.w500),
                    ),
                  ),
                  Expanded(
                    flex: 21,
                    child: Text(
                      'Rs. ${item['remaningAmount']['value']}',
                      textAlign: TextAlign.right,
                      style: AppTheme.subtitleStyle.copyWith(
                        fontSize: 12,
                        color:
                            remVal > 0 ? _orangeText : AppColors.subtitleColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // ── Summary card ──────────────────────────────────────────────────────────

  Widget _buildSummaryCard(ClientProvider provider, AppLocalizations l) {
    final double total = provider.items.fold(
        0, (sum, i) => sum + (i['totalPrice']['value'] as num).toDouble());
    final double advance = provider.items.fold(
        0, (sum, i) => sum + (i['advancedPaid']['value'] as num).toDouble());
    final double balanceDue = provider.items.fold(
        0, (sum, i) => sum + (i['remaningAmount']['value'] as num).toDouble());

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardColor,
        borderRadius: BorderRadius.circular(AppDimens.radiusInput),
      ),
      padding: const EdgeInsets.all(AppDimens.gap12),
      child: Column(
        children: [
          _SumRow(
            label: l.subtotal,
            value: 'Rs. ${total.toStringAsFixed(0)}',
          ),
          const SizedBox(height: 4),
          _SumRow(
            label: l.invAdvPaid,
            value: 'Rs. ${advance.toStringAsFixed(0)}',
            valueColor: _green,
          ),
          const SizedBox(height: AppDimens.gap8),
          Container(
            decoration: BoxDecoration(
              color: balanceDue > 0 ? _greenish : _green,
              borderRadius: BorderRadius.circular(AppDimens.radiusInput),
            ),
            padding: const EdgeInsets.symmetric(
                horizontal: 14, vertical: AppDimens.gap10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l.balanceDue,
                    style: AppTheme.headingStyle
                        .copyWith(fontSize: 13, color: Colors.white)),
                Text(
                  'Rs. ${balanceDue.toStringAsFixed(0)}',
                  style: AppTheme.headingStyle
                      .copyWith(fontSize: 16, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Footer ────────────────────────────────────────────────────────────────

  Widget _buildFooter(ClientProvider provider, AppLocalizations l) {
    final double balanceDue = provider.items.fold(
      0.0,
      (sum, item) => sum + (item['remaningAmount']['value'] as num).toDouble(),
    );
    final bool paid = balanceDue == 0;

    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.cardColor, width: 0.5)),
      ),
      padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.gap16, vertical: AppDimens.gap10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Thank you for your business!',
            style: AppTheme.subtitleStyle
                .copyWith(fontSize: 10, color: AppColors.subtitleColor),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.gap10, vertical: 3),
            decoration: BoxDecoration(
              color: paid ? _greenFill : _orangeFill,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: paid ? _greenBorder : _orangeBorder,
                width: 0.5,
              ),
            ),
            child: Text(
              paid ? 'Paid' : 'Partially Paid',
              style: AppTheme.subtitleStyle.copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: paid ? _greenText : _orangeText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Action buttons ────────────────────────────────────────────────────────

  Widget _buildActionButtons(
    ClientProvider provider,
    ShopBrandingProvider branding,
    AppLocalizations l,
  ) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.whatsappGreen,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimens.radiusCard),
              ),
            ),
            icon: const Icon(SolarIconsOutline.chatRound,
                color: Colors.white,
                size: 20),
            label: Text(l.shareOnWhatsApp, style: AppTheme.buttonTextStyle),
            onPressed: _isOpeningWhatsApp
                ? null
                : () async {
                    setState(() => _isOpeningWhatsApp = true);
                    try {
                      // Now prepares the invoice PDF and opens the share sheet
                      // with the document attached (WhatsApp = one tap).
                      await provider.shareInvoiceOnWhatsApp(
                          widget.clientId,
                          provider.client?.phone ?? '',
                          context);
                    } finally {
                      if (mounted) setState(() => _isOpeningWhatsApp = false);
                    }
                  },
          ),
        ),
        const SizedBox(height: AppDimens.gap12),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: _greenish,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimens.radiusCard),
              ),
            ),
            icon: const Icon(SolarIconsOutline.share,
                color: Colors.white,
                size: 20),
            label: Text(l.shareInvoice, style: AppTheme.buttonTextStyle),
            onPressed: _isSharingInvoice
                ? null
                : () async {
                    setState(() => _isSharingInvoice = true);
                    try {
                      final double subtotal = provider.items.fold(
                        0,
                        (sum, item) =>
                            sum +
                            (item['totalPrice']['value'] as num).toDouble(),
                      );
                      await provider.createAndSendInvoice(
                        clientId: widget.clientId,
                        items: provider.items,
                        subtotal: subtotal,
                        tax: 0,
                        logoFile: branding.logoFile,
                      );
                    } finally {
                      if (mounted) setState(() => _isSharingInvoice = false);
                    }
                  },
          ),
        ),
      ],
    );
  }
}

// ── Reusable small widgets ────────────────────────────────────────────────────

class _HeaderMetaRow extends StatelessWidget {
  final String label;
  final String value;
  final Color labelColor;

  const _HeaderMetaRow({
    required this.label,
    required this.value,
    required this.labelColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label ',
          style:
              AppTheme.subtitleStyle.copyWith(fontSize: 11, color: labelColor),
        ),
        Text(
          value,
          style: AppTheme.subtitleStyle.copyWith(
              fontSize: 11, color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _THeader extends StatelessWidget {
  final String text;
  final bool right;
  const _THeader(this.text, {this.right = true});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: right ? TextAlign.right : TextAlign.left,
      style: AppTheme.headingStyle.copyWith(
        fontSize: 10,
        color: Colors.white,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.4,
      ),
    );
  }
}

class _SumRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  const _SumRow({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: AppTheme.subtitleStyle
                .copyWith(fontSize: 12, color: AppColors.subtitleColor)),
        Text(value,
            style: AppTheme.subtitleStyle.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: valueColor ?? AppColors.textColor,
            )),
      ],
    );
  }
}
