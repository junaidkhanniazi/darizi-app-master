import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tailor_managment_system/core/constant/approutes/approutes.dart';
import 'package:tailor_managment_system/model/client_model.dart';
import 'package:tailor_managment_system/model/invoice_model.dart';
import 'package:tailor_managment_system/model/order_model.dart';
import 'package:tailor_managment_system/view%20model/provider/auth_provider.dart';
import 'package:uuid/uuid.dart';

class ClientProvider with ChangeNotifier {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance; // Firestore instance
  final uuid = const Uuid();

  final firebase_auth.FirebaseAuth _auth =
      firebase_auth.FirebaseAuth.instance; // FirebaseAuth instance

  late String userId;

  ClientProvider() {
    userId = _auth.currentUser!.uid;
  }

  ClientModel? _client;
  bool _isLoading = false;
  List<ClientModel> _clientList = [];

  ClientModel? get client => _client;
  bool get isLoading => _isLoading;
  List<ClientModel> get clientList => _clientList;

  // ✅ **Set Temporary Client Data**
  void setTempClient({
    required String name,
    required String email,
    required String phone,
    required String address,
    required String gender,
    required String clothingType,
  }) {
    _client = ClientModel(
        id: "",
        name: name,
        email: email,
        phone: phone,
        address: address,
        gender: gender,
        clothingType: clothingType,
        userId: userId);
    notifyListeners();
  }

  // ✅ **Fetch ALL Clients (For List Screen)**
  Future<void> fetchClients() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Get the current user's UID
      String userId = _auth.currentUser!.uid;

      QuerySnapshot snapshot = await _firestore
          .collection('clients')
          .where('userId', isEqualTo: userId) // Filter by the userId
          .get();

