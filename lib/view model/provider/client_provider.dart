// import 'dart:io';

// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
// import 'package:flutter/material.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:intl/intl.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pw;
// import 'package:provider/provider.dart';
// import 'package:share_plus/share_plus.dart';
// import 'package:tailor_managment_system/core/constant/approutes/approutes.dart';
// import 'package:tailor_managment_system/model/client_model.dart';
// import 'package:tailor_managment_system/model/invoice_model.dart';
// import 'package:tailor_managment_system/model/order_model.dart';
// import 'package:tailor_managment_system/view%20model/provider/auth_provider.dart';
// import 'package:uuid/uuid.dart';

// class ClientProvider with ChangeNotifier {
//   final FirebaseFirestore _firestore =
//       FirebaseFirestore.instance; // Firestore instance
//   final uuid = const Uuid();

//   final firebase_auth.FirebaseAuth _auth =
//       firebase_auth.FirebaseAuth.instance; // FirebaseAuth instance

//   late String userId;

//   ClientProvider() {
//     userId = _auth.currentUser!.uid;
//   }

//   ClientModel? _client;
//   bool _isLoading = false;
//   List<ClientModel> _clientList = [];

//   ClientModel? get client => _client;
//   bool get isLoading => _isLoading;
//   List<ClientModel> get clientList => _clientList;

//   // ✅ **Set Temporary Client Data**
//   void setTempClient({
//     required String name,
//     required String phone,
//     required String address,
//     required String gender,
//     required String clothingType,
//   }) {
//     _client = ClientModel(
//         id: "",
//         name: name,
//         phone: phone,
//         address: address,
//         gender: gender,
//         clothingType: clothingType,
//         userId: userId);
//     notifyListeners();
//   }

//   // ✅ **Fetch ALL Clients (For List Screen)**
//   Future<void> fetchClients() async {
//     _isLoading = true;
//     notifyListeners();

//     try {
//       // Get the current user's UID
//       String userId = _auth.currentUser!.uid;

//       QuerySnapshot snapshot = await _firestore
//           .collection('clients')
//           .where('userId', isEqualTo: userId) // Filter by the userId
//           .get();

//       if (snapshot.docs.isNotEmpty) {
//         _clientList = snapshot.docs.map((doc) {
//           return ClientModel.fromMap(doc.data() as Map<String, dynamic>);
//         }).toList();
//         showToast("Clients fetched successfully!", isSuccess: true);
//       } else {
//         showToast("No clients found!", isSuccess: false);
//         _clientList = [];
//       }
//     } catch (e) {
//       showToast("Error fetching clients: $e", isSuccess: false);
//       _clientList = [];
//     }

//     _isLoading = false;
//     notifyListeners();
//   }

//   // ✅ **Fetch Orders for a Specific Client**
//   Future<List<OrderModel>> fetchOrdersByClientId(String clientId) async {
//     List<OrderModel> orders = [];
//     try {
//       QuerySnapshot snapshot = await _firestore
//           .collection('clients')
//           .doc(clientId)
//           .collection('orders')
//           .get();

//       if (snapshot.docs.isNotEmpty) {
//         orders = snapshot.docs.map((doc) {
//           return OrderModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
//         }).toList();

//         if (orders.isNotEmpty) {
//           showToast("Orders fetched successfully!", isSuccess: true);
//         } else {
//           showToast("No orders found for this client!", isSuccess: false);
//         }
//       } else {
//         showToast("No orders available for this client!", isSuccess: false);
//       }
//     } catch (e) {
//       showToast("Error fetching orders: $e", isSuccess: false);
//     }
//     return orders;
//   }

//   // ✅ **Save Client & Order to Firestore**
//   Future<void> saveClientToFirestore({
//     required bool isUrgent,
//     required bool measurementGiven,
//     required double totalAmount,
//     required double advancedAmount,
//     required double dueAmount,
//     required String deliveryDate,
//     required String remindDate,
//     required String specialInstructions,
//     required BuildContext context,
//   }) async {
//     if (_client == null) {
//       showToast("Client data is not available.", isSuccess: false);
//       return;
//     }

//     AuthProvider authProvider =
//         Provider.of<AuthProvider>(context, listen: false);
//     if (authProvider.currentUser == null) {
//       showToast("User not logged in.", isSuccess: false);
//       return;
//     }

