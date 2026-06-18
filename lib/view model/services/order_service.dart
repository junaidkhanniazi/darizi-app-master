import 'dart:async';
import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart'; // Firestore import
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:tailor_managment_system/core/assets/colors/color_assets.dart';
import 'package:tailor_managment_system/core/constant/order_status.dart';
import 'package:tailor_managment_system/model/order_model.dart';

class OrderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Real-time stream of every order belonging to the logged-in shop.
  ///
  /// Orders live in nested subcollections (`clients/{clientId}/orders`) and
  /// carry no `userId`, so we can't use a single collectionGroup query. Instead
  /// we listen to the shop's `clients` query and fan out a child listener per
  /// client's `orders` subcollection, merging them into one live list. Adding a
  /// customer, an order, or changing an order status all push a new emission —
  /// no app restart, no manual refetch.
  Stream<List<OrderModel>> watchOrders() {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return Stream.value(const <OrderModel>[]);
    final String userId = currentUser.uid;

    final controller = StreamController<List<OrderModel>>();
    final Map<String, List<OrderModel>> ordersByClient = {};
    final Map<String, StreamSubscription> orderSubs = {};
    StreamSubscription? clientSub;

    void emit() {
      if (controller.isClosed) return;
      final all = <OrderModel>[];
      for (final list in ordersByClient.values) {
        all.addAll(list);
      }
      controller.add(all);
    }

    clientSub = _firestore
        .collection('clients')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .listen((clientSnap) {
      final currentIds = clientSnap.docs.map((d) => d.id).toSet();

      // Drop listeners for customers that were removed.
      final removed =
          orderSubs.keys.where((id) => !currentIds.contains(id)).toList();
      for (final id in removed) {
        orderSubs.remove(id)?.cancel();
        ordersByClient.remove(id);
      }

      // Attach a listener for any newly-seen customer.
      for (final doc in clientSnap.docs) {
        final clientId = doc.id;
        if (orderSubs.containsKey(clientId)) continue;
        orderSubs[clientId] = _firestore
            .collection('clients')
            .doc(clientId)
            .collection('orders')
            .snapshots()
            .listen((orderSnap) {
          ordersByClient[clientId] = orderSnap.docs
              .map((d) => OrderModel.fromMap(d.data(), d.id))
              .toList();
          emit();
        }, onError: (_) {});
      }

      emit();
    }, onError: (e) {
      if (!controller.isClosed) controller.addError(e);
    });

    controller.onCancel = () async {
      await clientSub?.cancel();
      for (final s in orderSubs.values) {
        await s.cancel();
      }
      orderSubs.clear();
      ordersByClient.clear();
    };

    return controller.stream;
  }

  // Save Order to Firestore with Correct Status (Atomic Transaction)
  // Save Order to Firestore (Subcollection under Clients)
  Future<void> saveOrder(OrderModel order) async {
    try {
      // Status is a manual workflow value (Pending → Ready → Completed); it is
      // NOT derived from the due date. Lateness is a display concern computed
      // where needed, not a stored status.
      OrderModel updatedOrder =
          order.copyWith(status: OrderStatus.canonical(order.status));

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

// Update the status of an order in Firestore.
//
// IMPORTANT: an order lives under its OWN customer — `clients/{clientId}/orders/
// {orderId}`. The old version guessed the first client doc, so for any shop with
// more than one customer the write hit the wrong path and threw "Order not
// found" (a false failure, while the UI optimistically showed success). We now
// require the real [clientId] and write to the correct document.
//
// When an order becomes Completed we also settle the payment (advance = total,
// due = 0) so every downstream metric moves the balance from Outstanding to
// Collected automatically.
//
// Returns true on a successful, persisted update. Throwing/returning false lets
// the caller show accurate feedback instead of this layer toasting blindly.
  Future<bool> updateOrderStatus(
      String clientId, String orderId, String newStatus) async {
    if (clientId.isEmpty || orderId.isEmpty) return false;

    final orderRef = _firestore
        .collection('clients')
        .doc(clientId)
        .collection('orders')
        .doc(orderId);

    await _firestore.runTransaction((transaction) async {
      final snap = await transaction.get(orderRef);
      if (!snap.exists) {
        throw Exception("Order not found at clients/$clientId/orders/$orderId");
      }

      final data = <String, dynamic>{'status': newStatus};
      if (newStatus == 'Completed') {
        final total = (snap.data()?['totalAmount'] ?? 0).toDouble();
        data['advancedAmount'] = total;
        data['dueAmount'] = 0;
      }
      transaction.update(orderRef, data);
    });

    return true;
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