      if (snapshot.docs.isNotEmpty) {
        _clientList = snapshot.docs.map((doc) {
          return ClientModel.fromMap(doc.data() as Map<String, dynamic>);
        }).toList();
        showToast("Clients fetched successfully!", isSuccess: true);
      } else {
        showToast("No clients found!", isSuccess: false);
        _clientList = [];
      }
    } catch (e) {
      showToast("Error fetching clients: $e", isSuccess: false);
      _clientList = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  // ✅ **Fetch Orders for a Specific Client**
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
          return OrderModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        }).toList();

        if (orders.isNotEmpty) {
          showToast("Orders fetched successfully!", isSuccess: true);
        } else {
          showToast("No orders found for this client!", isSuccess: false);
        }
      } else {
        showToast("No orders available for this client!", isSuccess: false);
      }
    } catch (e) {
      showToast("Error fetching orders: $e", isSuccess: false);
    }
    return orders;
  }

  // ✅ **Save Client & Order to Firestore**
  Future<void> saveClientToFirestore({
    required Map<String, Map<String, double>> measurements,
    required bool isUrgent,
    required bool measurementGiven,
    required double totalAmount,
    required double advancedAmount,
    required double dueAmount,
    required String deliveryDate,
    required String remindDate,
    required String specialInstructions,
    required BuildContext context,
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
      print('Shop Name = $shopName');
      // Get the userId of the currently logged-in user
      String? userId = authProvider.currentUser!.uid;

      // Check if a client with the same email already exists
      QuerySnapshot clientSnapshot = await _firestore
          .collection('clients')
          .where('email', isEqualTo: _client!.email) // Check for email match
          .get();

      if (clientSnapshot.docs.isNotEmpty) {
        // If a client with the same email is found, get their clientId
        String clientId = clientSnapshot.docs.first.id;

        // Add the order to the found client's orders subcollection
        await _addOrderToClientOrders(clientId, totalAmount, advancedAmount,
            dueAmount, deliveryDate, specialInstructions, shopName);
      } else {
        // If no client is found, create a new client
        DocumentReference newClientRef =
            await _firestore.collection('clients').add({
          ..._client!.toMap(),
          'userId': userId, // Link the client to the user
        });

        String clientId = newClientRef.id;

        _client = _client!.copyWith(
          id: clientId,
          measurements: measurements,
          isUrgent: isUrgent,
          measurementGiven: measurementGiven,
          totalAmount: totalAmount,
          advancedAmount: advancedAmount,
          dueAmount: dueAmount,
        );

        // Save the client data
        await newClientRef.set({
          ..._client!.toMap(),
          'userId': userId, // Link the client to the user
        });

        // Add the order to the new client's orders subcollection
        await _addOrderToClientOrders(clientId, totalAmount, advancedAmount,
            dueAmount, deliveryDate, specialInstructions, shopName);
      }

      showToast("Client & Order saved successfully!", isSuccess: true);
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

// Helper method to add the order to the client's orders subcollection
  Future<void> _addOrderToClientOrders(
      String clientId,
      double totalAmount,
      double advancedAmount,
      double dueAmount,
      String deliveryDate,
      String specialInstructions,
      String shopName) async {
    try {
      int nextOrderNumber = await _getNextOrderNumber(shopName, clientId);

      String formattedOrderNumber =
          "$shopName#${nextOrderNumber.toString().padLeft(6, '0')}";

      OrderModel order = OrderModel(
        orderId: '',
        clientId: clientId,
        userName: _client!.name,
        clothingType: _client!.clothingType,
        status: "Received",
        price: totalAmount,
        dueDate: deliveryDate,
        phoneNumber: _client!.phone,
        address: _client!.address,
        advanceAmount: advancedAmount,
        dueAmount: dueAmount,
        specialInstruction: specialInstructions,
        orderNumber: formattedOrderNumber,
      );

      // Create a new order for the client
      DocumentReference newOrderRef = await _firestore
          .collection('clients')
          .doc(clientId)
          .collection('orders')
          .add({
        ...order.toMap(),
        'clientId': clientId, // Link the order to the client
      });

      String orderId = newOrderRef.id;

      // Update order with the generated orderId
      order = order.copyWith(orderId: orderId);

      // Save the order data to Firestore
      await newOrderRef.set(order.toMap());

      print("Order added successfully for client $clientId.");
    } catch (e) {
      print("Error adding order to client orders: $e");
    }
  }

// Fetch the next available order number (increment the last order number)

  Future<int> _getNextOrderNumber(String shopName, userId) async {
    int nextOrderNumber = 1;

    // Query the client's orders subcollection and sort by orderNumber in descending order
    QuerySnapshot snapshot = await _firestore
        .collection('clients')
        .doc(userId)
        .collection('orders')
        .orderBy('orderNumber', descending: true)
        .limit(1)
        .get();

    if (snapshot.docs.isNotEmpty) {
      String lastOrderNum = snapshot.docs.first['orderNumber'];
      List<String> parts = lastOrderNum.split('#');
      if (parts.length == 2) {
        int lastNumber = int.tryParse(parts[1]) ?? 0;
        nextOrderNumber = lastNumber + 1;
      }
    }

    return nextOrderNumber;
  }

// ✅ Fetch Client Data (Already Defined)
  // Future<void> fetchClientById(String clientId) async {
  //   _isLoading = true;
  //   notifyListeners();
  //   try {
  //     DataSnapshot snapshot = await _dbRef.child(clientId).get();
  //     if (snapshot.exists && snapshot.value != null) {
  //       Map<String, dynamic> data =
  //           Map<String, dynamic>.from(snapshot.value as Map);
  //       // ✅ Convert int to double where needed
  //       Map<String, double> parsedMeasurements = {};
  //       if (data.containsKey('measurements')) {
  //         Map<dynamic, dynamic> rawMeasurements =
  //             Map<String, dynamic>.from(data['measurements']);
  //         rawMeasurements.forEach((key, value) {
  //           parsedMeasurements[key] = _parseToDouble(value);
  //         });
  //       }
  //       // ✅ Assign fixed values
  //       _client = ClientModel.fromMap({
  //         ...data,
  //         'measurements': parsedMeasurements,
  //       });
  //       notifyListeners();
  //     } else {
  //       _client = null;
  //       showToast("Client not found!", isSuccess: false);
  //     }
  //   } catch (e) {
  //     showToast("Error fetching client: $e", isSuccess: false);
  //   }
  //   _isLoading = false;
  //   notifyListeners();
  // }

// ✅ **Fetch Client Data by ClientId from Firestore**

  Future<void> fetchClientById(String clientId) async {
    _isLoading = true;
    // Using `addPostFrameCallback` to ensure `notifyListeners()` is called after the build phase.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifyListeners(); // This will notify listeners only after the current build is done
    });

    try {
      // Fetch the client document from Firestore
      DocumentSnapshot snapshot =
          await _firestore.collection('clients').doc(clientId).get();

      if (snapshot.exists && snapshot.data() != null) {
        Map<String, dynamic> data = snapshot.data() as Map<String, dynamic>;

        // ✅ Handle measurements field (it should be a Map<String, Map<String, double>>)
        Map<String, Map<String, double>> parsedMeasurements = {};
        if (data.containsKey('measurements')) {
          var measurements = data['measurements'];

          if (measurements is Map) {
            // Iterate over the outer map (clothing type keys)
            measurements.forEach((clothingType, measurementMap) {
              // Check if the measurementMap is a valid Map<String, dynamic>
              if (measurementMap is Map) {
                Map<String, double> parsedMeasurement = {};
                // Iterate over the inner map (measurements like Length, waist, etc.)
                measurementMap.forEach((key, value) {
                  parsedMeasurement[key] = _parseToDouble(value);
                });
                parsedMeasurements[clothingType] = parsedMeasurement;
              }
            });
          } else {
            print("Error: Measurements is not a Map, it is: $measurements");
          }
        }

        // ✅ Create a ClientModel object and assign parsed data
        _client = ClientModel.fromMap({
          ...data,
          'measurements': parsedMeasurements, // Use the parsedMeasurements map
        });

        showToast("Client fetched successfully!", isSuccess: true);
      } else {
        _client = null;
        showToast("Client not found!", isSuccess: false);
      }
    } catch (e) {
      showToast("Error fetching client: $e", isSuccess: false);
      _client = null;
    }

    _isLoading = false;
    // Calling notifyListeners after the build phase is completed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifyListeners();
    });
  }