//     try {
//       _isLoading = true;
//       notifyListeners();

//       String shopName = authProvider.currentUser!.shopName;
//       print('Shop Name = $shopName');
//       // Get the userId of the currently logged-in user
//       String? userId = authProvider.currentUser!.uid;

//       // Check if a client with the same email already exists
//       QuerySnapshot clientSnapshot = await _firestore
//           .collection('clients')
//           .where('phone', isEqualTo: _client!.phone) // Check for phone match
//           .get();

//       if (clientSnapshot.docs.isNotEmpty) {
//         // If a client with the same phone is found, get their clientId
//         String clientId = clientSnapshot.docs.first.id;

//         // Add the order to the found client's orders subcollection
//         await _addOrderToClientOrders(clientId, totalAmount, advancedAmount,
//             dueAmount, deliveryDate, specialInstructions, shopName);
//       } else {
//         // If no client is found, create a new client
//         DocumentReference newClientRef =
//             await _firestore.collection('clients').add({
//           ..._client!.toMap(),
//           'userId': userId, // Link the client to the user
//         });

//         String clientId = newClientRef.id;

//         _client = _client!.copyWith(
//           id: clientId,
//           isUrgent: isUrgent,
//           measurementGiven: measurementGiven,
//           totalAmount: totalAmount,
//           advancedAmount: advancedAmount,
//           dueAmount: dueAmount,
//         );

//         // Save the client data
//         await newClientRef.set({
//           ..._client!.toMap(),
//           'userId': userId, // Link the client to the user
//         });

//         // Add the order to the new client's orders subcollection
//         await _addOrderToClientOrders(clientId, totalAmount, advancedAmount,
//             dueAmount, deliveryDate, specialInstructions, shopName);
//       }

//       showToast("Client & Order saved successfully!", isSuccess: true);
//       _client = null;
//       _isLoading = false;
//       notifyListeners();

//       Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
//     } catch (e) {
//       _isLoading = false;
//       notifyListeners();
//       showToast("Error saving client: $e", isSuccess: false);
//     }
//   }

// // Helper method to add the order to the client's orders subcollection
//   Future<void> _addOrderToClientOrders(
//       String clientId,
//       double totalAmount,
//       double advancedAmount,
//       double dueAmount,
//       String deliveryDate,
//       String specialInstructions,
//       String shopName) async {
//     try {
//       int nextOrderNumber = await _getNextOrderNumber(shopName, clientId);

//       String formattedOrderNumber =
//           "$shopName#${nextOrderNumber.toString().padLeft(6, '0')}";

//       OrderModel order = OrderModel(
//         orderId: '',
//         clientId: clientId,
//         userName: _client!.name,
//         clothingType: _client!.clothingType,
//         status: "Received",
//         price: totalAmount,
//         dueDate: deliveryDate,
//         phoneNumber: _client!.phone,
//         address: _client!.address,
//         advanceAmount: advancedAmount,
//         dueAmount: dueAmount,
//         specialInstruction: specialInstructions,
//         orderNumber: formattedOrderNumber,
//       );

//       // Create a new order for the client
//       DocumentReference newOrderRef = await _firestore
//           .collection('clients')
//           .doc(clientId)
//           .collection('orders')
//           .add({
//         ...order.toMap(),
//         'clientId': clientId, // Link the order to the client
//       });

//       String orderId = newOrderRef.id;

//       // Update order with the generated orderId
//       order = order.copyWith(orderId: orderId);

//       // Save the order data to Firestore
//       await newOrderRef.set(order.toMap());

//       print("Order added successfully for client $clientId.");
//     } catch (e) {
//       print("Error adding order to client orders: $e");
//     }
//   }

//   Future<void> addMeasurement({
//     required String clientId,
//     required String clothingType,
//     required Map<String, double> measurements,
//   }) async {
//     try {
//       await _firestore
//           .collection('clients')
//           .doc(clientId)
//           .collection('measurements')
//           .add({
//         'clothingType': clothingType,
//         'measurements': measurements,
//         'createdAt': FieldValue.serverTimestamp(),
//       });

//       showToast("Measurement saved successfully!", isSuccess: true);
//     } catch (e) {
//       showToast("Error saving measurement: $e", isSuccess: false);
//     }
//   }

