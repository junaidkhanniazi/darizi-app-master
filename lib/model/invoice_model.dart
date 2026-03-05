class InvoiceModel {
  final String invoiceId;
  final String clientId;
  final String orderId; // ✅ Newly added field
  final String invoiceNumber;
  final DateTime invoiceDate;
  final double subtotal;
  final double tax;
  final double total;
  final double balanceDue;
  final List<Map<String, dynamic>> items;

  InvoiceModel({
    required this.invoiceId,
    required this.clientId,
    required this.orderId, // ✅ Add here
    required this.invoiceNumber,
    required this.invoiceDate,
    required this.subtotal,
    required this.tax,
    required this.total,
    required this.balanceDue,
    required this.items,
  });

  Map<String, dynamic> toJson() {
    return {
      'invoiceId': invoiceId,
      'clientId': clientId,
      'orderId': orderId, // ✅ Save separately here
      'invoiceNumber': invoiceNumber,
      'invoiceDate': invoiceDate.toIso8601String(),
      'subtotal': subtotal,
      'tax': tax,
      'total': total,
      'balanceDue': balanceDue,
      'items': items,
    };
  }
}
