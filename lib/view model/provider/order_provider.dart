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
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tailor_managment_system/model/order_model.dart';
import 'package:tailor_managment_system/view%20model/services/order_service.dart';

class OrderProvider with ChangeNotifier {
  final OrderService _orderService = OrderService();
  List<OrderModel> _orders = [];
  bool _isLoading = false;

  List<OrderModel> get orders => _orders;
  bool get isLoading => _isLoading;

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
    List<OrderModel> completedOrders =
        _orders.where((order) => order.status == "Completed").toList();

    // Sorting to show the most recently completed order at the top
    completedOrders
        .sort((a, b) => _parseDate(b.dueDate).compareTo(_parseDate(a.dueDate)));

    print("✅ Completed Orders Found: ${completedOrders.length}");
    return completedOrders;
  }

  // ── New Dashboard-friendly getters ──────────────────────────────────────

  /// Orders that have been received but not yet started ("Received" status).
  List<OrderModel> getPendingOrders() {
    return _orders
        .where((o) =>
            o.status == "Received" || o.status.toLowerCase() == "pending")
        .toList();
  }

  /// Orders currently being worked on ("Active" / "Stitching" status).
  List<OrderModel> getInProgressOrders() {
    return _orders
        .where((o) =>
            o.status == "Active" ||
            o.status == "Stitching" ||
            o.status.toLowerCase() == "in progress")
        .toList();
  }

  /// Orders that are ready to hand to the customer ("Ready" / "Ready for Delivery" status).
  List<OrderModel> getReadyForDeliveryOrders() {
    return _orders
        .where((o) =>
            o.status == "Ready" ||
            o.status.toLowerCase() == "ready for delivery")
        .toList();
  }

  /// Orders whose dueDate is today (any status except Completed).
  List<OrderModel> getTodayDeliveries() {
    final today = DateUtils.dateOnly(DateTime.now());
    return _orders.where((o) {
      if (o.status == "Completed") return false;
      final d = _parseDateOrNull(o.dueDate);
      if (d == null) return false;
      return DateUtils.dateOnly(d) == today;
    }).toList();
  }

  // ── KPI helpers ─────────────────────────────────────────────────────────

  int get totalOrdersCount => _orders.length;
  int get pendingOrdersCount => getPendingOrders().length;
  int get inProgressOrdersCount => getInProgressOrders().length;
  int get completedOrdersCount => getCompletedOrders().length;
  int get todayDeliveriesCount => getTodayDeliveries().length;

  // ── Update / Delete ──────────────────────────────────────────────────────

  ///
// Update Order Status to 'Completed'
  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    try {
      print(
          "🔄 Updating order status in Firebase: OrderID = $orderId, NewStatus = $newStatus");

      // Ensure we are using the correct Firebase key, not orderNumber
      await _orderService.updateOrderStatus(orderId, newStatus);
      // Find the order by orderId (Firebase key) and update its status locally
      final index = _orders.indexWhere((order) => order.orderId == orderId);

      if (index != -1) {
        _orders[index] = _orders[index].copyWith(status: newStatus);
        notifyListeners(); // Notify UI about the change

        print(
            "✅ Order status updated locally: ${_orders[index].orderId} -> ${_orders[index].status}");
      } else {
        print("⚠️ Order not found locally. Fetching latest orders...");
        await fetchOrders(); // Refetch all orders in case of missing updates
      }
    } catch (e) {
      print("❌ Error updating order status in Provider: $e");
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