// // Fetch the next available order number (increment the last order number)

//   Future<int> _getNextOrderNumber(String shopName, userId) async {
//     int nextOrderNumber = 1;

//     // Query the client's orders subcollection and sort by orderNumber in descending order
//     QuerySnapshot snapshot = await _firestore
//         .collection('clients')
//         .doc(userId)
//         .collection('orders')
//         .orderBy('orderNumber', descending: true)
//         .limit(1)
//         .get();

//     if (snapshot.docs.isNotEmpty) {
//       String lastOrderNum = snapshot.docs.first['orderNumber'];
//       List<String> parts = lastOrderNum.split('#');
//       if (parts.length == 2) {
//         int lastNumber = int.tryParse(parts[1]) ?? 0;
//         nextOrderNumber = lastNumber + 1;
//       }
//     }

//     return nextOrderNumber;
//   }

// // ✅ Fetch Client Data (Already Defined)
//   // Future<void> fetchClientById(String clientId) async {
//   //   _isLoading = true;
//   //   notifyListeners();
//   //   try {
//   //     DataSnapshot snapshot = await _dbRef.child(clientId).get();
//   //     if (snapshot.exists && snapshot.value != null) {
//   //       Map<String, dynamic> data =
//   //           Map<String, dynamic>.from(snapshot.value as Map);
//   //       // ✅ Convert int to double where needed
//   //       Map<String, double> parsedMeasurements = {};
//   //       if (data.containsKey('measurements')) {
//   //         Map<dynamic, dynamic> rawMeasurements =
//   //             Map<String, dynamic>.from(data['measurements']);
//   //         rawMeasurements.forEach((key, value) {
//   //           parsedMeasurements[key] = _parseToDouble(value);
//   //         });
//   //       }
//   //       // ✅ Assign fixed values
//   //       _client = ClientModel.fromMap({
//   //         ...data,
//   //         'measurements': parsedMeasurements,
//   //       });
//   //       notifyListeners();
//   //     } else {
//   //       _client = null;
//   //       showToast("Client not found!", isSuccess: false);
//   //     }
//   //   } catch (e) {
//   //     showToast("Error fetching client: $e", isSuccess: false);
//   //   }
//   //   _isLoading = false;
//   //   notifyListeners();
//   // }

// // ✅ **Fetch Client Data by ClientId from Firestore**

//   Future<void> fetchClientById(String clientId) async {
//     _isLoading = true;
//     // Using `addPostFrameCallback` to ensure `notifyListeners()` is called after the build phase.
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       notifyListeners(); // This will notify listeners only after the current build is done
//     });

//     try {
//       // Fetch the client document from Firestore
//       DocumentSnapshot snapshot =
//           await _firestore.collection('clients').doc(clientId).get();

//       if (snapshot.exists && snapshot.data() != null) {
//         Map<String, dynamic> data = snapshot.data() as Map<String, dynamic>;

//         // ✅ Handle measurements field (it should be a Map<String, Map<String, double>>)
//         Map<String, Map<String, double>> parsedMeasurements = {};
//         if (data.containsKey('measurements')) {
//           var measurements = data['measurements'];

//           if (measurements is Map) {
//             // Iterate over the outer map (clothing type keys)
//             measurements.forEach((clothingType, measurementMap) {
//               // Check if the measurementMap is a valid Map<String, dynamic>
//               if (measurementMap is Map) {
//                 Map<String, double> parsedMeasurement = {};
//                 // Iterate over the inner map (measurements like Length, waist, etc.)
//                 measurementMap.forEach((key, value) {
//                   parsedMeasurement[key] = _parseToDouble(value);
//                 });
//                 parsedMeasurements[clothingType] = parsedMeasurement;
//               }
//             });
//           } else {
//             print("Error: Measurements is not a Map, it is: $measurements");
//           }
//         }

//         // ✅ Create a ClientModel object and assign parsed data
//         _client = ClientModel.fromMap({
//           ...data,
//           'measurements': parsedMeasurements, // Use the parsedMeasurements map
//         });

//         showToast("Client fetched successfully!", isSuccess: true);
//       } else {
//         _client = null;
//         showToast("Client not found!", isSuccess: false);
//       }
//     } catch (e) {
//       showToast("Error fetching client: $e", isSuccess: false);
//       _client = null;
//     }

