// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:tailor_managment_system/model/order_model.dart';
// import 'package:tailor_managment_system/view%20model/services/order_service.dart';

// class OrderProvider with ChangeNotifier {
//   final OrderService _orderService = OrderService();
//   List<OrderModel> _orders = [];
//   bool _isLoading = false;

//   List<OrderModel> get orders => _orders;
//   bool get isLoading => _isLoading;

//   // Fetch Orders and Assign Correct Status
//   Future<void> fetchOrders() async {
//     _isLoading = true;
//     notifyListeners();

//     try {
//       _orders = await _orderService.fetchOrders();

//       print("✅ Orders List After Fetch:");
//       for (var order in _orders) {
//         print(
//             "Order: ${order.userName}, Status: '${order.status}', DueDate: ${order.dueDate}, OrderID: ${order.orderId}");
//       }

//       _isLoading = false;
//       notifyListeners();
//     } catch (e) {
//       print("❌ Error fetching orders: $e");
//       _isLoading = false;
//       notifyListeners();
//     }
//   }

//   // Get Active Orders (Includes "Active", "Upcoming", and "Past Due")
//   List<OrderModel> getActiveOrders() {
//     List<OrderModel> activeOrders = _orders
//         .where((order) =>
//             order.status == "Active" ||
//             order.status ==
//                 "Received" || // Ensure "Received" is considered active
//             order.status == "Upcoming" ||
//             order.status == "Past Due")
//         .toList();

//     print("🟢 Active Orders (${activeOrders.length}):");
//     for (var order in activeOrders) {
//       print(
//           "Order: ${order.userName}, Status: '${order.status}', DueDate: ${order.dueDate}");
//     }

//     return activeOrders;
//   }

//   // Get Past Due Orders
//   List<OrderModel> getPastDueOrders() {
//     DateTime now = DateTime.now();

//     List<OrderModel> pastDueOrders = _orders.where((order) {
//       DateTime parsedDate = _parseDate(order.dueDate);
//       bool isPastDue = parsedDate.isBefore(now) && order.status != "Completed";

//       print(
//           "🔴 Checking Order: ${order.userName}, DueDate: ${order.dueDate}, Parsed: $parsedDate, isPastDue: $isPastDue");

//       return isPastDue;
//     }).toList();

//     // Sorting so that the latest past due order appears first
//     pastDueOrders
//         .sort((a, b) => _parseDate(b.dueDate).compareTo(_parseDate(a.dueDate)));

//     print("🔴 Past Due Orders Found: ${pastDueOrders.length}");
//     return pastDueOrders;
//   }

//   // Get Upcoming Orders
//   List<OrderModel> getUpcomingOrders() {
//     DateTime now = DateTime.now();

//     List<OrderModel> upcomingOrders = _orders.where((order) {
//       DateTime parsedDate = _parseDate(order.dueDate);
//       bool isUpcoming = parsedDate.isAfter(now) && order.status != "Completed";

//       print(
//           " Checking Order: ${order.userName}, DueDate: ${order.dueDate}, Parsed: $parsedDate, isUpcoming: $isUpcoming");

//       return isUpcoming;
//     }).toList();

//     // Sorting to ensure the closest upcoming due date is at the top
//     upcomingOrders
//         .sort((a, b) => _parseDate(a.dueDate).compareTo(_parseDate(b.dueDate)));

//     print(" Upcoming Orders Found: ${upcomingOrders.length}");
//     return upcomingOrders;
//   }

//   // Get Completed Orders
//   List<OrderModel> getCompletedOrders() {
//     List<OrderModel> completedOrders =
//         _orders.where((order) => order.status == "Completed").toList();

//     // Sorting to show the most recently completed order at the top
//     completedOrders
//         .sort((a, b) => _parseDate(b.dueDate).compareTo(_parseDate(a.dueDate)));

//     print("✅ Completed Orders Found: ${completedOrders.length}");
//     return completedOrders;
//   }

//   ///
// // Update Order Status to 'Completed'
//   Future<void> updateOrderStatus(String orderId, String newStatus) async {
//     try {
//       print(
//           "🔄 Updating order status in Firebase: OrderID = $orderId, NewStatus = $newStatus");

//       // Ensure we are using the correct Firebase key, not orderNumber
//       await _orderService.updateOrderStatus(orderId, newStatus);
//       // Find the order by orderId (Firebase key) and update its status locally
//       final index = _orders.indexWhere((order) => order.orderId == orderId);

//       if (index != -1) {
//         _orders[index] = _orders[index].copyWith(status: newStatus);
//         notifyListeners(); // Notify UI about the change