// ✅ Helper method to safely parse to double
  double _parseToDouble(dynamic value) {
    if (value is int) {
      return value.toDouble();
    } else if (value is double) {
      return value;
    } else {
      // Handle cases where the value is a string or an unsupported type
      return double.tryParse(value.toString()) ?? 0.0;
    }
  }

// ✅ Update Client Details in Firebase
  // Future<void> updateClient(ClientModel updatedClient) async {
  //   try {
  //     Map<String, double> parsedMeasurements = {};
  //     // updatedClient.measurements.forEach((key, value) {
  //     //   parsedMeasurements[key] = (value is int) ? value.toDouble() : value;
  //     // });
  //     await _dbRef.child(updatedClient.id).update({
  //       ...updatedClient.toMap(),
  //       'measurements': parsedMeasurements, // ✅ Fix integer issue
  //     });
  //     _client = updatedClient;
  //     showToast("Client updated successfully!", isSuccess: true);
  //     notifyListeners();
  //   } catch (e) {
  //     showToast("Error updating client: $e", isSuccess: false);
  //   }
  // }

// ✅ **Update Client Data in Firestore**
  Future<void> updateClient(ClientModel updatedClient) async {
    try {
      // Firestore reference for updating the client document
      DocumentReference clientRef =
          _firestore.collection('clients').doc(updatedClient.id);

      // Convert measurements to a map if needed
      Map<String, double> parsedMeasurements = {};

      // Update client data in Firestore
      await clientRef.update({
        ...updatedClient.toMap(),
        'measurements':
            parsedMeasurements, // Ensure measurements are saved correctly
      });

      _client = updatedClient;
      showToast("Client updated successfully!", isSuccess: true);
      notifyListeners();
    } catch (e) {
      showToast("Error updating client: $e", isSuccess: false);
    }
  }

  //get clients pre filled
  // Future<ClientModel?> fetchClientForPrefill(String clientId) async {
  //   try {
  //     DataSnapshot snapshot = await _dbRef.child(clientId).get();
  //     if (snapshot.exists && snapshot.value != null) {
  //       Map<String, dynamic> data =
  //           Map<String, dynamic>.from(snapshot.value as Map);
  //       Map<String, double> parsedMeasurements = {};
  //       if (data.containsKey('measurements')) {
  //         Map<dynamic, dynamic> rawMeasurements =
  //             Map<String, dynamic>.from(data['measurements']);
  //         rawMeasurements.forEach((key, value) {
  //           parsedMeasurements[key] = _parseToDouble(value);
  //         });
  //       }
  //       return ClientModel.fromMap({
  //         ...data,
  //         'measurements': parsedMeasurements,
  //       });
  //     }
  //   } catch (e) {
  //     showToast("Error fetching client: $e", isSuccess: false);
  //   }
  //   return null;
  // }