//     _isLoading = false;
//     // Calling notifyListeners after the build phase is completed
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       notifyListeners();
//     });
//   }

// // ✅ Helper method to safely parse to double
//   double _parseToDouble(dynamic value) {
//     if (value is int) {
//       return value.toDouble();
//     } else if (value is double) {
//       return value;
//     } else {
//       // Handle cases where the value is a string or an unsupported type
//       return double.tryParse(value.toString()) ?? 0.0;
//     }
//   }

// // ✅ Update Client Details in Firebase
//   // Future<void> updateClient(ClientModel updatedClient) async {
//   //   try {
//   //     Map<String, double> parsedMeasurements = {};
//   //     // updatedClient.measurements.forEach((key, value) {
//   //     //   parsedMeasurements[key] = (value is int) ? value.toDouble() : value;
//   //     // });
//   //     await _dbRef.child(updatedClient.id).update({
//   //       ...updatedClient.toMap(),
//   //       'measurements': parsedMeasurements, // ✅ Fix integer issue
//   //     });
//   //     _client = updatedClient;
//   //     showToast("Client updated successfully!", isSuccess: true);
//   //     notifyListeners();
//   //   } catch (e) {
//   //     showToast("Error updating client: $e", isSuccess: false);
//   //   }
//   // }

// // ✅ **Update Client Data in Firestore**
//   Future<void> updateClient(ClientModel updatedClient) async {
//     try {
//       // Firestore reference for updating the client document
//       DocumentReference clientRef =
//           _firestore.collection('clients').doc(updatedClient.id);

//       // Convert measurements to a map if needed
//       Map<String, double> parsedMeasurements = {};

//       // Update client data in Firestore
//       await clientRef.update({
//         ...updatedClient.toMap(),
//         'measurements':
//             parsedMeasurements, // Ensure measurements are saved correctly
//       });

//       _client = updatedClient;
//       showToast("Client updated successfully!", isSuccess: true);
//       notifyListeners();
//     } catch (e) {
//       showToast("Error updating client: $e", isSuccess: false);
//     }
//   }

//   //get clients pre filled
//   // Future<ClientModel?> fetchClientForPrefill(String clientId) async {
//   //   try {
//   //     DataSnapshot snapshot = await _dbRef.child(clientId).get();
//   //     if (snapshot.exists && snapshot.value != null) {
//   //       Map<String, dynamic> data =
//   //           Map<String, dynamic>.from(snapshot.value as Map);
//   //       Map<String, double> parsedMeasurements = {};
//   //       if (data.containsKey('measurements')) {
//   //         Map<dynamic, dynamic> rawMeasurements =
//   //             Map<String, dynamic>.from(data['measurements']);
//   //         rawMeasurements.forEach((key, value) {
//   //           parsedMeasurements[key] = _parseToDouble(value);
//   //         });
//   //       }
//   //       return ClientModel.fromMap({
//   //         ...data,
//   //         'measurements': parsedMeasurements,
//   //       });
//   //     }
//   //   } catch (e) {
//   //     showToast("Error fetching client: $e", isSuccess: false);
//   //   }
//   //   return null;
//   // }

// // ✅ **Fetch Client Data for Prefill (From Firestore)**
//   Future<ClientModel?> fetchClientForPrefill(String clientId) async {
//     try {
//       // Fetch client document from Firestore
//       DocumentSnapshot snapshot =
//           await _firestore.collection('clients').doc(clientId).get();

//       if (snapshot.exists && snapshot.data() != null) {
//         Map<String, dynamic> data = snapshot.data() as Map<String, dynamic>;

//         // Convert measurements to a Map of doubles
//         Map<String, double> parsedMeasurements = {};
//         if (data.containsKey('measurements')) {
//           Map<dynamic, dynamic> rawMeasurements =
//               Map<String, dynamic>.from(data['measurements']);
//           rawMeasurements.forEach((key, value) {
//             parsedMeasurements[key] = _parseToDouble(value);
//           });
//         }

//         // Create and return ClientModel with fetched data
//         return ClientModel.fromMap({
//           ...data,
//           'measurements': parsedMeasurements,
//         });
//       } else {
//         showToast("Client not found!", isSuccess: false);
//         return null;
//       }
//     } catch (e) {
//       print(e);
//       showToast("Error fetching client: $e", isSuccess: false);
//     }

