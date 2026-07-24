import 'dart:async';
import 'dart:convert';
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
import 'package:tailor_managment_system/core/constant/app_branding.dart';
import 'package:tailor_managment_system/core/services/whatsapp_share.dart';
import 'package:tailor_managment_system/core/utils/app_error.dart';
import 'package:tailor_managment_system/view%20model/provider/order_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:tailor_managment_system/core/constant/plan_limits.dart';
import 'package:tailor_managment_system/model/client_model.dart';
import 'package:tailor_managment_system/model/invoice_model.dart';
import 'package:tailor_managment_system/model/order_model.dart';
import 'package:tailor_managment_system/view%20model/provider/auth_provider.dart';
import 'package:tailor_managment_system/view%20model/provider/shop_branding_provider.dart';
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
      showToast(friendlyError(e, fallback: "Could not load customers. Please try again."),
          isSuccess: false);
    }

    _isLoading = false;
    notifyListeners();
  }

  /// ==============================
  /// LIVE CLIENTS BINDING
  /// ==============================

  StreamSubscription? _clientsSub;
  bool _clientsBound = false;
  String? _boundClientsUid;

  /// Start (or re-start after a user switch) the live `clients` stream so the
  /// customer list updates the instant a customer is created/edited/deleted —
  /// no refetch, no restart. Idempotent; call from initState.
  void bindClients() {
    final uid = _auth.currentUser?.uid;
    if (_clientsBound && _boundClientsUid == uid) return;
    _clientsSub?.cancel();
    _clientsBound = true;
    _boundClientsUid = uid;

    if (uid == null) {
      _clientList = [];
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();
    _clientsSub = _firestore
        .collection('clients')
        .where('userId', isEqualTo: uid)
        .snapshots()
        .listen(
      (snapshot) {
        _clientList = snapshot.docs
            .map((doc) => ClientModel.fromMap(doc.data()))
            .toList();
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Pull-to-refresh affordance for the customer list (stream stays live).
  Future<void> refreshClients() async {
    if (_clientsBound) {
      bindClients();
    } else {
      await fetchClients();
    }
  }

  @override
  void dispose() {
    _clientsSub?.cancel();
    super.dispose();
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
      showToast(friendlyError(e, fallback: "Could not load orders. Please try again."),
          isSuccess: false);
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
      showToast(friendlyError(e, fallback: "Could not save measurement. Please try again."),
          isSuccess: false);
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
        clothingType,
        shopName,
      );

      showToast("Client, Measurement & Order saved!", isSuccess: true);

      _client = null;

      _isLoading = false;

      notifyListeners();

      // Force the orders to resync BEFORE navigating so the new order is already
      // in the list when the dashboard builds (no app restart needed), even if
      // the live stream had gone stale.
      await Provider.of<OrderProvider>(context, listen: false).refresh();

      Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
    } catch (e) {
      _isLoading = false;

      notifyListeners();

      showToast(friendlyError(e, fallback: "Could not save customer. Please try again."),
          isSuccess: false);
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
      showToast(friendlyError(e, fallback: "Could not load customer. Please try again."),
          isSuccess: false);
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
      showToast(friendlyError(e, fallback: "Could not update customer. Please try again."),
          isSuccess: false);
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
      throw AppException(friendlyError(e, fallback: "Could not load customers. Please try again."));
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

        // An invoice bills only what is STILL OWED. Skip fully-paid orders
        // (due <= 0) and completed orders (settled on handover), so a paid
        // order never appears as a zero-balance line nor inflates the totals.
        final double due = (orderData['dueAmount'] ?? 0).toDouble();
        final String status = (orderData['status'] ?? '').toString().toLowerCase().trim();
        if (due <= 0 || status == 'completed') continue;

        invoiceItems.add({
          'invoiceNumber': nextInvoiceNumber,
          'orderId': orderDoc.id,
          // Delivery/due date captured when the order was created (dd-MM-yyyy).
          'dueDate': (orderData['dueDate'] ?? '').toString(),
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
    File? logoFile,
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

    final pdfFile = await generateInvoicePdf(
      invoice,
      clientEmail,
      clientName,
      logoFile: logoFile,
    );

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
      return;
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

      // Read the logo once — safe to call even when no logo is set.
      File? logoFile;
      if (context.mounted) {
        logoFile =
            Provider.of<ShopBrandingProvider>(context, listen: false).logoFile;
      }

      final bytes = await buildInvoicePdfBytes(invoice, logoFile: logoFile);

      await Printing.sharePdf(
        bytes: bytes,
        filename: 'Invoice_$invoiceNumber.pdf',
      );
    } catch (e) {
      showToast(friendlyError(e, fallback: "Could not share invoice. Please try again."),
          isSuccess: false);
    }
  }

  /// "Share on WhatsApp" — prepares the invoice PDF and opens the **specific
  /// customer's** WhatsApp chat with the document attached, so the shop owner
  /// only has to tap send.
  ///
  /// How it works (see [WhatsAppShare] / native `app/whatsapp` channel):
  /// * Android: a targeted `ACTION_SEND` intent with the WhatsApp package set
  ///   and the customer's `jid`, so neither the Android app-chooser nor (on
  ///   supported WhatsApp versions) WhatsApp's own contact picker appears.
  /// * iOS: WhatsApp can't attach a file to a specific chat, so it uses the
  ///   share sheet (PDF pre-attached) and surfaces an explanation — never a
  ///   silent fallback.
  Future<void> shareInvoiceOnWhatsApp(
    String clientId,
    String rawPhone,
    BuildContext context,
  ) async {
    try {
      // 1. Validate + normalize the saved number so we can target the chat.
      final normalized = _normalizePhone(rawPhone.trim());
      final hasValidPhone = normalized != null;

      // Only load the invoice items if they aren't already on screen. Re-fetching
      // here toggles `isLoading` and would blank/rebuild the invoice screen.
      if (items.isEmpty) {
        await fetchClientOrderForInvoice(clientId);
      }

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

      await saveInvoiceToDatabase(invoice);

      File? logoFile;
      if (context.mounted) {
        logoFile =
            Provider.of<ShopBrandingProvider>(context, listen: false).logoFile;
      }

      final bytes = await buildInvoicePdfBytes(invoice, logoFile: logoFile);

      // 3. Write the PDF to a temp file so it can be attached to the intent.
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/Invoice_$invoiceNumber.pdf');
      await file.writeAsBytes(bytes);

      final caption = _client?.name != null && _client!.name.isNotEmpty
          ? 'Invoice $invoiceNumber for ${_client!.name}'
          : 'Invoice $invoiceNumber';

      // 4. Open WhatsApp directly for this customer with the PDF attached.
      final result = await WhatsAppShare.sharePdf(
        filePath: file.path,
        normalizedPhone: normalized ?? '',
        caption: caption,
      );

      // 5. Explain whenever we couldn't target the chat directly (invalid number
      //    on Android, or the iOS platform limitation) — never a silent picker.
      if (!hasValidPhone && result.openedDirectChat == false) {
        showToast(
            'No valid phone saved for this customer — opened the share sheet so you can still send the invoice.',
            isSuccess: false);
      } else if (result.message != null) {
        showToast(result.message!, isSuccess: false);
      }
    } catch (e) {
      showToast(
          friendlyError(e, fallback: "Could not share invoice on WhatsApp. Please try again."),
          isSuccess: false);
    }
  }

  /// Writes the invoice PDF to a file (used by the email flow). For sharing,
  /// prefer [buildInvoicePdfBytes] which keeps it in memory (no download).
  Future<File> generateInvoicePdf(
    InvoiceModel invoice,
    String clientEmail,
    String clientName, {
    File? logoFile,
  }) async {
    final bytes = await buildInvoicePdfBytes(invoice, logoFile: logoFile);
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/invoice_${invoice.invoiceNumber}.pdf');
    await file.writeAsBytes(bytes);
    return file;
  }

  /// Builds the invoice PDF entirely in memory (no file written). Locale-aware:
  /// Urdu embeds the Nastaliq font + RTL. Renders the shop logo at the top
  /// when [logoFile] is provided and valid.
  /// Builds the invoice PDF entirely in memory (no file written). Locale-aware:
  /// Urdu embeds the Nastaliq font + RTL. Renders the shop logo at the top
  /// when [logoFile] is provided and valid.
  Future<Uint8List> buildInvoicePdfBytes(
    InvoiceModel invoice, {
    File? logoFile,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final bool isUrdu = prefs.getString('app_locale') == 'ur';

    pw.ThemeData? theme;
    pw.Font? baseFont;
    if (isUrdu) {
      final fontData =
          await rootBundle.load('assets/fonts/NotoNastaliqUrdu-Regular.ttf');
      baseFont = pw.Font.ttf(fontData);
      theme = pw.ThemeData.withFont(base: baseFont, bold: baseFont);
    }

    // ── Inter fonts (latin) ─────────────────────────────────────────────────
    final fontRegular = await PdfGoogleFonts.interRegular();
    final fontMedium = await PdfGoogleFonts.interMedium();
    final fontBold = await PdfGoogleFonts.interBold();

    pw.Font labelFont = isUrdu ? baseFont! : fontMedium;
    pw.Font bodyFont = isUrdu ? baseFont! : fontRegular;
    pw.Font boldFont = isUrdu ? baseFont! : fontBold;

    final lbl = isUrdu
        ? {
            'invoice': 'انوائس',
            'billTo': 'خریدار',
            'description': 'تفصیل',
            'totalPrice': 'کل قیمت',
            'advance': 'پیشگی',
            'balance': 'باقی رقم',
            'subtotal': 'ذیلی میزان',
            'tax': 'ٹیکس',
            'total': 'کل',
            'balanceDue': 'بقایا رقم',
            'date': 'تاریخ',
            'dueOnReceipt': 'وصولی پر ادائیگی',
            'paid': 'ادا شدہ',
            'unpaid': 'غیر ادا شدہ',
            'invoiceNo': 'نمبر',
            'due': 'واجب الادا',
            'thankyou': 'آپ کے کاروبار کا شکریہ',
          }
        : {
            'invoice': 'INVOICE',
            'billTo': 'Bill To',
            'description': 'Description',
            'totalPrice': 'Total',
            'advance': 'Advance',
            'balance': 'Balance',
            'subtotal': 'Subtotal',
            'tax': 'Tax',
            'total': 'Total Amount',
            'balanceDue': 'Balance Due',
            'date': 'Date',
            'dueOnReceipt': 'On Receipt',
            'paid': 'PAID',
            'unpaid': 'BALANCE DUE',
            'invoiceNo': 'Invoice No.',
            'due': 'Due',
            'thankyou': 'Thank you for your business!',
          };

    // ── Logo ────────────────────────────────────────────────────────────────
    pw.ImageProvider? logoImage;
    if (logoFile != null && logoFile.existsSync()) {
      try {
        logoImage = pw.MemoryImage(await logoFile.readAsBytes());
      } catch (_) {}
    }

    // ── Client info ─────────────────────────────────────────────────────────
    String clientName = _client?.name ?? '';
    String clientPhone = _client?.phone ?? '';
    String clientAddress = _client?.address ?? '';
    if (clientName.isEmpty) {
      try {
        final doc =
            await _firestore.collection('clients').doc(invoice.clientId).get();
        clientName = doc.data()?['name'] ?? '';
        clientPhone = doc.data()?['phone'] ?? '';
        clientAddress = doc.data()?['address'] ?? '';
      } catch (_) {}
    }

    // ── Colors (brand primary header; semantic paid/due) ─────────────────────
    // Mirrors AppColors so the printed invoice matches the on-screen brand.
    const teal = PdfColor.fromInt(0xFF1A73E8); // AppColors.primaryColor
    const tealDark = PdfColor.fromInt(0xFF1558B0); // AppColors.primaryDark
    const cardBg = PdfColor.fromInt(0xFFF8F4F4);
    const darkText = PdfColor.fromInt(0xFF1F1F1F);
    const subtleText = PdfColor.fromInt(0xFF6B7280);
    const green = PdfColor.fromInt(0xFF1D9E75); // AppColors.successDark
    const greenLight = PdfColor.fromInt(0xFFE8F5E9); // AppColors.successSurface
    const orange = PdfColor.fromInt(0xFFE65100); // AppColors.warningColor
    const orangeLight = PdfColor.fromInt(0xFFFFF3E0); // AppColors.warningSurface
    const borderColor = PdfColor.fromInt(0xFFE5E7EB); // AppColors.border
    const white = PdfColors.white;

    final invoiceDate = invoice.invoiceDate;
    final dateStr = '${invoiceDate.day.toString().padLeft(2, '0')} '
        '${_monthAbbr(invoiceDate.month)} '
        '${invoiceDate.year}';

    final isPaid = invoice.balanceDue <= 0;
    final balanceColor = isPaid ? green : orange;
    final balanceBg = isPaid ? greenLight : orangeLight;

    // ── Shop name + tagline (from the cached signed-in user) ─────────────────
    // AuthProvider persists the user (incl. shopName / shopTagline) under
    // 'currentUser', updated on login and profile edits — so the invoice always
    // reflects what the owner entered/edited, with no restart.
    String shopName = 'My Shop';
    String shopTagline = 'Professional Stitching Services';
    final cachedUser = prefs.getString('currentUser');
    if (cachedUser != null) {
      try {
        final m = jsonDecode(cachedUser) as Map<String, dynamic>;
        final sn = (m['shopName'] ?? '').toString().trim();
        if (sn.isNotEmpty) shopName = sn;
        final tg = (m['shopTagline'] ?? '').toString().trim();
        if (tg.isNotEmpty) shopTagline = tg;
      } catch (_) {/* fall back to defaults */}
    }
    final shopInitial =
        shopName.trim().isNotEmpty ? shopName.trim()[0].toUpperCase() : 'S';

    // Representative due date = latest delivery date among the invoice's orders.
    DateTime? latestDue;
    for (final item in invoice.items) {
      final parts = (item['dueDate'] ?? '').toString().trim().split('-');
      if (parts.length != 3) continue;
      final d = int.tryParse(parts[0]);
      final mo = int.tryParse(parts[1]);
      final y = int.tryParse(parts[2]);
      if (d == null || mo == null || y == null) continue;
      final parsed = DateTime(y, mo, d);
      if (latestDue == null || parsed.isAfter(latestDue)) latestDue = parsed;
    }
    final dueStr = latestDue != null
        ? '${latestDue.day.toString().padLeft(2, '0')} '
            '${_monthAbbr(latestDue.month)} ${latestDue.year}'
        : lbl['dueOnReceipt']!;

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        theme: theme,
        build: (ctx) {
          return pw.Directionality(
            textDirection: isUrdu ? pw.TextDirection.rtl : pw.TextDirection.ltr,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                // ── HEADER ───────────────────────────────────────────────────
                pw.Container(
                  color: teal,
                  padding: const pw.EdgeInsets.fromLTRB(28, 22, 28, 18),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      // Logo row
                      pw.Row(
                        crossAxisAlignment: pw.CrossAxisAlignment.center,
                        children: [
                          // Logo or initial box
                          pw.Container(
                            width: 48,
                            height: 48,
                            decoration: pw.BoxDecoration(
                              color: white,
                              borderRadius: pw.BorderRadius.circular(6),
                            ),
                            child: logoImage != null
                                ? pw.Padding(
                                    padding: const pw.EdgeInsets.all(4),
                                    child: pw.Image(logoImage,
                                        fit: pw.BoxFit.contain),
                                  )
                                : pw.Center(
                                    child: pw.Text(
                                      shopInitial,
                                      style: pw.TextStyle(
                                        font: boldFont,
                                        fontSize: 20,
                                        color: teal,
                                      ),
                                    ),
                                  ),
                          ),
                          pw.SizedBox(width: 12),
                          pw.Expanded(
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Text(
                                  shopName,
                                  style: pw.TextStyle(
                                    font: boldFont,
                                    fontSize: 16,
                                    color: white,
                                  ),
                                ),
                                pw.SizedBox(height: 2),
                                pw.Text(
                                  shopTagline,
                                  style: pw.TextStyle(
                                    font: bodyFont,
                                    fontSize: 9,
                                    color: PdfColor.fromInt(0xBBFFFFFF),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Invoice title top-right
                          pw.Text(
                            lbl['invoice']!,
                            style: pw.TextStyle(
                              font: boldFont,
                              fontSize: 22,
                              color: PdfColor.fromInt(0xCCFFFFFF),
                              letterSpacing: 2,
                            ),
                          ),
                        ],
                      ),

                      pw.SizedBox(height: 12),
                      pw.Divider(
                          color: PdfColor.fromInt(0x33FFFFFF), thickness: 0.5),
                      pw.SizedBox(height: 10),

                      // Invoice number + dates row
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(
                                lbl['invoiceNo']!,
                                style: pw.TextStyle(
                                  font: bodyFont,
                                  fontSize: 9,
                                  color: PdfColor.fromInt(0xB3FFFFFF),
                                ),
                              ),
                              pw.SizedBox(height: 2),
                              pw.Text(
                                invoice.invoiceNumber,
                                style: pw.TextStyle(
                                  font: boldFont,
                                  fontSize: 15,
                                  color: white,
                                ),
                              ),
                            ],
                          ),
                          pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.end,
                            children: [
                              _pdfHeaderMeta(
                                  lbl['date']!, dateStr, bodyFont, boldFont),
                              pw.SizedBox(height: 3),
                              _pdfHeaderMeta(
                                  lbl['due']!, dueStr, bodyFont, boldFont),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // ── BODY ─────────────────────────────────────────────────────
                pw.Expanded(
                  child: pw.Padding(
                    padding: const pw.EdgeInsets.fromLTRB(28, 20, 28, 0),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                      children: [
                        // Bill To + Balance Due
                        pw.Row(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            // Bill To
                            pw.Expanded(
                              child: pw.Container(
                                padding: const pw.EdgeInsets.all(12),
                                decoration: pw.BoxDecoration(
                                  color: cardBg,
                                  borderRadius: pw.BorderRadius.circular(6),
                                ),
                                child: pw.Column(
                                  crossAxisAlignment:
                                      pw.CrossAxisAlignment.start,
                                  children: [
                                    pw.Text(
                                      lbl['billTo']!.toUpperCase(),
                                      style: pw.TextStyle(
                                        font: labelFont,
                                        fontSize: 8,
                                        color: subtleText,
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                    pw.SizedBox(height: 5),
                                    pw.Text(
                                      clientName.isEmpty ? 'N/A' : clientName,
                                      style: pw.TextStyle(
                                        font: boldFont,
                                        fontSize: 13,
                                        color: darkText,
                                      ),
                                    ),
                                    if (clientPhone.isNotEmpty) ...[
                                      pw.SizedBox(height: 3),
                                      pw.Text(clientPhone,
                                          style: pw.TextStyle(
                                              font: bodyFont,
                                              fontSize: 10,
                                              color: subtleText)),
                                    ],
                                    if (clientAddress.isNotEmpty) ...[
                                      pw.SizedBox(height: 2),
                                      pw.Text(clientAddress,
                                          style: pw.TextStyle(
                                              font: bodyFont,
                                              fontSize: 10,
                                              color: subtleText)),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                            pw.SizedBox(width: 12),

                            // Balance Due badge
                            pw.Container(
                              padding: const pw.EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12),
                              decoration: pw.BoxDecoration(
                                color: balanceBg,
                                borderRadius: pw.BorderRadius.circular(6),
                                border: pw.Border.all(
                                  color: isPaid
                                      ? PdfColor.fromInt(0xFF81C784)
                                      : PdfColor.fromInt(0xFFFFB74D),
                                  width: 0.5,
                                ),
                              ),
                              child: pw.Column(
                                crossAxisAlignment: pw.CrossAxisAlignment.end,
                                children: [
                                  pw.Text(
                                    lbl['balanceDue']!.toUpperCase(),
                                    style: pw.TextStyle(
                                      font: labelFont,
                                      fontSize: 8,
                                      color: balanceColor,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  pw.SizedBox(height: 4),
                                  pw.Text(
                                    'Rs. ${invoice.balanceDue.toStringAsFixed(0)}',
                                    style: pw.TextStyle(
                                      font: boldFont,
                                      fontSize: 18,
                                      color: balanceColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        pw.SizedBox(height: 16),

                        // ── ORDER TABLE ──────────────────────────────────────
                        pw.ClipRRect(
                          horizontalRadius: 6,
                          verticalRadius: 6,
                          child: pw.Table(
                            columnWidths: const {
                              0: pw.FlexColumnWidth(3.6),
                              1: pw.FlexColumnWidth(2.2),
                              2: pw.FlexColumnWidth(2.1),
                              3: pw.FlexColumnWidth(2.1),
                            },
                            border: pw.TableBorder.all(
                                color: borderColor, width: 0.5),
                            children: [
                              // Header
                              pw.TableRow(
                                decoration: pw.BoxDecoration(color: teal),
                                children: [
                                  _thCell(lbl['description']!, boldFont,
                                      left: true),
                                  _thCell(lbl['totalPrice']!, boldFont),
                                  _thCell(lbl['advance']!, boldFont),
                                  _thCell(lbl['balance']!, boldFont),
                                ],
                              ),
                              // Data rows
                              ...invoice.items.asMap().entries.map((entry) {
                                final i = entry.key;
                                final item = entry.value;
                                final remVal =
                                    (item['remaningAmount']['value'] as num)
                                        .toDouble();
                                final rowBg = i.isEven ? white : cardBg;
                                return pw.TableRow(
                                  decoration: pw.BoxDecoration(color: rowBg),
                                  children: [
                                    _tdCell(item['desc']['value'].toString(),
                                        bodyFont,
                                        color: darkText, left: true),
                                    _tdCell(
                                        'Rs. ${item['totalPrice']['value']}',
                                        labelFont,
                                        color: darkText),
                                    _tdCell(
                                        'Rs. ${item['advancedPaid']['value']}',
                                        labelFont,
                                        color: green),
                                    _tdCell(
                                        'Rs. ${item['remaningAmount']['value']}',
                                        boldFont,
                                        color:
                                            remVal > 0 ? orange : subtleText),
                                  ],
                                );
                              }),
                            ],
                          ),
                        ),

                        pw.SizedBox(height: 16),

                        // ── SUMMARY ──────────────────────────────────────────
                        pw.Align(
                          alignment: pw.Alignment.centerRight,
                          child: pw.SizedBox(
                            width: 220,
                            child: pw.Column(
                              children: [
                                _sumRow(
                                    lbl['subtotal']!,
                                    'Rs. ${invoice.subtotal.toStringAsFixed(0)}',
                                    bodyFont,
                                    labelFont,
                                    valueColor: darkText),
                                pw.SizedBox(height: 4),
                                _sumRow(
                                    lbl['advance']!,
                                    'Rs. ${(invoice.subtotal - invoice.balanceDue).clamp(0, double.infinity).toStringAsFixed(0)}',
                                    bodyFont,
                                    labelFont,
                                    valueColor: green),
                                pw.SizedBox(height: 8),
                                // Balance pill
                                pw.Container(
                                  decoration: pw.BoxDecoration(
                                    color: isPaid ? green : teal,
                                    borderRadius: pw.BorderRadius.circular(6),
                                  ),
                                  padding: const pw.EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 9),
                                  child: pw.Row(
                                    mainAxisAlignment:
                                        pw.MainAxisAlignment.spaceBetween,
                                    children: [
                                      pw.Text(
                                        lbl['balanceDue']!,
                                        style: pw.TextStyle(
                                          font: labelFont,
                                          fontSize: 11,
                                          color: white,
                                        ),
                                      ),
                                      pw.Text(
                                        'Rs. ${invoice.balanceDue.toStringAsFixed(0)}',
                                        style: pw.TextStyle(
                                          font: boldFont,
                                          fontSize: 13,
                                          color: white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        pw.Spacer(),
                      ],
                    ),
                  ),
                ),

                // ── FOOTER ───────────────────────────────────────────────────
                pw.Container(
                  decoration: pw.BoxDecoration(
                    color: cardBg,
                    border:
                        pw.Border(top: pw.BorderSide(color: teal, width: 3)),
                  ),
                  padding: const pw.EdgeInsets.symmetric(
                      horizontal: 28, vertical: 14),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      // Thank-you line
                      pw.Text(
                        lbl['thankyou']!,
                        style: pw.TextStyle(
                          font: labelFont,
                          fontSize: 10,
                          color: subtleText,
                        ),
                      ),
                      pw.SizedBox(height: 6),
                      pw.Divider(color: borderColor, thickness: 0.5),
                      pw.SizedBox(height: 6),
                      // Branding row
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          // Tagline
                          pw.Text(
                            AppBranding.tagline,
                            style: pw.TextStyle(
                              font: boldFont,
                              fontSize: 9,
                              color: teal,
                            ),
                          ),
                          // Website · email
                          pw.Row(
                            children: [
                              pw.Text(
                                AppBranding.website,
                                style: pw.TextStyle(
                                  font: bodyFont,
                                  fontSize: 9,
                                  color: tealDark,
                                ),
                              ),
                              pw.Text(
                                '  ·  ',
                                style: pw.TextStyle(
                                  font: bodyFont,
                                  fontSize: 9,
                                  color: subtleText,
                                ),
                              ),
                              pw.Text(
                                AppBranding.email,
                                style: pw.TextStyle(
                                  font: bodyFont,
                                  fontSize: 9,
                                  color: subtleText,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    return pdf.save();
  }

  // ── PDF helper widgets ──────────────────────────────────────────────────────

  static pw.Widget _pdfHeaderMeta(
      String label, String value, pw.Font bodyFont, pw.Font boldFont) {
    return pw.Row(
      mainAxisSize: pw.MainAxisSize.min,
      children: [
        pw.Text('$label  ',
            style: pw.TextStyle(
                font: bodyFont,
                fontSize: 9,
                color: PdfColor.fromInt(0xB3FFFFFF))),
        pw.Text(value,
            style: pw.TextStyle(
                font: boldFont, fontSize: 9, color: PdfColors.white)),
      ],
    );
  }

  static pw.Widget _thCell(String text, pw.Font font, {bool left = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      child: pw.Text(
        text,
        textAlign: left ? pw.TextAlign.left : pw.TextAlign.right,
        style: pw.TextStyle(
          font: font,
          fontSize: 9,
          color: PdfColors.white,
          letterSpacing: 0.4,
        ),
      ),
    );
  }

  static pw.Widget _tdCell(String text, pw.Font font,
      {required PdfColor color, bool left = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: pw.Text(
        text,
        textAlign: left ? pw.TextAlign.left : pw.TextAlign.right,
        style: pw.TextStyle(font: font, fontSize: 10, color: color),
      ),
    );
  }

  static pw.Widget _sumRow(
    String label,
    String value,
    pw.Font bodyFont,
    pw.Font labelFont, {
    required PdfColor valueColor,
  }) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label,
            style: pw.TextStyle(
                font: bodyFont,
                fontSize: 10,
                color: const PdfColor.fromInt(0xFF6B7280))),
        pw.Text(value,
            style:
                pw.TextStyle(font: labelFont, fontSize: 10, color: valueColor)),
      ],
    );
  }

  static String _monthAbbr(int month) {
    const m = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return m[month - 1];
  }

  /// ==============================
  /// PDF SUMMARY ROW
  /// ==============================

  pw.Widget _buildPdfSummaryRow(String title, String value, PdfColor color) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 3),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(fontSize: 10, color: color),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(fontSize: 10, color: color),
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
      showToast(friendlyError(e, fallback: "Could not load customer. Please try again."),
          isSuccess: false);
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
      notifyListeners();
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
      notifyListeners();
    } catch (e) {
      showToast("Error deleting measurement: $e", isSuccess: false);
    }
  }

  /// ==============================
  /// WHATSAPP DIRECT CHAT
  /// ==============================

  /// Normalizes a phone number to international format for WhatsApp deep link.
  ///
  /// Handles:
  ///   03xxxxxxxxx  → 923xxxxxxxxx  (Pakistani local format)
  ///   +92xxxxxxxxx → 92xxxxxxxxx   (strips leading +)
  ///   92xxxxxxxxx  → 92xxxxxxxxx   (already good)
  ///   0092xxxxxxxx → 92xxxxxxxx    (strips 00 prefix)
  ///
  /// Returns null when the cleaned number is too short to be valid (< 7 digits).
  String? _normalizePhone(String raw) {
    // Remove spaces, dashes, parentheses, dots
    String cleaned = raw.replaceAll(RegExp(r'[\s\-().]+'), '');

    // Strip leading + (wa.me uses digits only)
    if (cleaned.startsWith('+')) cleaned = cleaned.substring(1);

    // Strip 00 international prefix
    if (cleaned.startsWith('00')) cleaned = cleaned.substring(2);

    // Convert Pakistani local 03xx to 923xx
    if (cleaned.startsWith('0') && cleaned.length >= 10) {
      cleaned = '92${cleaned.substring(1)}';
    }

    // Sanity check: must be all digits, at least 7 chars
    if (!RegExp(r'^\d{7,}$').hasMatch(cleaned)) return null;

    return cleaned;
  }

  /// Opens WhatsApp directly to the customer's chat using the [wa.me] deep
  /// link. Falls back to a user-friendly toast when WhatsApp is not installed,
  /// the number is missing/invalid, or the URL cannot be launched.
  Future<void> openWhatsAppForClient(
      String rawPhone, BuildContext context) async {
    // 1. Guard: missing number
    if (rawPhone.trim().isEmpty) {
      showToast('No phone number saved for this customer.', isSuccess: false);
      return;
    }

    // 2. Normalize
    final normalized = _normalizePhone(rawPhone.trim());
    if (normalized == null) {
      showToast(
          'Phone number "$rawPhone" is not valid. Please update the customer\'s profile.',
          isSuccess: false);
      return;
    }

    // 3. Build wa.me URL — opening to a specific chat (no pre-filled text)
    final uri = Uri.parse('https://wa.me/$normalized');

    try {
      final launched =
          await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched) {
        // launchUrl returned false → WhatsApp not installed or restricted
        showToast('Could not open WhatsApp. Please ensure it is installed.',
            isSuccess: false);
      }
    } catch (e) {
      showToast('Could not open WhatsApp: $e', isSuccess: false);
    }
  }
}
