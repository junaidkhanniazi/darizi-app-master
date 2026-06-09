import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart'; // Firestore import
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/model/order_model.dart';

class OrderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Save Order to Firestore with Correct Status (Atomic Transaction)
  // Save Order to Firestore (Subcollection under Clients)
  Future<void> saveOrder(OrderModel order) async {
    try {
      String updatedStatus = _determineOrderStatus(order.dueDate, order.status);
      OrderModel updatedOrder = order.copyWith(status: updatedStatus);

      // Start a Firestore transaction for saving the order
      await _firestore.runTransaction((transaction) async {
        // Create a reference for the client document
        DocumentReference clientRef =
            _firestore.collection('clients').doc(updatedOrder.clientId);

        // Create a reference for the order in the orders subcollection under the client
        DocumentReference orderRef =
            clientRef.collection('orders').doc(updatedOrder.orderId);

        // Transactionally set the order data
        transaction.set(orderRef, updatedOrder.toMap());

        print("Saving order to Firestore: ${updatedOrder.toMap()}");
      });

      _showToast("Order saved successfully!", isSuccess: true);
    } catch (e) {
      _showToast("Error saving order: $e", isSuccess: false);
    }
  }

  // Fetch all orders from Firestore
  // Fetch all orders for the logged-in user
  Future<List<OrderModel>> fetchOrders() async {
    try {
      // Get the logged-in user's UID
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) return [];
      final String userId = currentUser.uid;

      // Fetch the client's documents for the logged-in user
      QuerySnapshot clientSnapshot = await _firestore
          .collection('clients')
          .where('userId',
              isEqualTo:
                  userId) // Assuming 'userId' links to the logged-in user
          .get();

      if (clientSnapshot.docs.isNotEmpty) {
        List<OrderModel> allOrders = [];

        // Iterate through each client document (if there are multiple documents)
        for (var clientDoc in clientSnapshot.docs) {
          String clientId =
              clientDoc.id; // Get clientId from each client document

          // Fetch the orders subcollection for each clientId
          QuerySnapshot orderSnapshot = await _firestore
              .collection('clients')
              .doc(clientId) // Reference the specific client document
              .collection('orders') // Fetch from the orders subcollection
              .get();

          if (orderSnapshot.docs.isNotEmpty) {
            List<OrderModel> orders = orderSnapshot.docs.map((doc) {
              return OrderModel.fromMap(
                  doc.data() as Map<String, dynamic>, doc.id);
            }).toList();

            allOrders.addAll(orders); // Add fetched orders to the list
          } else {
            print("No orders found for client $clientId.");
          }
        }

        print("✅ Total fetched orders: ${allOrders.length}");
        return allOrders;
      } else {
        print("No client found for user $userId.");
        return [];
      }
    } catch (e) {
      print("❌ Error fetching orders: $e");
      return [];
    }
  }

// Update the status of the order in Firestore (Subcollection under Clients)
  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    try {
      // Get the logged-in user's UID (used to find the associated clientId)
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) return;
      final String userId = currentUser.uid;

      // Fetch the client's document based on the logged-in user's UID
      QuerySnapshot clientSnapshot = await _firestore
          .collection('clients')
          .where('userId',
              isEqualTo:
                  userId) // Assuming 'userId' links to the logged-in user
          .get();

      if (clientSnapshot.docs.isNotEmpty) {
        // Assuming the user has only one client
        String clientId =
            clientSnapshot.docs.first.id; // Get the first clientId

        // Start a Firestore transaction for updating the order status
        await _firestore.runTransaction((transaction) async {
          // Reference the specific order document in the orders subcollection of the client
          DocumentReference orderRef = _firestore
              .collection('clients')
              .doc(clientId)
              .collection('orders')
              .doc(orderId);

          // Fetch the order document snapshot
          DocumentSnapshot orderSnapshot = await transaction.get(orderRef);

          if (orderSnapshot.exists) {
            // Update the order status within the transaction
            transaction.update(orderRef, {'status': newStatus});
            print(
                "✅ Order status updated successfully: $orderId -> $newStatus");
          } else {
            throw Exception("Order not found");
          }
        });

        _showToast("Order status updated successfully!", isSuccess: true);
      } else {
        throw Exception("Client not found for user $userId");
      }
    } catch (e) {
      _showToast("Error updating order status: $e", isSuccess: false);
    }
  }

// Fetch a single order and check its existence (using subcollection under clients)
  Future<void> checkSavedOrder(String orderId) async {
    try {
      // Get the logged-in user's UID (used to find the associated clientId)
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) return;
      final String userId = currentUser.uid;

      // Fetch the client's document based on the logged-in user's UID
      QuerySnapshot clientSnapshot = await _firestore
          .collection('clients')
          .where('userId',
              isEqualTo:
                  userId) // Assuming 'userId' links to the logged-in user
          .get();

      if (clientSnapshot.docs.isNotEmpty) {
        // Assuming the user has only one client (clientId)
        String clientId =
            clientSnapshot.docs.first.id; // Get the first clientId

        // Now, fetch the order from the orders subcollection under the client document
        DocumentSnapshot orderSnapshot = await _firestore
            .collection('clients')
            .doc(clientId) // Reference the client document
            .collection('orders') // Reference the orders subcollection
            .doc(orderId) // Reference the specific order document
            .get();

        if (orderSnapshot.exists) {
          // Print the fetched order data
          print("Stored Order in Firestore: ${orderSnapshot.data()}");
        } else {
          print("No data found for Order ID: $orderId");
        }
      } else {
        print("Client not found for user $userId");
      }
    } catch (e) {
      print("❌ Error fetching order: $e");
    }
  }

  // Delete an order (and any invoices tied to it) from the client's subcollection.
  Future<void> deleteOrder(String clientId, String orderId) async {
    try {
      await _firestore
          .collection('clients')
          .doc(clientId)
          .collection('orders')
          .doc(orderId)
          .delete();

      // Remove related invoices so they are not orphaned. Scoped by userId to
      // satisfy the security rules (and avoid touching other shops' invoices).
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        final invoices = await _firestore
            .collection('invoices')
            .where('userId', isEqualTo: uid)
            .where('orderId', isEqualTo: orderId)
            .get();
        for (final invoice in invoices.docs) {
          await invoice.reference.delete();
        }
      }

      _showToast("Order deleted successfully!", isSuccess: true);
    } catch (e) {
      _showToast("Error deleting order: $e", isSuccess: false);
      rethrow;
    }
  }

  // Determine Order Status Based on Due Date
  String _determineOrderStatus(String dueDate, String currentStatus) {
    DateTime now = DateTime.now();
    DateTime parsedDate = _parseDate(dueDate);

    if (currentStatus == "Completed") return "Completed";

    if (parsedDate.isBefore(now)) {
      return "Past Due";
    } else if (parsedDate.isAfter(now)) {
      return "Upcoming";
    } else {
      return "Active";
    }
  }

  // Parse Date from String
  DateTime _parseDate(String dateString) {
    try {
      return DateFormat("dd-MM-yyyy").parse(dateString);
    } catch (e) {
      return DateTime(2100);
    }
  }

  // Show Toast Message
  void _showToast(String message, {bool isSuccess = false}) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor:
          isSuccess ? const Color(0xFF4CAF50) : const Color(0xFFD32F2F),
      textColor: AppColors.textColor,
      fontSize: 16.0,
    );
  }
}