//     return null;
//   }

//   // Future<void> saveOrderForClient(
//   //     OrderModel order, BuildContext context) async {
//   //   try {
//   //     // Generate a new order ID
//   //     DatabaseReference newOrderRef = _orderRef.push();
//   //     String newOrderId = newOrderRef.key ?? "";
//   //     // ✅ **Create a New Order with the Generated ID**
//   //     final updatedOrder = order.copyWith(orderId: newOrderId);
//   //     // ✅ **Save Order to Firebase**
//   //     await newOrderRef.set(updatedOrder.toMap());
//   //     // ✅ **Show Success Message**
//   //     showToast("Order saved successfully!", isSuccess: true);
//   //     // ✅ **Navigate Back or to another Screen if needed**
//   //     Navigator.pop(context);
//   //   } catch (e) {
//   //     showToast("Failed to save order: $e", isSuccess: false);
//   //   }
//   // }

// // ✅ **Save Order Data for Client in Firestore**
//   Future<void> saveOrderForClient(
//       OrderModel order, BuildContext context) async {
//     try {
//       // Get the current user's UID
//       String uid = _auth.currentUser!.uid;

//       // Generate a new order ID
//       DocumentReference newOrderRef =
//           _firestore.collection('clients').doc(uid).collection('orders').doc();

//       // Update order with generated orderId
//       final updatedOrder = order.copyWith(orderId: newOrderRef.id);

//       // Save the order data to Firestore
//       await newOrderRef.set(updatedOrder.toMap());

//       // Show success message
//       showToast("Order saved successfully!", isSuccess: true);

//       // Navigate back or to another screen if needed
//       Navigator.pop(context);
//     } catch (e) {
//       showToast("Failed to save order: $e", isSuccess: false);
//     }
//   }

//   // ✅ **Functions related to Invoices**
//   Future<List<Map<String, String>>> fetchClientsForInvoice(
//       String userId) async {
//     try {
//       // Query the orders subcollection to get the client's documents where the userId matches
//       final snapshot = await FirebaseFirestore.instance
//           .collection('clients')
//           .where('userId',
//               isEqualTo: userId) // Fetch clients for the logged-in user
//           .get();

//       // Debugging output to check the fetched clients
//       if (snapshot.docs.isNotEmpty) {
//         List<Map<String, String>> clients = [];
//         for (var doc in snapshot.docs) {
//           // Fetch the orders subcollection for each client document
//           final orderSnapshot = await doc.reference.collection('orders').get();
//           // Check if the orders are available for the client
//           print(
//               '🤷‍♂️\n${doc.data()}🤷‍♂️${orderSnapshot.docs.map((d) => d.data()).toList()}🤷‍♂️🤷‍♂️');

//           if (orderSnapshot.docs.isNotEmpty) {
//             // Iterate over the orders to check for the dueDate
//             for (var orderDoc in orderSnapshot.docs) {
//               String dueDate = orderDoc['dueDate'] ?? 'No Date';

//               // Parse the dueDate using DateFormat
//               try {
//                 // Use the correct date format (d-M-yyyy)
//                 DateFormat('d-M-yyyy').parse(dueDate);

//                 // Add clients only if dueDate matches a condition, for example, only future due dates
//                 // if (parsedDueDate.isAfter(DateTime.now())) {
//                 // Add client data if dueDate is in the future
//                 clients.add({
//                   'name': doc['name'] ?? 'Unknown',
//                   'phone': doc['phone'] ?? 'No Phone',
//                   'clientId':
//                       doc.id, // Include the clientId to pass to details screen
//                   'dueDate': dueDate,
//                 });
//                 // }
//               } catch (e) {
//                 // Handle invalid date format error
//                 print("Invalid dueDate format: $dueDate");
//               }
//             }
//           } else {
//             print("No orders found for client: ${doc.id}");
//           }
//         }
//         return clients;
//       } else {
//         return []; // No clients found for the logged-in user
//       }
//     } catch (e) {
//       throw Exception('Failed to fetch clients: $e');
//     }
//   }

//   List<Map<String, dynamic>> items = [];

//   Future<void> fetchClientOrderForInvoice(String clientId) async {
//     _isLoading = true;
//     notifyListeners();

