import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:tailor_managment_system/core/utils/app_error.dart';
import 'package:tailor_managment_system/model/order_model.dart';
import 'package:tailor_managment_system/model/subscription_model.dart';
import 'package:tailor_managment_system/model/user_model.dart';
import 'package:tailor_managment_system/model/user_subscription_model.dart';
import 'package:tailor_managment_system/view%20model/provider/admin_provider.dart';

/// Aggregated business stats for a single shop owner (admin client profile).
class ClientProfileStats {
  final int customers;
  final int orders;
  final double revenue;
  final double collected;
  final double outstanding;
  final Map<String, int> statusCounts;
  final List<OrderModel> recentOrders;
  final String? currentPlanName;
  final String? currentPlanPrice;
  final String? currentStatus;

  ClientProfileStats({
    this.customers = 0,
    this.orders = 0,
    this.revenue = 0,
    this.collected = 0,
    this.outstanding = 0,
    this.statusCounts = const {},
    this.recentOrders = const [],
    this.currentPlanName,
    this.currentPlanPrice,
    this.currentStatus,
  });
}

class AdminServices {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<int> fetchTotalUsers() async {
    try {
      QuerySnapshot users = await _firestore
          .collection('users')
          .where('role', isNotEqualTo: 'admin')
          .get();
      return users.size;
    } catch (e) {
      print("❌ Error fetching total users: $e");
      return 0;
    }
  }

  Future<List<Client>> fetchUsers() async {
    try {
      QuerySnapshot users = await _firestore
          .collection('users')
          .where('role', isNotEqualTo: 'admin')
          .get();

      return users.docs.map((doc) => Client.fromFirestore(doc)).toList();
    } catch (e) {
      print("❌ Error fetching users: $e");
      return [];
    }
  }

  Future<void> backupUserData(String userId) async {
    try {
      // Reference to the user's backup document
      var userBackupRef = _firestore.collection('backups').doc(userId);

      // Fetch user document
      var userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) throw const AppException("User not found.");

      // Save user data under backups/{userId}/user
      await userBackupRef.set(userDoc.data()!);

      // Fetch all clients related to the user
      var clientsSnapshot = await _firestore
          .collection('clients')
          .where('userId', isEqualTo: userId)
          .get();

      for (var clientDoc in clientsSnapshot.docs) {
        String clientId = clientDoc.id;
        var clientBackupRef = userBackupRef.collection('clients').doc(clientId);

        // Save client data under backups/{userId}/clients/{clientId}
        await clientBackupRef.set(clientDoc.data());

        // Fetch orders under this client (subcollection)
        var ordersSnapshot = await _firestore
            .collection('clients')
            .doc(clientId)
            .collection('orders')
            .get();

        for (var orderDoc in ordersSnapshot.docs) {
          String orderId = orderDoc.id;

          // Save order under backups/{userId}/clients/{clientId}/orders/{orderId}
          await clientBackupRef
              .collection('orders')
              .doc(orderId)
              .set(orderDoc.data());
        }

        // Fetch invoices under this client (subcollection)
        var invoicesSnapshot = await _firestore
            .collection('clients')
            .doc(clientId)
            .collection('invoices')
            .get();

        for (var invoiceDoc in invoicesSnapshot.docs) {
          String invoiceId = invoiceDoc.id;

          // Save invoice under backups/{userId}/clients/{clientId}/invoices/{invoiceId}
          await clientBackupRef
              .collection('invoices')
              .doc(invoiceId)
              .set(invoiceDoc.data());
        }
      }

      print("Backup successful for user: $userId");
    } catch (e) {
      print("Error during backup: $e");
    }
  }

  Future<void> deleteUserData(String userId) async {
    try {
      // ✅ Step 1: Delete all user subscriptions
      var subscriptionsSnapshot = await _firestore
          .collection('user_subscriptions')
          .where('user_id', isEqualTo: userId)
          .get();

      for (var subscriptionDoc in subscriptionsSnapshot.docs) {
        await _firestore
            .collection('user_subscriptions')
            .doc(subscriptionDoc.id)
            .delete();
      }

      // ✅ Step 2: Delete all clients associated with the user
      var clientsSnapshot = await _firestore
          .collection('clients')
          .where('userId', isEqualTo: userId)
          .get();

      for (var clientDoc in clientsSnapshot.docs) {
        String clientId = clientDoc.id;

        // Fetch all orders under this client
        var ordersSnapshot = await _firestore
            .collection('clients')
            .doc(clientId)
            .collection('orders')
            .get();

        for (var orderDoc in ordersSnapshot.docs) {
          String orderId = orderDoc.id;

          // Delete invoices related to this order
          var invoicesSnapshot = await _firestore
              .collection('invoices')
              .where('orderId', isEqualTo: orderId)
              .get();

          for (var invoiceDoc in invoicesSnapshot.docs) {
            await _firestore.collection('invoices').doc(invoiceDoc.id).delete();
          }

          // Delete order document
          await _firestore
              .collection('clients')
              .doc(clientId)
              .collection('orders')
              .doc(orderId)
              .delete();
        }

        // Delete the measurements subcollection (Firestore does NOT auto-delete
        // subcollections, so these would otherwise be orphaned forever).
        var measurementsSnapshot = await _firestore
            .collection('clients')
            .doc(clientId)
            .collection('measurements')
            .get();

        for (var measurementDoc in measurementsSnapshot.docs) {
          await measurementDoc.reference.delete();
        }

        // Delete client document
        await _firestore.collection('clients').doc(clientId).delete();
      }

      // ✅ Step 3: Delete user document from Firestore
      await _firestore.collection('users').doc(userId).delete();

      // ✅ Step 4: Delete the user from Firebase Authentication
      await _deleteUserFromAuth(userId);

      print(
          "User, subscriptions, and all associated data deleted successfully: $userId");
    } catch (e) {
      print("Error during deletion: $e");
    }
  }