// ✅ **Fetch Client Data for Prefill (From Firestore)**
  Future<ClientModel?> fetchClientForPrefill(String clientId) async {
    try {
      // Fetch client document from Firestore
      DocumentSnapshot snapshot =
          await _firestore.collection('clients').doc(clientId).get();

      if (snapshot.exists && snapshot.data() != null) {
        Map<String, dynamic> data = snapshot.data() as Map<String, dynamic>;

        // Convert measurements to a Map of doubles
        Map<String, double> parsedMeasurements = {};
        if (data.containsKey('measurements')) {
          Map<dynamic, dynamic> rawMeasurements =
              Map<String, dynamic>.from(data['measurements']);
          rawMeasurements.forEach((key, value) {
            parsedMeasurements[key] = _parseToDouble(value);
          });
        }

        // Create and return ClientModel with fetched data
        return ClientModel.fromMap({
          ...data,
          'measurements': parsedMeasurements,
        });
      } else {
        showToast("Client not found!", isSuccess: false);
        return null;
      }
    } catch (e) {
      print(e);
      showToast("Error fetching client: $e", isSuccess: false);
    }

    return null;
  }

  // Future<void> saveOrderForClient(
  //     OrderModel order, BuildContext context) async {
  //   try {
  //     // Generate a new order ID
  //     DatabaseReference newOrderRef = _orderRef.push();
  //     String newOrderId = newOrderRef.key ?? "";
  //     // ✅ **Create a New Order with the Generated ID**
  //     final updatedOrder = order.copyWith(orderId: newOrderId);
  //     // ✅ **Save Order to Firebase**
  //     await newOrderRef.set(updatedOrder.toMap());
  //     // ✅ **Show Success Message**
  //     showToast("Order saved successfully!", isSuccess: true);
  //     // ✅ **Navigate Back or to another Screen if needed**
  //     Navigator.pop(context);
  //   } catch (e) {
  //     showToast("Failed to save order: $e", isSuccess: false);
  //   }
  // }