//     try {
//       final clientSnapshot =
//           await _firestore.collection('clients').doc(clientId).get();

//       if (clientSnapshot.exists) {
//         final clientData = clientSnapshot.data()!;

//         if (clientData['userId'] != userId) {
//           print('Unauthorized access or incorrect user.');
//           _isLoading = false;
//           notifyListeners();
//           return;
//         }

//         _client = ClientModel(
//           id: clientId,
//           name: clientData['name'] ?? '',
//           phone: clientData['phone'] ?? '',
//           gender: clientData['gender'] ?? '',
//           address: clientData['address'] ?? '',
//           clothingType: clientData['clothingType'] ?? '',
//           userId: clientData['userId'] ?? '',
//         );

//         final orderSnapshot = await _firestore
//             .collection('clients')
//             .doc(clientId)
//             .collection('orders')
//             .get();

//         String nextInvoiceNumber = await getNextInvoiceNumber();

//         List<Map<String, dynamic>> invoiceItems = [];

//         for (var orderDoc in orderSnapshot.docs) {
//           final orderData = orderDoc.data();
//           invoiceItems.add({
//             'invoiceNumber': nextInvoiceNumber,
//             'orderId': orderDoc.id,
//             'desc': {
//               'value': orderData['clothingType'] ?? '',
//               'isEditing': false,
//             },
//             'totalPrice': {
//               'value': orderData['price'] ?? 0,
//               'isEditing': false,
//             },
//             'advancedPaid': {
//               'value': orderData['advanceAmount'] ?? 0,
//               'isEditing': false,
//             },
//             'remaningAmount': {
//               'value': orderData['dueAmount'] ?? 0,
//               'isEditing': false,
//             },
//           });
//         }

//         items = invoiceItems;
//         print('🅰️ $items 💲');
//       } else {
//         print('Client not found.');
//       }
//     } catch (error) {
//       print('Error fetching client or orders: $error');
//     } finally {
//       _isLoading = false;
//       notifyListeners();
//     }
//   }

//   Future<String> getNextInvoiceNumber() async {
//     final snapshot = await _firestore
//         .collection('invoices')
//         .orderBy('invoiceNumber', descending: true)
//         .limit(1)
//         .get();

//     if (snapshot.docs.isNotEmpty) {
//       final lastInvoice = snapshot.docs.first['invoiceNumber'];
//       int lastNumber = int.parse(lastInvoice.replaceAll(RegExp(r'[^0-9]'), ''));
//       return '#INV${(lastNumber + 1).toString().padLeft(3, '0')}';
//     } else {
//       return '#INV001';
//     }
//   }

//   Future<void> createAndSendInvoice({
//     required String clientId,
//     required List<Map<String, dynamic>> items,
//     required double subtotal,
//     double tax = 0,
//   }) async {
//     // Extract invoice number directly from the items list
//     final invoiceNumber = items.first['invoiceNumber'] as String;
//     final orderId = items.isNotEmpty ? items.first['orderId'] ?? '' : '';

//     final invoice = InvoiceModel(
//       invoiceId: uuid.v4(),
//       clientId: clientId,
//       orderId: orderId,
//       invoiceNumber: invoiceNumber,
//       invoiceDate: DateTime.now(),
//       subtotal: subtotal,
//       tax: tax,
//       total: subtotal + tax,
//       balanceDue: items.fold(
//           0,
//           (sum, item) =>
//               sum + (item['remaningAmount']['value'] as num).toDouble()),
//       items: items,
//     );

//     await saveInvoiceToDatabase(invoice);

//     // Fetch client email
//     final clientDoc =
//         await _firestore.collection('clients').doc(clientId).get();
//     final clientEmail = clientDoc.data()?['email'] ?? '';
//     final clientName = clientDoc.data()?['name'] ?? '';

//     // Generate PDF after saving
//     final pdfFile = await generateInvoicePdf(invoice, clientEmail, clientName);

//     // Show share option
//     Share.shareXFiles([XFile(pdfFile.path)], text: 'Invoice: $invoiceNumber');
//   }

//   Future<void> saveInvoiceToDatabase(InvoiceModel invoice) async {
//     final existingInvoiceSnapshot = await _firestore
//         .collection('invoices')
//         .where('orderId', isEqualTo: invoice.orderId)
//         .limit(1)
//         .get();