// ✅ Function to delete the user from Firebase Authentication
  Future<void> _deleteUserFromAuth(String userId) async {
    try {
      User? user = _auth.currentUser;

      if (user != null && user.uid == userId) {
        await user.delete(); // Delete the currently authenticated user
        print("User deleted from Authentication: $userId");
      } else {
        print("User not authenticated or doesn't match.");
      }
    } catch (e) {
      print("Error deleting user from Authentication: $e");
    }
  }

  Future<List<SubscriptionModel>> fetchSubscriptions({String? userId}) async {
    try {
      // Only consider a user's existing subscription when a real userId is
      // given (signup flow). The Admin screen calls this with userId == null —
      // it must NEVER strip the Free plan, and a `where('user_id', ==, null)`
      // query would behave unexpectedly, so we skip it entirely.
      bool hasActiveSubscription = false;
      if (userId != null) {
        final userSubscriptionSnapshot = await _firestore
            .collection('user_subscriptions')
            .where('user_id', isEqualTo: userId)
            .get();
        hasActiveSubscription = userSubscriptionSnapshot.docs.isNotEmpty;
      }

      // Plain get (server-first) instead of orderBy('planPrice'): a Firestore
      // orderBy silently EXCLUDES any plan doc missing that field, so we read
      // all docs and sort numerically in memory.
      QuerySnapshot subscriptionSnapshot;
      try {
        subscriptionSnapshot = await _firestore
            .collection('subscriptions')
            .get(const GetOptions(source: Source.server));
      } catch (_) {
        subscriptionSnapshot =
            await _firestore.collection('subscriptions').get();
      }

      if (subscriptionSnapshot.docs.isEmpty) {
        print("📄 No subscriptions found.");
        return [];
      }

      List<SubscriptionModel> subscriptions = subscriptionSnapshot.docs
          .map((doc) => SubscriptionModel.fromMap(
              doc.data() as Map<String, dynamic>, doc.id))
          .toList();

      // Numeric sort by price (planPrice is stored as a String).
      subscriptions.sort((a, b) => (double.tryParse(a.planPrice) ?? 0)
          .compareTo(double.tryParse(b.planPrice) ?? 0));

      // Hide the Free plan only for a user who already has an active plan.
      if (hasActiveSubscription) {
        subscriptions.removeWhere(
            (subscription) => subscription.planName.toLowerCase() == 'free');
      }

      return subscriptions;
    } catch (e) {
      print("❌ Error fetching subscriptions: $e");
      return [];
    }
  }

  Future<void> deleteSubscription(String subscriptionId) async {
    // Guard against orphaning users: refuse to delete a plan that any
    // user_subscription still references. (Errors propagate to the provider,
    // which surfaces them as a toast.)
    final inUse = await _firestore
        .collection('user_subscriptions')
        .where('subscription_id', isEqualTo: subscriptionId)
        .limit(1)
        .get();
    if (inUse.docs.isNotEmpty) {
      throw const AppException(
          "This plan is still assigned to one or more users and cannot be deleted.");
    }

    await _firestore.collection('subscriptions').doc(subscriptionId).delete();
    print("✅ Subscription deleted successfully.");
  }

  // Fetch all user subscriptions
  Future<List<UserSubscriptionModel>> fetchAllSubscriptions() async {
    try {
      List<UserSubscriptionModel> allSubscriptions = [];

      QuerySnapshot subscriptionSnapshot =
          await _firestore.collection('user_subscriptions').get();

      for (var doc in subscriptionSnapshot.docs) {
        print("🔥 Raw Firestore Data: ${doc.data()}");

        try {
          UserSubscriptionModel userSubscription =
              UserSubscriptionModel.fromMap(
                  doc.data() as Map<String, dynamic>, doc.id);
          allSubscriptions.add(userSubscription);
        } catch (e) {
          print("❌ Error parsing subscription ${doc.id}: $e");
        }
      }

      return allSubscriptions;
    } catch (e) {
      print("❌ Error fetching subscriptions: $e");
      return [];
    }
  }

  // Fetch user details by user_id
  Future<UserModel?> fetchUserById(String userId) async {
    try {
      DocumentSnapshot userSnapshot =
          await _firestore.collection('users').doc(userId).get();

      if (userSnapshot.exists) {
        return UserModel.fromJson(userSnapshot.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print("❌ Error fetching user: $e");
      return null;
    }
  }

  // Fetch subscription details by subscription_id
  Future<SubscriptionModel?> fetchSubscriptionById(
      String subscriptionId) async {
    try {
      DocumentSnapshot subscriptionSnapshot = await _firestore
          .collection('subscriptions')
          .doc(subscriptionId)
          .get();

      if (subscriptionSnapshot.exists) {
        return SubscriptionModel.fromMap(
            subscriptionSnapshot.data() as Map<String, dynamic>,
            subscriptionSnapshot.id);
      }
      return null;
    } catch (e) {
      print("❌ Error fetching subscription: $e");
      return null;
    }
  }

  Future<List<SubscriptionModel>> getSubscriptions() async {
    try {
      print("📢 Fetching subscriptions from Firestore...");
      QuerySnapshot<Map<String, dynamic>> subscriptionSnapshot;
      try {
        // Force a fresh read from the server so plan edits show up immediately
        // (Firestore's offline cache can otherwise serve stale plans).
        subscriptionSnapshot = await _firestore
            .collection('subscriptions')
            .get(const GetOptions(source: Source.server));
      } catch (_) {
        // Offline fallback: use the local cache.
        subscriptionSnapshot =
            await _firestore.collection('subscriptions').get();
      }

      if (subscriptionSnapshot.docs.isEmpty) {
        print("⚠️ No subscriptions found in Firestore.");
        return [];
      }

      List<SubscriptionModel> subscriptions = subscriptionSnapshot.docs
          .map((doc) => SubscriptionModel.fromMap(doc.data(), doc.id))
          .toList();

      // Sort by NUMERIC price — planPrice is a String, so a Firestore
      // orderBy('planPrice') sorts "1000" before "500" lexicographically.
      subscriptions.sort((a, b) => (double.tryParse(a.planPrice) ?? 0)
          .compareTo(double.tryParse(b.planPrice) ?? 0));

      return subscriptions;
    } catch (e) {
      print("❌ Error fetching subscriptions: $e");
      return [];
    }
  }

  /// Aggregate a shop owner's business stats for the admin client profile:
  /// customer count, order count, revenue/collected/outstanding, status mix,
  /// recent orders, and their current subscription.
  Future<ClientProfileStats> fetchClientProfileStats(String userId) async {
    try {
      final clientsSnap = await _firestore
          .collection('clients')
          .where('userId', isEqualTo: userId)
          .get();

      int orderCount = 0;
      double revenue = 0, collected = 0, outstanding = 0;
      final Map<String, int> statusCounts = {};
      final List<OrderModel> allOrders = [];

      for (final c in clientsSnap.docs) {
        final ordersSnap = await c.reference.collection('orders').get();
        for (final od in ordersSnap.docs) {
          final m = od.data();
          orderCount++;
          revenue += (m['totalAmount'] ?? 0).toDouble();
          collected += (m['advancedAmount'] ?? 0).toDouble();
          outstanding += (m['dueAmount'] ?? 0).toDouble();
          final st = (m['status'] ?? 'Received').toString();
          statusCounts[st] = (statusCounts[st] ?? 0) + 1;
          allOrders.add(OrderModel.fromMap(m, od.id));
        }
      }

      // Most recent orders first (dueDate is dd-MM-yyyy).
      final df = DateFormat('dd-MM-yyyy');
      DateTime parse(String s) {
        try {
          return df.parseStrict(s);
        } catch (_) {
          return DateTime(1900);
        }
      }

      allOrders.sort((a, b) => parse(b.dueDate).compareTo(parse(a.dueDate)));

      // Current subscription (prefer active, else most recent).
      String? planName, planPrice, status;
      final subsSnap = await _firestore
          .collection('user_subscriptions')
          .where('user_id', isEqualTo: userId)
          .get();
      if (subsSnap.docs.isNotEmpty) {
        final docs = subsSnap.docs;
        final active = docs.where(
            (d) => (d.data()['subscription_status'] ?? '') == 'active');
        final chosen = active.isNotEmpty ? active.first : docs.first;
        final d = chosen.data();
        planName = (d['plan_name'] ?? d['planName'])?.toString();
        planPrice = (d['plan_price'] ?? d['planPrice'])?.toString();
        status = d['subscription_status']?.toString();
      }

      return ClientProfileStats(
        customers: clientsSnap.size,
        orders: orderCount,
        revenue: revenue,
        collected: collected,
        outstanding: outstanding,
        statusCounts: statusCounts,
        recentOrders: allOrders.take(6).toList(),
        currentPlanName: planName,
        currentPlanPrice: planPrice,
        currentStatus: status,
      );
    } catch (e) {
      print("❌ Error fetching client profile stats: $e");
      return ClientProfileStats();
    }
  }

  Future<bool> approveSubscription(String userSubscriptionId) async {
    try {
      final ref =
          _firestore.collection('user_subscriptions').doc(userSubscriptionId);
      final snap = await ref.get();
      if (!snap.exists) return false;
      final userId = (snap.data() as Map<String, dynamic>)['user_id'];

      // Supersede any OTHER active subscription for this user. When an upgrade
      // request is approved, the new plan becomes the sole active plan and the
      // previously active plan is deactivated.
      final actives = await _firestore
          .collection('user_subscriptions')
          .where('user_id', isEqualTo: userId)
          .where('subscription_status', isEqualTo: 'active')
          .get();

      final batch = _firestore.batch();
      for (final d in actives.docs) {
        if (d.id != userSubscriptionId) {
          batch.update(d.reference, {'subscription_status': 'inactive'});
        }
      }
      batch.update(ref, {
        'subscription_status': 'active',
        'payment_status': 'approved',
      });
      await batch.commit();

      print("✅ Subscription Approved for ID: $userSubscriptionId");
      return true;
    } catch (e) {
      print("❌ Error approving subscription: $e");
      return false;
    }
  }

  Future<bool> denySubscription(String userSubscriptionId) async {
    try {
      final ref =
          _firestore.collection('user_subscriptions').doc(userSubscriptionId);
      final snap = await ref.get();
      if (!snap.exists) return false;
      final userId = (snap.data() as Map<String, dynamic>)['user_id'];

      // If the user still has another ACTIVE plan, this was an upgrade request:
      // drop it so the current plan keeps working untouched. Otherwise (it was
      // their only/initial subscription) mark it inactive.
      final actives = await _firestore
          .collection('user_subscriptions')
          .where('user_id', isEqualTo: userId)
          .where('subscription_status', isEqualTo: 'active')
          .get();
      final hasOtherActive =
          actives.docs.any((d) => d.id != userSubscriptionId);

      if (hasOtherActive) {
        await ref.delete();
      } else {
        await ref.update({
          'subscription_status': 'inactive',
          'payment_status': 'rejected',
        });
      }
      print("❌ Subscription Denied for ID: $userSubscriptionId");
      return true;
    } catch (e) {
      print("❌ Error denying subscription: $e");
      return false;
    }
  }

  /// Admin sets ANY status on a subscription (active, inactive, pending,
  /// expired, suspended, cancelled). Activating supersedes the user's other
  /// active plan so exactly one stays active.
  Future<bool> updateSubscriptionStatus(
      String userSubscriptionId, String status) async {
    try {
      final ref =
          _firestore.collection('user_subscriptions').doc(userSubscriptionId);
      final snap = await ref.get();
      if (!snap.exists) return false;

      if (status == 'active') {
        final userId = (snap.data() as Map<String, dynamic>)['user_id'];
        final actives = await _firestore
            .collection('user_subscriptions')
            .where('user_id', isEqualTo: userId)
            .where('subscription_status', isEqualTo: 'active')
            .get();
        final batch = _firestore.batch();
        for (final d in actives.docs) {
          if (d.id != userSubscriptionId) {
            batch.update(d.reference, {'subscription_status': 'inactive'});
          }
        }
        batch.update(ref, {
          'subscription_status': 'active',
          'payment_status': 'approved',
        });
        await batch.commit();
      } else {
        final Map<String, dynamic> data = {'subscription_status': status};
        if (status == 'cancelled') data['payment_status'] = 'cancelled';
        await ref.update(data);
      }
      print("✅ Subscription status set to '$status' for $userSubscriptionId");
      return true;
    } catch (e) {
      print("❌ Error updating subscription status: $e");
      return false;
    }
  }

  Future<bool> handleCancel(String userSubscriptionId) async {
    try {
      await _firestore
          .collection('user_subscriptions')
          .doc(userSubscriptionId)
          .update({
        'subscription_status': 'cancelled',
        'payment_status': 'cancelled',
      });
      print("❌ Subscription Cancelled for ID: $userSubscriptionId");
      return true;
    } catch (e) {
      print("❌ Error canceling subscription: $e");
      return false;
    }
  }

  Future<List<UserSubscriptionModel>> getSubscriptionsByUserId(
      String userId) async {
    try {
      // Step 1: Fetch all user subscriptions
      QuerySnapshot subscriptionSnapshot = await _firestore
          .collection('user_subscriptions')
          .where('user_id', isEqualTo: userId)
          .where('subscription_status', isEqualTo: 'active')
          .get();

      List<UserSubscriptionModel> subscriptions = [];

      for (var doc in subscriptionSnapshot.docs) {
        var subscriptionData = doc.data() as Map<String, dynamic>;
        String subscriptionId = subscriptionData['subscription_id'] ?? '';

        // Step 2: Fetch User Details
        DocumentSnapshot userDoc =
            await _firestore.collection('users').doc(userId).get();
        UserModel? user = userDoc.exists
            ? UserModel.fromJson(userDoc.data() as Map<String, dynamic>)
            : null;

        // Step 3: Fetch Subscription Details
        DocumentSnapshot subscriptionDoc = await _firestore
            .collection('subscriptions')
            .doc(subscriptionId)
            .get();
        SubscriptionModel? subscription = subscriptionDoc.exists
            ? SubscriptionModel.fromMap(
                subscriptionDoc.data() as Map<String, dynamic>,
                subscriptionDoc.id)
            : null;

        // Step 4: Combine data into UserSubscriptionModel
        subscriptions.add(
            UserSubscriptionModel.fromMap(subscriptionData, doc.id)
                .copyWith(user: user, subscription: subscription));
      }

      return subscriptions;
    } catch (e) {
      print("❌ Error fetching subscriptions with details for user $userId: $e");
      return [];
    }
  }

  Future<List<UserSubscriptionModel>> getPastSubscriptionsByUserId(
      String userId) async {
    try {
      print("📢 Fetching past subscriptions for user: $userId...");

      // Step 1: Fetch past subscriptions from `subscription_history`
      QuerySnapshot pastSubscriptionsSnapshot = await _firestore
          .collection('subscription_history')
          .where('user_id', isEqualTo: userId)
          .get();

      List<UserSubscriptionModel> pastSubscriptions = [];

      for (var doc in pastSubscriptionsSnapshot.docs) {
        var subscriptionData = doc.data() as Map<String, dynamic>;
        String subscriptionId = subscriptionData['subscription_id'] ?? '';

        // Step 2: Fetch Subscription Details
        DocumentSnapshot subscriptionDoc = await _firestore
            .collection('subscriptions')
            .doc(subscriptionId)
            .get();

        SubscriptionModel? subscription = subscriptionDoc.exists
            ? SubscriptionModel.fromMap(
                subscriptionDoc.data() as Map<String, dynamic>,
                subscriptionDoc.id)
            : null;

        // Step 3: Fetch User Details
        DocumentSnapshot userDoc =
            await _firestore.collection('users').doc(userId).get();
        UserModel? user = userDoc.exists
            ? UserModel.fromJson(userDoc.data() as Map<String, dynamic>)
            : null;

        // Step 4: Combine into UserSubscriptionModel
        pastSubscriptions.add(
          UserSubscriptionModel.fromMap(subscriptionData, doc.id)
              .copyWith(user: user, subscription: subscription),
        );
      }

      print("✅ Past subscriptions fetched: $pastSubscriptions");
      return pastSubscriptions;
    } catch (e) {
      print("❌ Error fetching past subscriptions for user $userId: $e");
      return [];
    }
  }

  Future<int> fetchActiveSubscriptionCount() async {
    try {
      // Query the user_subscriptions collection for docs where subscription_status == 'active'
      final snapshot = await _firestore
          .collection('user_subscriptions')
          .where('subscription_status', isEqualTo: 'active')
          .get();

      // .size is the number of matching documents
      return snapshot.size;
    } catch (e) {
      print("❌ Error fetching active subscription count: $e");
      return 0;
    }
  }

  Future<double> fetchTotalSubscriptionEarnings() async {
    try {
      // Only count subscriptions that have actually been paid (approved)
      final snapshot = await _firestore
          .collection('user_subscriptions')
          .where('payment_status', isEqualTo: 'approved')
          .get();

      double total = 0;
      for (var doc in snapshot.docs) {
        final data = doc.data();
        // plan_price was stored as a string – parse it
        final priceStr = data['plan_price'] as String?;
        if (priceStr != null) {
          total += double.tryParse(priceStr) ?? 0;
        }
      }
      return total;
    } catch (e) {
      print("❌ Error fetching total subscription earnings: $e");
      return 0;
    }
  }

  Future<int> fetchTotalOrderCount() async {
    int total = 0;

    // 1️⃣ load every client
    final clientsSnap = await _firestore.collection('clients').get();

    // 2️⃣ for each client, get their entire orders sub-collection
    for (var clientDoc in clientsSnap.docs) {
      final ordersSnap = await clientDoc.reference.collection('orders').get();

      total += ordersSnap.size;
    }

    return total;
  }
}