// ✅ **Save Order Data for Client in Firestore**
  Future<void> saveOrderForClient(
      OrderModel order, BuildContext context) async {
    try {
      // Get the current user's UID
      String uid = _auth.currentUser!.uid;

      // Generate a new order ID
      DocumentReference newOrderRef =
          _firestore.collection('clients').doc(uid).collection('orders').doc();

      // Update order with generated orderId
      final updatedOrder = order.copyWith(orderId: newOrderRef.id);

      // Save the order data to Firestore
      await newOrderRef.set(updatedOrder.toMap());

      // Show success message
      showToast("Order saved successfully!", isSuccess: true);

      // Navigate back or to another screen if needed
      Navigator.pop(context);
    } catch (e) {
      showToast("Failed to save order: $e", isSuccess: false);
    }
  }

  // ✅ **Functions related to Invoices**
  Future<List<Map<String, String>>> fetchClientsForInvoice(
      String userId) async {
    try {
      // Query the orders subcollection to get the client's documents where the userId matches
      final snapshot = await FirebaseFirestore.instance
          .collection('clients')
          .where('userId',
              isEqualTo: userId) // Fetch clients for the logged-in user
          .get();

      // Debugging output to check the fetched clients
      if (snapshot.docs.isNotEmpty) {
        List<Map<String, String>> clients = [];
        for (var doc in snapshot.docs) {
          // Fetch the orders subcollection for each client document
          final orderSnapshot = await doc.reference.collection('orders').get();
          // Check if the orders are available for the client
          print(
              '🤷‍♂️\n${doc.data()}🤷‍♂️${orderSnapshot.docs.map((d) => d.data()).toList()}🤷‍♂️🤷‍♂️');

          if (orderSnapshot.docs.isNotEmpty) {
            // Iterate over the orders to check for the dueDate
            for (var orderDoc in orderSnapshot.docs) {
              String dueDate = orderDoc['dueDate'] ?? 'No Date';

              // Parse the dueDate using DateFormat
              try {
                // Use the correct date format (d-M-yyyy)
                DateFormat('d-M-yyyy').parse(dueDate);

                // Add clients only if dueDate matches a condition, for example, only future due dates
                // if (parsedDueDate.isAfter(DateTime.now())) {
                // Add client data if dueDate is in the future
                clients.add({
                  'name': doc['name'] ?? 'Unknown',
                  'phone': doc['phone'] ?? 'No Phone',
                  'clientId':
                      doc.id, // Include the clientId to pass to details screen
                  'dueDate': dueDate,
                });
                // }
              } catch (e) {
                // Handle invalid date format error
                print("Invalid dueDate format: $dueDate");
              }
            }
          } else {
            print("No orders found for client: ${doc.id}");
          }
        }
        return clients;
      } else {
        return []; // No clients found for the logged-in user
      }
    } catch (e) {
      throw Exception('Failed to fetch clients: $e');
    }
  }

  List<Map<String, dynamic>> items = [];

  Future<void> fetchClientOrderForInvoice(String clientId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final clientSnapshot =
          await _firestore.collection('clients').doc(clientId).get();

      if (clientSnapshot.exists) {
        final clientData = clientSnapshot.data()!;

        if (clientData['userId'] != userId) {
          print('Unauthorized access or incorrect user.');
          _isLoading = false;
          notifyListeners();
          return;
        }

        _client = ClientModel(
          id: clientId,
          name: clientData['name'] ?? '',
          phone: clientData['phone'] ?? '',
          gender: clientData['gender'] ?? '',
          email: clientData['email'] ?? '',
          address: clientData['address'] ?? '',
          clothingType: clientData['clothingType'] ?? '',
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
              'value': orderData['price'] ?? 0,
              'isEditing': false,
            },
            'advancedPaid': {
              'value': orderData['advanceAmount'] ?? 0,
              'isEditing': false,
            },
            'remaningAmount': {
              'value': orderData['dueAmount'] ?? 0,
              'isEditing': false,
            },
          });
        }

        items = invoiceItems;
        print('🅰️ $items 💲');
      } else {
        print('Client not found.');
      }
    } catch (error) {
      print('Error fetching client or orders: $error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String> getNextInvoiceNumber() async {
    final snapshot = await _firestore
        .collection('invoices')
        .orderBy('invoiceNumber', descending: true)
        .limit(1)
        .get();

    if (snapshot.docs.isNotEmpty) {
      final lastInvoice = snapshot.docs.first['invoiceNumber'];
      int lastNumber = int.parse(lastInvoice.replaceAll(RegExp(r'[^0-9]'), ''));
      return '#INV${(lastNumber + 1).toString().padLeft(3, '0')}';
    } else {
      return '#INV001';
    }
  }

  Future<void> createAndSendInvoice({
    required String clientId,
    required List<Map<String, dynamic>> items,
    required double subtotal,
    double tax = 0,
  }) async {
    // Extract invoice number directly from the items list
    final invoiceNumber = items.first['invoiceNumber'] as String;
    final orderId = items.isNotEmpty ? items.first['orderId'] ?? '' : '';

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
              sum + (item['remaningAmount']['value'] as num).toDouble()),
      items: items,
    );

    await saveInvoiceToDatabase(invoice);

    // Fetch client email
    final clientDoc =
        await _firestore.collection('clients').doc(clientId).get();
    final clientEmail = clientDoc.data()?['email'] ?? '';
    final clientName = clientDoc.data()?['name'] ?? '';

    // Generate PDF after saving
    final pdfFile = await generateInvoicePdf(invoice, clientEmail, clientName);

    // Show share option
    Share.shareXFiles([XFile(pdfFile.path)], text: 'Invoice: $invoiceNumber');
  }

  Future<void> saveInvoiceToDatabase(InvoiceModel invoice) async {
    final existingInvoiceSnapshot = await _firestore
        .collection('invoices')
        .where('orderId', isEqualTo: invoice.orderId)
        .limit(1)
        .get();

    if (existingInvoiceSnapshot.docs.isEmpty) {
      // No existing invoice for this orderId, save new invoice
      await _firestore
          .collection('invoices')
          .doc(invoice.invoiceId)
          .set(invoice.toJson());

      showToast('Invoice saved and sent successfully!', isSuccess: true);
    } else {
      // Invoice already exists, only send via email
      showToast('Invoice already exists.', isSuccess: true);
    }
  }

  Future<File> generateInvoicePdf(
      InvoiceModel invoice, String clientEmail, String clientName) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Invoice Header
              pw.Text("Invoice",
                  style: pw.TextStyle(
                      fontSize: 24, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 8),

              // Invoice Number & Date
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(invoice.invoiceNumber,
                          style: pw.TextStyle(
                              fontSize: 16, fontWeight: pw.FontWeight.bold)),
                      pw.SizedBox(height: 4),
                      pw.Text(
                          "Date: ${DateFormat('dd MMM yyyy').format(invoice.invoiceDate)}",
                          style: const pw.TextStyle(fontSize: 12)),
                      pw.SizedBox(height: 4),
                      pw.Text("Due: On Receipt",
                          style: const pw.TextStyle(
                              fontSize: 12, color: PdfColors.blue)),
                      pw.SizedBox(height: 4),
                      pw.Text(
                          "Balance: ${invoice.balanceDue.toStringAsFixed(2)}",
                          style: pw.TextStyle(
                              fontSize: 12,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.blue)),
                    ],
                  ),
                  // Bill To Section
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text("Bill To",
                          style: pw.TextStyle(
                              fontSize: 12, fontWeight: pw.FontWeight.bold)),
                      pw.SizedBox(height: 4),
                      pw.Text(clientName,
                          style: const pw.TextStyle(fontSize: 12)),
                      pw.SizedBox(height: 4),
                      pw.Text(clientEmail,
                          style: const pw.TextStyle(fontSize: 12)),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 12),
              pw.Divider(thickness: 1),

              // Table Header
              pw.Container(
                color: PdfColors.blue50,
                padding:
                    const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 6),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Expanded(
                        child: pw.Text("Description",
                            textAlign: pw.TextAlign.center,
                            style:
                                pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                    pw.Expanded(
                        child: pw.Text("Total Price",
                            textAlign: pw.TextAlign.center,
                            style:
                                pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                    pw.Expanded(
                        child: pw.Text("Advance Paid",
                            textAlign: pw.TextAlign.center,
                            style:
                                pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                    pw.Expanded(
                        child: pw.Text("Remaining Amount",
                            textAlign: pw.TextAlign.center,
                            style:
                                pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                  ],
                ),
              ),

              // Table Data
              ...invoice.items.map((item) {
                return pw.Container(
                  padding:
                      const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 6),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Expanded(
                          child: pw.Text(item['desc']['value'],
                              textAlign: pw.TextAlign.center)),
                      pw.Expanded(
                          child: pw.Text(item['totalPrice']['value'].toString(),
                              textAlign: pw.TextAlign.center)),
                      pw.Expanded(
                          child: pw.Text(
                              item['advancedPaid']['value'].toString(),
                              textAlign: pw.TextAlign.center)),
                      pw.Expanded(
                          child: pw.Text(
                              item['remaningAmount']['value'].toString(),
                              textAlign: pw.TextAlign.center)),
                    ],
                  ),
                );
              }).toList(),

              pw.Divider(thickness: 1),
              pw.SizedBox(height: 12),

              // Summary Section
              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  color: PdfColors.blue50,
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    _buildSummaryRow(
                        "Subtotal", invoice.subtotal.toStringAsFixed(2)),
                    _buildSummaryRow(
                        "Tax (0%)", invoice.tax.toStringAsFixed(2)),
                    _buildSummaryRow("Total", invoice.total.toStringAsFixed(2),
                        isBold: true),
                    _buildSummaryRow(
                        "Balance Due", invoice.balanceDue.toStringAsFixed(2),
                        isBold: true),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );

    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/invoice_${invoice.invoiceNumber}.pdf');
    await file.writeAsBytes(await pdf.save());

    return file;
  }

// Helper function to build summary rows
  pw.Widget _buildSummaryRow(String title, String value,
      {bool isBold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(title,
              style:
                  pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
          pw.Text(value,
              style: pw.TextStyle(
                fontSize: 12,
                fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
              )),
        ],
      ),
    );
  }

  // ✅ **Toast Messages**
  void showToast(String message, {bool isSuccess = false}) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor:
          isSuccess ? const Color(0xFF4CAF50) : const Color(0xFFD32F2F),
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }
}