//     if (existingInvoiceSnapshot.docs.isEmpty) {
//       // No existing invoice for this orderId, save new invoice
//       await _firestore
//           .collection('invoices')
//           .doc(invoice.invoiceId)
//           .set(invoice.toJson());

//       showToast('Invoice saved and sent successfully!', isSuccess: true);
//     } else {
//       // Invoice already exists, only send via email
//       showToast('Invoice already exists.', isSuccess: true);
//     }
//   }

//   Future<File> generateInvoicePdf(
//       InvoiceModel invoice, String clientEmail, String clientName) async {
//     final pdf = pw.Document();

//     pdf.addPage(
//       pw.Page(
//         pageFormat: PdfPageFormat.a4,
//         margin: const pw.EdgeInsets.all(24),
//         build: (context) {
//           return pw.Column(
//             crossAxisAlignment: pw.CrossAxisAlignment.start,
//             children: [
//               // Invoice Header
//               pw.Text("Invoice",
//                   style: pw.TextStyle(
//                       fontSize: 24, fontWeight: pw.FontWeight.bold)),
//               pw.SizedBox(height: 8),

//               // Invoice Number & Date
//               pw.Row(
//                 mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//                 children: [
//                   pw.Column(
//                     crossAxisAlignment: pw.CrossAxisAlignment.start,
//                     children: [
//                       pw.Text(invoice.invoiceNumber,
//                           style: pw.TextStyle(
//                               fontSize: 16, fontWeight: pw.FontWeight.bold)),
//                       pw.SizedBox(height: 4),
//                       pw.Text(
//                           "Date: ${DateFormat('dd MMM yyyy').format(invoice.invoiceDate)}",
//                           style: const pw.TextStyle(fontSize: 12)),
//                       pw.SizedBox(height: 4),
//                       pw.Text("Due: On Receipt",
//                           style: const pw.TextStyle(
//                               fontSize: 12, color: PdfColors.blue)),
//                       pw.SizedBox(height: 4),
//                       pw.Text(
//                           "Balance: ${invoice.balanceDue.toStringAsFixed(2)}",
//                           style: pw.TextStyle(
//                               fontSize: 12,
//                               fontWeight: pw.FontWeight.bold,
//                               color: PdfColors.blue)),
//                     ],
//                   ),
//                   // Bill To Section
//                   pw.Column(
//                     crossAxisAlignment: pw.CrossAxisAlignment.start,
//                     children: [
//                       pw.Text("Bill To",
//                           style: pw.TextStyle(
//                               fontSize: 12, fontWeight: pw.FontWeight.bold)),
//                       pw.SizedBox(height: 4),
//                       pw.Text(clientName,
//                           style: const pw.TextStyle(fontSize: 12)),
//                       pw.SizedBox(height: 4),
//                       pw.Text(clientEmail,
//                           style: const pw.TextStyle(fontSize: 12)),
//                     ],
//                   ),
//                 ],
//               ),
//               pw.SizedBox(height: 12),
//               pw.Divider(thickness: 1),

//               // Table Header
//               pw.Container(
//                 color: PdfColors.blue50,
//                 padding:
//                     const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 6),
//                 child: pw.Row(
//                   mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//                   children: [
//                     pw.Expanded(
//                         child: pw.Text("Description",
//                             textAlign: pw.TextAlign.center,
//                             style:
//                                 pw.TextStyle(fontWeight: pw.FontWeight.bold))),
//                     pw.Expanded(
//                         child: pw.Text("Total Price",
//                             textAlign: pw.TextAlign.center,
//                             style:
//                                 pw.TextStyle(fontWeight: pw.FontWeight.bold))),
//                     pw.Expanded(
//                         child: pw.Text("Advance Paid",
//                             textAlign: pw.TextAlign.center,
//                             style:
//                                 pw.TextStyle(fontWeight: pw.FontWeight.bold))),
//                     pw.Expanded(
//                         child: pw.Text("Remaining Amount",
//                             textAlign: pw.TextAlign.center,
//                             style:
//                                 pw.TextStyle(fontWeight: pw.FontWeight.bold))),
//                   ],
//                 ),
//               ),