//         print(
//             "✅ Order status updated locally: ${_orders[index].orderId} -> ${_orders[index].status}");
//       } else {
//         print("⚠️ Order not found locally. Fetching latest orders...");
//         await fetchOrders(); // Refetch all orders in case of missing updates
//       }
//     } catch (e) {
//       print("❌ Error updating order status in Provider: $e");
//     }
//   }

//   // Delete Order and Reflect in UI
//   Future<void> deleteOrder(OrderModel order) async {
//     try {
//       await _orderService.deleteOrder(order.clientId, order.orderId);
//       _orders.removeWhere((o) => o.orderId == order.orderId);
//       notifyListeners(); // Reflect changes instantly in UI
//     } catch (e) {
//       print("❌ Error deleting order in Provider: $e");
//       rethrow;
//     }
//   }

//   // Parse Due Date from String to DateTime
//   DateTime _parseDate(String dateString) {
//     try {
//       return DateFormat("dd-MM-yyyy").parse(dateString);
//     } catch (e) {
//       return DateTime(2100); // Default for invalid dates
//     }
//   }
// }
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tailor_managment_system/core/constant/order_status.dart';
import 'package:tailor_managment_system/model/order_model.dart';
import 'package:tailor_managment_system/view%20model/services/order_service.dart';

class OrderProvider with ChangeNotifier {
  final OrderService _orderService = OrderService();
  List<OrderModel> _orders = [];
  bool _isLoading = false;

  List<OrderModel> get orders => _orders;
  bool get isLoading => _isLoading;

  // ── Real-time binding ──────────────────────────────────────────────────────
  StreamSubscription<List<OrderModel>>? _sub;
  bool _bound = false;
  String? _boundUid;

