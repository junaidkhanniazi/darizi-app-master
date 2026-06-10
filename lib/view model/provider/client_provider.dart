import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tailor_managment_system/core/constant/approutes/approutes.dart';
import 'package:tailor_managment_system/core/constant/plan_limits.dart';
import 'package:tailor_managment_system/model/client_model.dart';
import 'package:tailor_managment_system/model/invoice_model.dart';
import 'package:tailor_managment_system/model/order_model.dart';
import 'package:tailor_managment_system/view model/provider/auth_provider.dart';
import 'package:uuid/uuid.dart';

class ClientProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;

  final uuid = const Uuid();

  // Resolved lazily so the provider never crashes if it is read before a user
  // is logged in (the constructor previously did currentUser!.uid).
  String get userId => _auth.currentUser?.uid ?? '';

  ClientModel? _client;
  bool _isLoading = false;
  List<ClientModel> _clientList = [];

  ClientModel? get client => _client;
  bool get isLoading => _isLoading;
  List<ClientModel> get clientList => _clientList;

  /// ==============================
  /// SET TEMP CLIENT
  /// ==============================

  void setTempClient({
    required String name,
    required String phone,
    required String address,
    required String gender,
  }) {
    _client = ClientModel(
      id: "",
      name: name,
      phone: phone,
      address: address,
      userId: userId,
    );

    notifyListeners();
  }

  /// ==============================
  /// FETCH ALL CLIENTS
  /// ==============================

  Future<void> fetchClients() async {
    _isLoading = true;
    notifyListeners();

    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        _clientList = [];
        _isLoading = false;
        notifyListeners();
        return;
      }
      final String uid = currentUser.uid;

      QuerySnapshot snapshot = await _firestore
          .collection('clients')
          .where('userId', isEqualTo: uid)
          .get();

      if (snapshot.docs.isNotEmpty) {
        _clientList = snapshot.docs.map((doc) {
          return ClientModel.fromMap(
            doc.data() as Map<String, dynamic>,
          );
        }).toList();

        showToast("Clients fetched successfully!", isSuccess: true);
      } else {
        _clientList = [];
        showToast("No clients found!", isSuccess: false);
      }
    } catch (e) {
      _clientList = [];
      showToast("Error fetching clients: $e", isSuccess: false);
    }

    _isLoading = false;
    notifyListeners();
  }

  /// ==============================
  /// FETCH ORDERS BY CLIENT
  /// ==============================

  Future<List<OrderModel>> fetchOrdersByClientId(String clientId) async {
    List<OrderModel> orders = [];

    try {
      QuerySnapshot snapshot = await _firestore
          .collection('clients')
          .doc(clientId)
          .collection('orders')
          .get();

      if (snapshot.docs.isNotEmpty) {
        orders = snapshot.docs.map((doc) {
          return OrderModel.fromMap(
            doc.data() as Map<String, dynamic>,
            doc.id,
          );
        }).toList();
      }
    } catch (e) {
      showToast("Error fetching orders: $e", isSuccess: false);
    }

    return orders;
  }

  /// ==============================
  /// ADD MEASUREMENT
  /// ==============================

  Future<String?> addMeasurement({
    required String clientId,
    required String gender,
    required String clothingType,
    required Map<String, double> measurements,
  }) async {
    try {
      DocumentReference measurementRef = await _firestore
          .collection('clients')
          .doc(clientId)
          .collection('measurements')
          .add({
        "gender": gender,
        "clothingType": clothingType,
        "measurements": measurements,
        "createdAt": FieldValue.serverTimestamp(),
      });

      showToast("Measurement saved successfully!", isSuccess: true);

      return measurementRef.id;
    } catch (e) {
      showToast("Error saving measurement: $e", isSuccess: false);
      return null;
    }
  }

  /// ==============================
  /// CREATE ORDER
  /// ==============================

  Future<void> createOrder({
    required String clientId,
    required String measurementId,
    required bool isUrgent,
    required bool measurementGiven,
    required String armLengthType,
    required double totalAmount,
    required double advancedAmount,
    required double dueAmount,
    required String deliveryDate,
    required String specialInstructions,
    required String shopName,
    required String clothingType,
  }) async {
    try {
      int nextOrderNumber = await _getNextOrderNumber(shopName, clientId);

      String formattedOrderNumber =
          "$shopName#${nextOrderNumber.toString().padLeft(6, '0')}";

      OrderModel order = OrderModel(
        orderId: "",
        clientId: clientId,
        measurementId: measurementId,
        clothingType: clothingType,
        isUrgent: isUrgent,
        measurementGiven: measurementGiven,
        armLengthType: armLengthType,
        totalAmount: totalAmount,
        advancedAmount: advancedAmount,
        dueAmount: dueAmount,
        dueDate: deliveryDate,
        userName: _client!.name,
        phoneNumber: _client!.phone,
        address: _client!.address,
        specialInstruction: specialInstructions,
        orderNumber: formattedOrderNumber,
      );

      DocumentReference orderRef = await _firestore
          .collection('clients')
          .doc(clientId)
          .collection('orders')
          .add(order.toMap());

      order = order.copyWith(orderId: orderRef.id);

      await orderRef.set(order.toMap());

      print("Order created successfully");
    } catch (e) {
      print("Error creating order: $e");
    }
  }

  /// ==============================
  /// INTERNAL ORDER CREATION
  /// ==============================

  Future<void> _addOrderToClientOrders(
      String clientId,
      String measurementId,
      bool isUrgent,
      bool measurementGiven,
      String armLengthType,
      double totalAmount,
      double advancedAmount,
      double dueAmount,
      String deliveryDate,
      String specialInstructions,
      String clothingType,
      String shopName) async {
    try {
      int nextOrderNumber = await _getNextOrderNumber(shopName, clientId);

      String formattedOrderNumber =
          "$shopName#${nextOrderNumber.toString().padLeft(6, '0')}";

      OrderModel order = OrderModel(
        orderId: "",
        clientId: clientId,
        measurementId: measurementId,
        clothingType: clothingType,
        isUrgent: isUrgent,
        measurementGiven: measurementGiven,
        armLengthType: armLengthType,
        totalAmount: totalAmount,
        advancedAmount: advancedAmount,
        dueAmount: dueAmount,
        dueDate: deliveryDate,
        userName: _client!.name,
        phoneNumber: _client!.phone,
        address: _client!.address,
        specialInstruction: specialInstructions,
        orderNumber: formattedOrderNumber,
      );

      DocumentReference newOrderRef = await _firestore
          .collection('clients')
          .doc(clientId)
          .collection('orders')
          .add(order.toMap());

      order = order.copyWith(orderId: newOrderRef.id);

      await newOrderRef.set(order.toMap());
    } catch (e) {
      print("Error adding order: $e");
    }
  }

  /// ==============================
  /// ORDER NUMBER GENERATOR
  /// ==============================

  Future<int> _getNextOrderNumber(String shopName, String clientId) async {
    // Atomically allocate the next order number using a counter on the client
    // document. A transaction guarantees two concurrent order creations can
    // never receive the same number (the old read-max-then-+1 approach raced,
    // and sorting a "#N" string lexicographically was also wrong: "#9" > "#10").
    final clientRef = _firestore.collection('clients').doc(clientId);
    return _firestore.runTransaction<int>((txn) async {
      final snap = await txn.get(clientRef);
      final current = (snap.data()?['orderCounter'] as int?) ?? 0;
      final next = current + 1;
      txn.set(clientRef, {'orderCounter': next}, SetOptions(merge: true));
      return next;
    });
  }

  /// Returns the active plan's customer limit and the shop's current customer
  /// count. `allowed` is true when another customer may still be created.
  Future<({bool allowed, int limit, int count, String planName})>
      _customerLimitStatus(String uid) async {
    String planName = 'Free';
    try {
      final sub = await _firestore
          .collection('user_subscriptions')
          .where('user_id', isEqualTo: uid)
          .where('subscription_status', isEqualTo: 'active')
          .limit(1)
          .get();
      if (sub.docs.isNotEmpty) {
        planName = sub.docs.first.data()['plan_name']?.toString() ?? 'Free';
      }
    } catch (_) {
      // Fall back to the most restrictive (Free) limit on any read error.
    }

    final int limit = customerLimitForPlan(planName);

    int count = 0;
    try {
      final agg = await _firestore
          .collection('clients')
          .where('userId', isEqualTo: uid)
          .count()
          .get();
      count = agg.count ?? 0;
    } catch (_) {
      final snap = await _firestore
          .collection('clients')
          .where('userId', isEqualTo: uid)
          .get();
      count = snap.docs.length;
    }

    return (
      allowed: count < limit,
      limit: limit,
      count: count,
      planName: planName,
    );
  }

  Future<void> _showCustomerLimitDialog(
      BuildContext context, int limit, String planName) async {
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Customer limit reached'),
        content: Text(
          'Your $planName plan allows up to $limit customers. '
          'Upgrade your plan to add more.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Not now'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushNamed(
                context,
                AppRoutes.subscriptionPlans,
                arguments: {'userId': _auth.currentUser?.uid},
              );
            },
            child: const Text('Upgrade'),
          ),
        ],
      ),
    );
  }

  /// ==============================
  /// SAVE CLIENT + MEASUREMENT + ORDER
  /// ==============================

  Future<void> saveClientToFirestore({
    required Map<String, double> measurements,
    required bool isUrgent,
    required bool measurementGiven,
    required String armLengthType,
    required double totalAmount,
    required double advancedAmount,
    required double dueAmount,
    required String deliveryDate,
    required String remindDate,
    required String specialInstructions,
    required BuildContext context,
    required String gender,
    required String clothingType,
  }) async {
    if (_client == null) {
      showToast("Client data is not available.", isSuccess: false);
      return;
    }

    AuthProvider authProvider =
        Provider.of<AuthProvider>(context, listen: false);

    if (authProvider.currentUser == null) {
      showToast("User not logged in.", isSuccess: false);
      return;
    }

    try {
      _isLoading = true;
      notifyListeners();

      String shopName = authProvider.currentUser!.shopName;
      String? uid = authProvider.currentUser!.uid;

      /// ==============================
      /// CHECK IF CLIENT EXISTS
      /// ==============================

      QuerySnapshot clientSnapshot = await _firestore
          .collection('clients')
          .where('userId', isEqualTo: uid)
          .where('phone', isEqualTo: _client!.phone)
          .get();

      String clientId;

      /// ==============================
      /// CLIENT EXISTS
      /// ==============================

      if (clientSnapshot.docs.isNotEmpty) {
        clientId = clientSnapshot.docs.first.id;
      }

      /// ==============================
      /// CREATE NEW CLIENT
      /// ==============================

      else {
        // Enforce the subscription plan's customer limit — only when creating a
        // genuinely NEW customer (existing customers matched above don't count).
        final limitStatus = await _customerLimitStatus(uid!);
        if (!limitStatus.allowed) {
          _isLoading = false;
          notifyListeners();
          await _showCustomerLimitDialog(
              context, limitStatus.limit, limitStatus.planName);
          return;
        }

        DocumentReference newClientRef =
            await _firestore.collection('clients').add({
          ..._client!.toMap(),
          'userId': uid,
        });

        clientId = newClientRef.id;

        _client = _client!.copyWith(
          id: clientId,
        );

        await newClientRef.set({
          ..._client!.toMap(),
          'userId': uid,
        });
      }

      /// ==============================
      /// SAVE MEASUREMENT
      /// ==============================

      String? measurementId = await addMeasurement(
        clientId: clientId,
        gender: gender,
        clothingType: clothingType,
        measurements: measurements,
      );

      if (measurementId == null) {
        showToast("Measurement could not be saved.", isSuccess: false);
        return;
      }

      /// ==============================
      /// CREATE ORDER
      /// ==============================

      await _addOrderToClientOrders(
        clientId,
        measurementId,
        isUrgent,
        measurementGiven,
        armLengthType,
        totalAmount,
        advancedAmount,
        dueAmount,
        deliveryDate,
        specialInstructions,
        shopName,
        clothingType,
      );

      showToast("Client, Measurement & Order saved!", isSuccess: true);

      _client = null;

      _isLoading = false;

      notifyListeners();

      Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
    } catch (e) {
      _isLoading = false;

      notifyListeners();

      showToast("Error saving client: $e", isSuccess: false);
    }
  }

  /// ==============================
  /// FETCH CLIENT BY ID
  /// ==============================

  Future<void> fetchClientById(String clientId) async {
    _isLoading = true;
    notifyListeners();

    try {
      DocumentSnapshot snapshot =
          await _firestore.collection('clients').doc(clientId).get();

      if (snapshot.exists) {
        Map<String, dynamic> data = snapshot.data() as Map<String, dynamic>;

        _client = ClientModel.fromMap(data);

        
      } else {
        _client = null;
        showToast("Client not found!", isSuccess: false);
      }
    } catch (e) {
      showToast("Error fetching client: $e", isSuccess: false);
    }

    _isLoading = false;
    notifyListeners();
  }

  /// ==============================
  /// UPDATE CLIENT
  /// ==============================

  Future<void> updateClient(ClientModel updatedClient) async {
    try {
      DocumentReference clientRef =
          _firestore.collection('clients').doc(updatedClient.id);

      await clientRef.update(updatedClient.toMap());

      _client = updatedClient;

      showToast("Client updated successfully!", isSuccess: true);

      notifyListeners();
    } catch (e) {
      showToast("Error updating client: $e", isSuccess: false);
    }
  }

  /// ==============================
  /// FETCH CLIENTS FOR INVOICE
  /// ==============================

  Future<List<Map<String, String>>> fetchClientsForInvoice(
      String userId) async {
    try {
      final snapshot = await _firestore
          .collection('clients')
          .where('userId', isEqualTo: userId)
          .get();

      if (snapshot.docs.isNotEmpty) {
        List<Map<String, String>> clients = [];

        for (var doc in snapshot.docs) {
          final orderSnapshot = await doc.reference.collection('orders').get();

          if (orderSnapshot.docs.isNotEmpty) {
            final clientData = doc.data();
            for (var orderDoc in orderSnapshot.docs) {
              final od = orderDoc.data();
              // One row per order, enriched with the order's figures so the
              // Invoices screen can filter (by date) and export full data.
              clients.add({
                'name': (clientData['name'] ?? 'Unknown').toString(),
                'phone': (clientData['phone'] ?? '').toString(),
                'clientId': doc.id,
                'dueDate': (od['dueDate'] ?? 'No Date').toString(),
                'clothingType': (od['clothingType'] ?? '').toString(),
                'orderNumber': (od['orderNumber'] ?? '').toString(),
                'total': (od['totalAmount'] ?? 0).toString(),
                'advance': (od['advancedAmount'] ?? 0).toString(),
                'due': (od['dueAmount'] ?? 0).toString(),
                'status': (od['status'] ?? '').toString(),
              });
            }
          }
        }

        return clients;
      }

      return [];
    } catch (e) {
      throw Exception('Failed to fetch clients: $e');
    }
  }

  /// ==============================
  /// FETCH CLIENT ORDERS FOR INVOICE
  /// ==============================

  List<Map<String, dynamic>> items = [];

  Future<void> fetchClientOrderForInvoice(String clientId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final clientSnapshot =
          await _firestore.collection('clients').doc(clientId).get();

      if (!clientSnapshot.exists) {
        print("Client not found");
        return;
      }

      final clientData = clientSnapshot.data()!;

      _client = ClientModel(
        id: clientId,
        name: clientData['name'] ?? '',
        phone: clientData['phone'] ?? '',
        address: clientData['address'] ?? '',
        userId: clientData['userId'] ?? '',
      );

      final orderSnapshot = await _firestore
          .collection('clients')
          .doc(clientId)
          .collection('orders')
          .get();

      String nextInvoiceNumber = await getNextInvoiceNumber();

      List<Map<String, dynamic>> invoiceItems = [];

      for (var orderDoc in orderSnapshot.docs) {
        final orderData = orderDoc.data();

        invoiceItems.add({
          'invoiceNumber': nextInvoiceNumber,
          'orderId': orderDoc.id,
          'desc': {
            'value': orderData['clothingType'] ?? '',
            'isEditing': false,
          },
          'totalPrice': {
            'value': orderData['totalAmount'] ?? 0,
            'isEditing': false,
          },
          'advancedPaid': {
            'value': orderData['advancedAmount'] ?? 0,
            'isEditing': false,
          },
          'remaningAmount': {
            'value': orderData['dueAmount'] ?? 0,
            'isEditing': false,
          },
        });
      }

      items = invoiceItems;
    } catch (e) {
      print("Error fetching invoice orders: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  /// ==============================
  /// NEXT INVOICE NUMBER
  /// ==============================

  Future<String> getNextInvoiceNumber() async {
    // Per-shop invoice numbering, scoped to this user. Computed in memory so we
    // don't need a composite index for where(userId) + orderBy(invoiceNumber).
    final snapshot = await _firestore
        .collection('invoices')
        .where('userId', isEqualTo: userId)
        .get();

    int maxNumber = 0;
    for (final doc in snapshot.docs) {
      final raw = doc['invoiceNumber'];
      if (raw is String) {
        final n = int.tryParse(raw.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
        if (n > maxNumber) maxNumber = n;
      }
    }

    return '#INV${(maxNumber + 1).toString().padLeft(3, '0')}';
  }

  /// ==============================
  /// CREATE & SEND INVOICE
  /// ==============================

  Future<void> createAndSendInvoice({
    required String clientId,
    required List<Map<String, dynamic>> items,
    required double subtotal,
    double tax = 0,
  }) async {
    final invoiceNumber = items.first['invoiceNumber'] as String;
    final orderId = items.first['orderId'];

    final invoice = InvoiceModel(
      invoiceId: uuid.v4(),
      clientId: clientId,
      orderId: orderId,
      invoiceNumber: invoiceNumber,
      invoiceDate: DateTime.now(),
      subtotal: subtotal,
      tax: tax,
      total: subtotal + tax,
      balanceDue: items.fold(
        0,
        (sum, item) =>
            sum + (item['remaningAmount']['value'] as num).toDouble(),
      ),
      items: items,
    );

    await saveInvoiceToDatabase(invoice);

    final clientDoc =
        await _firestore.collection('clients').doc(clientId).get();

    final clientEmail = clientDoc.data()?['email'] ?? '';
    final clientName = clientDoc.data()?['name'] ?? '';

    final pdfFile = await generateInvoicePdf(invoice, clientEmail, clientName);

    Share.shareXFiles(
      [XFile(pdfFile.path)],
      text: 'Invoice: $invoiceNumber',
    );
  }

  /// ==============================
  /// SAVE INVOICE
  /// ==============================

  Future<void> saveInvoiceToDatabase(InvoiceModel invoice) async {
    // Tenant-scope invoices by userId (required by the security rules and
    // prevents cross-shop invoice-number/lookup leakage).
    final existingInvoice = await _firestore
        .collection('invoices')
        .where('userId', isEqualTo: userId)
        .where('orderId', isEqualTo: invoice.orderId)
        .limit(1)
        .get();

    if (existingInvoice.docs.isEmpty) {
      await _firestore
          .collection('invoices')
          .doc(invoice.invoiceId)
          .set({...invoice.toJson(), 'userId': userId});

      showToast("Invoice saved successfully!", isSuccess: true);
    } else {
      showToast("Invoice already exists", isSuccess: false);
    }
  }

  /// ==============================
  /// GENERATE PDF
  /// ==============================

  /// Generates the invoice PDF in memory and shares it via WhatsApp (the OS
  /// share sheet, with WhatsApp prominent). Nothing is written to disk — no
  /// download. WhatsApp does not allow attaching a file to a specific phone
  /// number from a deep link, so the shop owner taps the client in WhatsApp.
  Future<void> shareInvoiceForClient(
      String clientId, BuildContext context) async {
    try {
      // Always load THIS client's invoice line-items (so the list never shares
      // a previously-opened client's invoice).
      await fetchClientOrderForInvoice(clientId);

      if (items.isEmpty) {
        showToast("No invoice to share for this customer.", isSuccess: false);
        return;
      }

      final invoiceNumber = items.first['invoiceNumber'] as String;
      final orderId = items.first['orderId'];
      final double subtotal = items.fold(
        0.0,
        (sum, item) => sum + (item['totalPrice']['value'] as num).toDouble(),
      );

      final invoice = InvoiceModel(
        invoiceId: uuid.v4(),
        clientId: clientId,
        orderId: orderId,
        invoiceNumber: invoiceNumber,
        invoiceDate: DateTime.now(),
        subtotal: subtotal,
        tax: 0,
        total: subtotal,
        balanceDue: items.fold(
          0.0,
          (sum, item) =>
              sum + (item['remaningAmount']['value'] as num).toDouble(),
        ),
        items: items,
      );

      // Keep a record of the invoice (idempotent), then share the bytes.
      await saveInvoiceToDatabase(invoice);

      final bytes = await buildInvoicePdfBytes(invoice);

      await Printing.sharePdf(
        bytes: bytes,
        filename: 'Invoice_$invoiceNumber.pdf',
      );
    } catch (e) {
      showToast("Could not share invoice: $e", isSuccess: false);
    }
  }

  /// Writes the invoice PDF to a file (used by the email flow). For sharing,
  /// prefer [buildInvoicePdfBytes] which keeps it in memory (no download).
  Future<File> generateInvoicePdf(
      InvoiceModel invoice, String clientEmail, String clientName) async {
    final bytes = await buildInvoicePdfBytes(invoice);
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/invoice_${invoice.invoiceNumber}.pdf');
    await file.writeAsBytes(bytes);
    return file;
  }

  /// Builds the invoice PDF entirely in memory (no file written). Locale-aware:
  /// Urdu embeds the Nastaliq font + RTL.
  Future<Uint8List> buildInvoicePdfBytes(InvoiceModel invoice) async {
    final prefs = await SharedPreferences.getInstance();
    final bool isUrdu = prefs.getString('app_locale') == 'ur';

    pw.ThemeData? theme;
    if (isUrdu) {
      final fontData =
          await rootBundle.load('assets/fonts/NotoNastaliqUrdu-Regular.ttf');
      final urduFont = pw.Font.ttf(fontData);
      theme = pw.ThemeData.withFont(base: urduFont, bold: urduFont);
    }

    final labels = isUrdu
        ? {
            'invoice': 'انوائس',
            'subtotal': 'ذیلی میزان',
            'tax': 'ٹیکس',
            'total': 'کل',
          }
        : {
            'invoice': 'Invoice',
            'subtotal': 'Subtotal',
            'tax': 'Tax',
            'total': 'Total',
          };

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        theme: theme,
        build: (context) {
          return pw.Directionality(
            textDirection:
                isUrdu ? pw.TextDirection.rtl : pw.TextDirection.ltr,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  labels['invoice']!,
                  style: pw.TextStyle(
                      fontSize: 24, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 20),
                ...invoice.items.map((item) {
                  return pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(item['desc']['value'].toString()),
                      pw.Text(item['totalPrice']['value'].toString()),
                      pw.Text(item['advancedPaid']['value'].toString()),
                      pw.Text(item['remaningAmount']['value'].toString()),
                    ],
                  );
                }).toList(),
                pw.SizedBox(height: 20),
                _buildSummaryRow(
                  labels['subtotal']!,
                  invoice.subtotal.toStringAsFixed(2),
                ),
                _buildSummaryRow(
                  labels['tax']!,
                  invoice.tax.toStringAsFixed(2),
                ),
                _buildSummaryRow(
                  labels['total']!,
                  invoice.total.toStringAsFixed(2),
                  isBold: true,
                ),
              ],
            ),
          );
        },
      ),
    );

    return pdf.save();
  }

  /// ==============================
  /// PDF SUMMARY ROW
  /// ==============================

  pw.Widget _buildSummaryRow(String title, String value,
      {bool isBold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(
                fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal),
          ),
        ],
      ),
    );
  }

  /// ==============================
  /// TOAST
  /// ==============================

  void showToast(String message, {bool isSuccess = false}) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor:
          isSuccess ? const Color(0xFF4CAF50) : const Color(0xFFD32F2F),
      textColor: Colors.white,
      fontSize: 16,
    );
  }

  Future<ClientModel?> fetchClientForPrefill(String clientId) async {
    try {
      DocumentSnapshot snapshot =
          await _firestore.collection('clients').doc(clientId).get();

      if (snapshot.exists && snapshot.data() != null) {
        Map<String, dynamic> data = snapshot.data() as Map<String, dynamic>;

        return ClientModel.fromMap(data);
      } else {
        showToast("Client not found!", isSuccess: false);
        return null;
      }
    } catch (e) {
      showToast("Error fetching client: $e", isSuccess: false);
      return null;
    }
  }

  /// ==============================
  /// FETCH MEASUREMENTS
  /// ==============================

  Future<List<Map<String, dynamic>>> fetchMeasurements(String clientId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('clients')
          .doc(clientId)
          .collection('measurements')
          .orderBy("createdAt", descending: true)
          .get();

      return snapshot.docs.map((doc) {
        return {"id": doc.id, ...doc.data() as Map<String, dynamic>};
      }).toList();
    } catch (e) {
      showToast("Error fetching measurements: $e", isSuccess: false);
      return [];
    }
  }

  /// ==============================
  /// UPDATE MEASUREMENT
  /// ==============================

  Future<void> updateMeasurement({
    required String clientId,
    required String measurementId,
    required String clothingType,
    required Map<String, double> measurements,
  }) async {
    try {
      await _firestore
          .collection('clients')
          .doc(clientId)
          .collection('measurements')
          .doc(measurementId)
          .update({
        "clothingType": clothingType,
        "measurements": measurements,
      });

      showToast("Measurement updated successfully!", isSuccess: true);
    } catch (e) {
      showToast("Error updating measurement: $e", isSuccess: false);
    }
  }

  /// ==============================
  /// DELETE MEASUREMENT
  /// ==============================

  Future<void> deleteMeasurement({
    required String clientId,
    required String measurementId,
  }) async {
    try {
      await _firestore
          .collection('clients')
          .doc(clientId)
          .collection('measurements')
          .doc(measurementId)
          .delete();

      showToast("Measurement deleted!", isSuccess: true);
    } catch (e) {
      showToast("Error deleting measurement: $e", isSuccess: false);
    }
  }
}