//               // Table Data
//               ...invoice.items.map((item) {
//                 return pw.Container(
//                   padding:
//                       const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 6),
//                   child: pw.Row(
//                     mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//                     children: [
//                       pw.Expanded(
//                           child: pw.Text(item['desc']['value'],
//                               textAlign: pw.TextAlign.center)),
//                       pw.Expanded(
//                           child: pw.Text(item['totalPrice']['value'].toString(),
//                               textAlign: pw.TextAlign.center)),
//                       pw.Expanded(
//                           child: pw.Text(
//                               item['advancedPaid']['value'].toString(),
//                               textAlign: pw.TextAlign.center)),
//                       pw.Expanded(
//                           child: pw.Text(
//                               item['remaningAmount']['value'].toString(),
//                               textAlign: pw.TextAlign.center)),
//                     ],
//                   ),
//                 );
//               }).toList(),

//               pw.Divider(thickness: 1),
//               pw.SizedBox(height: 12),

//               // Summary Section
//               pw.Container(
//                 padding: const pw.EdgeInsets.all(12),
//                 decoration: pw.BoxDecoration(
//                   color: PdfColors.blue50,
//                   borderRadius: pw.BorderRadius.circular(6),
//                 ),
//                 child: pw.Column(
//                   crossAxisAlignment: pw.CrossAxisAlignment.end,
//                   children: [
//                     _buildSummaryRow(
//                         "Subtotal", invoice.subtotal.toStringAsFixed(2)),
//                     _buildSummaryRow(
//                         "Tax (0%)", invoice.tax.toStringAsFixed(2)),
//                     _buildSummaryRow("Total", invoice.total.toStringAsFixed(2),
//                         isBold: true),
//                     _buildSummaryRow(
//                         "Balance Due", invoice.balanceDue.toStringAsFixed(2),
//                         isBold: true),
//                   ],
//                 ),
//               ),
//             ],
//           );
//         },
//       ),
//     );

//     final directory = await getApplicationDocumentsDirectory();
//     final file = File('${directory.path}/invoice_${invoice.invoiceNumber}.pdf');
//     await file.writeAsBytes(await pdf.save());

//     return file;
//   }

// // Helper function to build summary rows
//   pw.Widget _buildSummaryRow(String title, String value,
//       {bool isBold = false}) {
//     return pw.Padding(
//       padding: const pw.EdgeInsets.symmetric(vertical: 4),
//       child: pw.Row(
//         mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//         children: [
//           pw.Text(title,
//               style:
//                   pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
//           pw.Text(value,
//               style: pw.TextStyle(
//                 fontSize: 12,
//                 fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
//               )),
//         ],
//       ),
//     );
//   }

//   // ✅ **Toast Messages**
//   void showToast(String message, {bool isSuccess = false}) {
//     Fluttertoast.showToast(
//       msg: message,
//       toastLength: Toast.LENGTH_SHORT,
//       gravity: ToastGravity.BOTTOM,
//       backgroundColor:
//           isSuccess ? const Color(0xFF4CAF50) : const Color(0xFFD32F2F),
//       textColor: Colors.white,
//       fontSize: 16.0,
//     );
//   }
// }

import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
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

        showToast("Client fetched successfully!", isSuccess: true);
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
            for (var orderDoc in orderSnapshot.docs) {
              String dueDate = orderDoc['dueDate'] ?? 'No Date';

              clients.add({
                'name': doc['name'] ?? 'Unknown',
                'phone': doc['phone'] ?? '',
                'clientId': doc.id,
                'dueDate': dueDate,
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

  Future<File> generateInvoicePdf(
      InvoiceModel invoice, String clientEmail, String clientName) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                "Invoice",
                style:
                    pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 20),
              ...invoice.items.map((item) {
                return pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(item['desc']['value']),
                    pw.Text(item['totalPrice']['value'].toString()),
                    pw.Text(item['advancedPaid']['value'].toString()),
                    pw.Text(item['remaningAmount']['value'].toString()),
                  ],
                );
              }).toList(),
              pw.SizedBox(height: 20),
              _buildSummaryRow(
                "Subtotal",
                invoice.subtotal.toStringAsFixed(2),
              ),
              _buildSummaryRow(
                "Tax",
                invoice.tax.toStringAsFixed(2),
              ),
              _buildSummaryRow(
                "Total",
                invoice.total.toStringAsFixed(2),
                isBold: true,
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