  /// Start (or re-start, after a user switch) the live orders stream. Idempotent
  /// — safe to call from every screen's initState. Once bound, creating a
  /// customer/order or changing an order status updates the UI with no restart.
  ///
  /// Pass [force] to tear down and resubscribe even when already bound to the
  /// same user. Firestore snapshot streams terminate on a transient error, so a
  /// forced rebind is how we heal a silently-dead stream (and immediately pull a
  /// fresh snapshot) without an app restart.
  void bind({bool force = false}) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (!force && _bound && _boundUid == uid) return;
    _sub?.cancel();
    _bound = true;
    _boundUid = uid;
    _isLoading = true;
    notifyListeners();
    _sub = _orderService.watchOrders().listen(
      (orders) {
        _orders = orders;
        _isLoading = false;
        notifyListeners();
      },
      onError: (_) {
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Force a full re-sync. Used by pull-to-refresh and right after creating an
  /// order so the new order shows immediately.
  ///
  /// Belt-and-suspenders: we FIRST re-establish the live stream (heals a stream
  /// that silently died on a transient Firestore error), then do a definitive
  /// one-shot [fetchOrders] read. The one-shot read is the same query a fresh
  /// app launch uses, so it is guaranteed to surface just-created orders even if
  /// the fan-out stream missed the emission — no app restart needed.
  Future<void> refresh() async {
    bind(force: true);
    await fetchOrders();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  // Fetch Orders and Assign Correct Status
  Future<void> fetchOrders() async {
    _isLoading = true;
    notifyListeners();

    try {
      _orders = await _orderService.fetchOrders();

      print("✅ Orders List After Fetch:");
      for (var order in _orders) {
        print(
            "Order: ${order.userName}, Status: '${order.status}', DueDate: ${order.dueDate}, OrderID: ${order.orderId}");
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print("❌ Error fetching orders: $e");
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get Active Orders (Includes "Active", "Upcoming", and "Past Due")
  List<OrderModel> getActiveOrders() {
    List<OrderModel> activeOrders = _orders
        .where((order) =>
            order.status == "Active" ||
            order.status ==
                "Received" || // Ensure "Received" is considered active
            order.status == "Upcoming" ||
            order.status == "Past Due")
        .toList();

    print("🟢 Active Orders (${activeOrders.length}):");
    for (var order in activeOrders) {
      print(
          "Order: ${order.userName}, Status: '${order.status}', DueDate: ${order.dueDate}");
    }

    return activeOrders;
  }

  // Get Past Due Orders
  List<OrderModel> getPastDueOrders() {
    DateTime now = DateTime.now();

    List<OrderModel> pastDueOrders = _orders.where((order) {
      DateTime parsedDate = _parseDate(order.dueDate);
      bool isPastDue = parsedDate.isBefore(now) && order.status != "Completed";

      print(
          "🔴 Checking Order: ${order.userName}, DueDate: ${order.dueDate}, Parsed: $parsedDate, isPastDue: $isPastDue");

      return isPastDue;
    }).toList();

    // Sorting so that the latest past due order appears first
    pastDueOrders
        .sort((a, b) => _parseDate(b.dueDate).compareTo(_parseDate(a.dueDate)));

    print("🔴 Past Due Orders Found: ${pastDueOrders.length}");
    return pastDueOrders;
  }

  // Get Upcoming Orders
  List<OrderModel> getUpcomingOrders() {
    DateTime now = DateTime.now();

    List<OrderModel> upcomingOrders = _orders.where((order) {
      DateTime parsedDate = _parseDate(order.dueDate);
      bool isUpcoming = parsedDate.isAfter(now) && order.status != "Completed";

      print(
          " Checking Order: ${order.userName}, DueDate: ${order.dueDate}, Parsed: $parsedDate, isUpcoming: $isUpcoming");

      return isUpcoming;
    }).toList();

    // Sorting to ensure the closest upcoming due date is at the top
    upcomingOrders
        .sort((a, b) => _parseDate(a.dueDate).compareTo(_parseDate(b.dueDate)));

    print(" Upcoming Orders Found: ${upcomingOrders.length}");
    return upcomingOrders;
  }

  // Get Completed Orders
  List<OrderModel> getCompletedOrders() {
    final completedOrders =
        _orders.where((o) => OrderStatus.isCompleted(o.status)).toList();
    completedOrders
        .sort((a, b) => _parseDate(b.dueDate).compareTo(_parseDate(a.dueDate)));
    return completedOrders;
  }

  // ── Workflow getters (canonical: Pending → Ready → Completed) ─────────────

  /// Orders still being worked on (everything not Ready or Completed).
  List<OrderModel> getPendingOrders() =>
      _orders.where((o) => OrderStatus.isPending(o.status)).toList();

  /// Orders finished and ready for pickup/delivery.
  List<OrderModel> getReadyOrders() =>
      _orders.where((o) => OrderStatus.isReady(o.status)).toList();

  /// Orders whose dueDate is today (any status except Completed).
  List<OrderModel> getTodayDeliveries() {
    final today = DateUtils.dateOnly(DateTime.now());
    return _orders.where((o) {
      if (OrderStatus.isCompleted(o.status)) return false;
      final d = _parseDateOrNull(o.dueDate);
      if (d == null) return false;
      return DateUtils.dateOnly(d) == today;
    }).toList();
  }

  // ── KPI helpers ─────────────────────────────────────────────────────────

  int get totalOrdersCount => _orders.length;
  int get pendingOrdersCount => getPendingOrders().length;
  int get readyOrdersCount => getReadyOrders().length;
  int get completedOrdersCount => getCompletedOrders().length;
  int get todayDeliveriesCount => getTodayDeliveries().length;

  // ── Update / Delete ──────────────────────────────────────────────────────

  /// Updates an order's status under its OWN customer (clientId is required so
  /// the write hits the right document). Returns true only when the change is
  /// actually persisted, so callers show accurate success/error feedback.
  ///
  /// The optimistic local edit keeps the UI snappy; the live stream reconciles.
  Future<bool> updateOrderStatus(
      String clientId, String orderId, String newStatus) async {
    try {
      final ok =
          await _orderService.updateOrderStatus(clientId, orderId, newStatus);
      if (!ok) return false;

      final index = _orders.indexWhere((o) => o.orderId == orderId);
      if (index != -1) {
        var updated = _orders[index].copyWith(status: newStatus);
        // Completion settles the balance (handover = paid in full).
        if (newStatus == OrderStatus.completed) {
          updated = updated.copyWith(
              advancedAmount: updated.totalAmount, dueAmount: 0);
        }
        _orders[index] = updated;
        notifyListeners();
      }
      return true;
    } catch (e) {
      print("❌ Error updating order status in Provider: $e");
      return false;
    }
  }

  // Delete Order and Reflect in UI
  Future<void> deleteOrder(OrderModel order) async {
    try {
      await _orderService.deleteOrder(order.clientId, order.orderId);
      _orders.removeWhere((o) => o.orderId == order.orderId);
      notifyListeners(); // Reflect changes instantly in UI
    } catch (e) {
      print("❌ Error deleting order in Provider: $e");
      rethrow;
    }
  }

  // Parse Due Date from String to DateTime
  DateTime _parseDate(String dateString) {
    try {
      return DateFormat("dd-MM-yyyy").parse(dateString);
    } catch (e) {
      return DateTime(2100); // Default for invalid dates
    }
  }

  DateTime? _parseDateOrNull(String dateString) {
    try {
      return DateFormat("dd-MM-yyyy").parse(dateString);
    } catch (_) {
      return null;
    }
  }
}
