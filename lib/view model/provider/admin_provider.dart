import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:tailor_managment_system/core/constant/approutes/approutes.dart';
import 'package:tailor_managment_system/core/utils/app_error.dart';
import 'package:tailor_managment_system/model/subscription_model.dart';
import 'package:tailor_managment_system/model/user_model.dart';
import 'package:tailor_managment_system/model/user_subscription_model.dart';
import 'package:tailor_managment_system/view%20model/provider/auth_provider.dart';
import 'package:tailor_managment_system/view%20model/services/admin_services.dart';

class Client {
  final String uid;
  final String name;
  final String email;
  final String shopAddress;
  final String profileImage;

  Client({
    required this.uid,
    required this.name,
    required this.email,
    required this.shopAddress,
    required this.profileImage,
  });

  // Factory constructor to map Firestore data
  factory Client.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    print("📄 Firestore Data: $data");
    return Client(
      uid: doc.id,
      name: data['shopName'] ?? 'Unknown',
      email: data['email'] ?? 'N/A',
      profileImage: data['profileImgUrl'] ?? 'assets/images/logo.png',
      shopAddress: data['shopAddress'] ?? 'N/A',
    );
  }
}

class AdminProvider with ChangeNotifier {
  final AdminServices _adminServices = AdminServices();
  bool _hasFetchedDashboard = false;
  bool get hasFetchedDashboard => _hasFetchedDashboard;

  int _totalUsers = 0;
  double _totalEarnings = 0.0;
  int get totalUsers => _totalUsers;
  int _totalOrders = 0; // 👈 backing field
  int get totalOrders => _totalOrders; // 👈 public getter
  List<Client> clients = [];

  int _subscribedUsers = 0; // 👈 backing field
  int get subscribedUsers => _subscribedUsers; // 👈 public getter

  double get totalEarnings => _totalEarnings;

  List<UserSubscriptionModel> _userSubscriptions = [];
  bool _isLoading = false;

  List<UserSubscriptionModel> get usersubscription => _userSubscriptions;
  bool get isLoading => _isLoading;

  List<UserSubscriptionModel> _subscriptions = [];

  // SubscriptionModel? _subscription;
  List<SubscriptionModel> _subscriptionsList = []; // Fixed naming

  List<SubscriptionModel> get subscriptionList => _subscriptionsList;
  SubscriptionModel? get subscription =>
      _subscriptionsList.isNotEmpty ? _subscriptionsList[0] : null;

  List<SubscriptionModel> _availableSubscriptionsList = []; // Fixed naming

  List<SubscriptionModel> get availableSubscriptionsList =>
      _availableSubscriptionsList;
  SubscriptionModel? get availableSubscription =>
      _availableSubscriptionsList.isNotEmpty
          ? _availableSubscriptionsList[0]
          : null;

  List<UserSubscriptionModel> activeSubscriptions = [];
  List<UserSubscriptionModel> pastSubscriptions = [];

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setTotalEarnings(double value) {
    // 👈 private setter
    _totalEarnings = value;
    notifyListeners();
  }

  void _setTotalOrders(int v) {
    // 👈 private setter
    _totalOrders = v;
    notifyListeners();
  }

  // Future<void> fetchDetailsForDashboard() async {
  //   setLoading(true);

  //   try {
  //     // Fetch total users count
  //     int fetchedUsers = await _adminServices.fetchTotalUsers();
  //     _setTotalUsers(fetchedUsers);

  //     // Fetch clients dynamically from Firestore
  //     List<Client> fetchedClients = await _adminServices.fetchUsers();
  //     _setClients(fetchedClients);

  //     // 3️⃣ **NEW** active-subscription count
  //     int activeSubs = await _adminServices.fetchActiveSubscriptionCount();
  //     _setSubscribedUsers(activeSubs);

  //     print("👥 Subscribed Users: $_subscribedUsers");

  //     // 4️⃣ **new** total earnings
  //     final earnings = await _adminServices.fetchTotalSubscriptionEarnings();
  //     _setTotalEarnings(earnings);

  //     print("💰 Total Earnings: $_totalEarnings");
  //     // 5️⃣ **new** active+completed orders
  //     // 5️⃣ Active + Completed orders
  //     final ordersCount = await _adminServices.fetchTotalOrderCount();
  //     _setTotalOrders(ordersCount);

  //     print("📦 Total Orders Ever: $_totalOrders");

  //     print("👤 Total Users: $_totalUsers");
  //     print("📋 Clients Fetched: ${clients.length}");
  //   } catch (e) {
  //     print("❌ Error fetching dashboard details: $e");
  //   } finally {
  //     setLoading(false);
  //   }
  // }

  Future<void> fetchDetailsForDashboard() async {
    if (_hasFetchedDashboard) return; // 🔥 already loaded

    setLoading(true);

    try {
      int fetchedUsers = await _adminServices.fetchTotalUsers();
      _setTotalUsers(fetchedUsers);

      List<Client> fetchedClients = await _adminServices.fetchUsers();
      _setClients(fetchedClients);

      int activeSubs = await _adminServices.fetchActiveSubscriptionCount();
      _setSubscribedUsers(activeSubs);

      final earnings = await _adminServices.fetchTotalSubscriptionEarnings();
      _setTotalEarnings(earnings);

      final ordersCount = await _adminServices.fetchTotalOrderCount();
      _setTotalOrders(ordersCount);

      _hasFetchedDashboard = true; // ✅ mark loaded
    } catch (e) {
      print("❌ Error fetching dashboard details: $e");
    } finally {
      setLoading(false);
    }
  }

  Future<void> refreshDashboard() async {
    _hasFetchedDashboard = false;
    await fetchDetailsForDashboard();
  }

  Future<void> fetchUsers() async {
    setLoading(true);
    try {
      List<Client> fetchedClients = await _adminServices.fetchUsers();
      _setClients(fetchedClients);

      print("👤 Total Users: $_totalUsers");
      print("📋 Clients Fetched: ${clients.length}");
    } catch (e) {
      print("❌ Error fetching users: $e");
    } finally {
      setLoading(false);
    }
  }

  Future<void> fetchSubscriptions({String? userId}) async {
    setLoading(true);
    try {
      List<SubscriptionModel> fetchedSubscriptions =
          await _adminServices.fetchSubscriptions(userId: userId);

      _setSubscriptions(fetchedSubscriptions);
    } catch (e) {
      print("❌ Error fetching subscriptions: $e");
    } finally {
      setLoading(false);
    }
  }

  Future<void> getSubscriptions() async {
    setLoading(true);
    try {
      print("📢 Calling _adminServices.getSubscriptions()...");
      List<SubscriptionModel> fetchedSubscriptions =
          await _adminServices.getSubscriptions();

      _availableSubscriptionsList = fetchedSubscriptions;
      notifyListeners(); // ✅ Notify UI to update
    } catch (e) {
      print("❌ Error fetching subscriptions: $e");
    } finally {
      setLoading(false);
    }
  }

  Future<void> saveSubscriptionToFirestore({
    required String planName,
    required String planDuration,
    required String planDetail,
    required String planPrice,
    required BuildContext context,
  }) async {
    AuthProvider authProvider =
        Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.currentUser == null) {
      showToast("User not logged in.", isSuccess: false);
      return;
    }

    try {
      _isLoading = true;
      notifyListeners();

      // Separate the planDetail into a list using split
      List<String> planDetailList = planDetail
          .split('.') // Split by period (.)
          .map((e) => e.trim()) // Remove leading/trailing spaces
          .where((e) => e.isNotEmpty) // Filter out any empty strings
          .toList();

      String? userId = authProvider.currentUser!.uid;
      print('user id = $userId');

      DocumentReference newSubscriptionRef =
          await _firestore.collection('subscriptions').add({
        'planName': planName,
        'planDuration': planDuration,
        'planDetails': planDetailList, // Pass the list of details
        'planPrice': planPrice,
        'userId': userId,
      });

      newSubscriptionRef.set({
        'id': newSubscriptionRef.id,
      }, SetOptions(merge: true));

      showToast("Subscription saved successfully!", isSuccess: true);
      _isLoading = false;
      notifyListeners();

      Navigator.pushReplacementNamed(context, AppRoutes.subscriptionScreen);
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      showToast(friendlyError(e, fallback: "Could not save subscription. Please try again."),
          isSuccess: false);
    }
  }

  Future<void> updateSubscriptionToFirestore({
    required String subscriptionId,
    required String planName,
    required String planDuration,
    required String planDetail,
    required String planPrice,
    required BuildContext context,
  }) async {
    try {
      await FirebaseFirestore.instance
          .collection('subscriptions')
          .doc(subscriptionId)
          .update({
        'planName': planName,
        'planDuration': planDuration,
        'planDetails': planDetail.split('\n'), // Convert back to list if needed
        'planPrice': planPrice,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      showToast("Subscription updated successfully.", isSuccess: true);

      Navigator.pushNamed(context, AppRoutes.subscriptionScreen);
    } catch (e) {
      print("❌ Error updating subscription: $e");
      showToast('Failed to update subscription!');
    }
  }

  Future<void> deleteSubscription({
    required String subscriptionId,
  }) async {
    try {
      setLoading(true);
      await _adminServices.deleteSubscription(subscriptionId);

      showToast("Subscription deleted successfully.", isSuccess: true);
      _isLoading = false;
      notifyListeners();

      // Navigator.pushReplacementNamed(context, AppRoutes.supscriptionScreen);
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      showToast(friendlyError(e, fallback: "Could not delete subscription. Please try again."),
          isSuccess: false);
      print('❌❌❌❌❌❌❌❌❌Error Deletion subscription: $e');
    }
  }

  void _setTotalUsers(int value) {
    _totalUsers = value;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifyListeners();
    });
  }

  void _setClients(List<Client> fetchedClients) {
    clients = fetchedClients;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifyListeners();
    });
  }

  void _setSubscriptions(List<SubscriptionModel> fetchedSubscriptions) {
    _subscriptionsList = fetchedSubscriptions;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifyListeners();
    });
  }

  Future<void> deleteAndBackupClient(
      String userId, BuildContext context) async {
    try {
      setLoading(true);

      // Step 1: Backup user data
      await _adminServices.backupUserData(userId);

      // Step 2: Delete Firestore user data
      await _adminServices.deleteUserData(userId);

      showToast("Client deleted successfully.", isSuccess: true);
      Navigator.pushReplacementNamed(context, AppRoutes.userDetails);
    } catch (e) {
      showToast(friendlyError(e, fallback: "Could not delete customer. Please try again."));
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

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

  // Fetch all subscriptions with user and subscription details
  Future<void> fetchAllSubscriptions() async {
    _isLoading = true;
    notifyListeners();

    try {
      _userSubscriptions = [];

      // Step 1: Fetch all user subscriptions
      List<UserSubscriptionModel> subscriptions =
          await _adminServices.fetchAllSubscriptions();

      for (var userSubscription in subscriptions) {
        // Step 2: Fetch user details
        UserModel? user =
            await _adminServices.fetchUserById(userSubscription.userId);

        // Step 3: Fetch subscription details
        SubscriptionModel? subscription = await _adminServices
            .fetchSubscriptionById(userSubscription.subscriptionId);

        // Step 4: Merge data
        if (user != null && subscription != null) {
          UserSubscriptionModel fullSubscription = userSubscription.copyWith(
            user: user,
            subscription: subscription,
          );

          _userSubscriptions.add(fullSubscription);
        }
      }

      print("✅ Subscription List After Fetch:");
      for (var subscription in _userSubscriptions) {
        print(
            "User: ${subscription.user?.shopName}, Plan: ${subscription.subscription?.planName}, Status: ${subscription.subscriptionStatus}");
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print("❌ Error fetching subscriptions: $e");
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> approveSubscription(
      BuildContext context, String userSubscriptionId) async {
    try {
      bool response =
          await _adminServices.approveSubscription(userSubscriptionId);
      if (response) {
        showToast('✅ Subscription approved successfully', isSuccess: true);
      } else {
        showToast('❌ Subscription approved failed');
      }
      Navigator.pushReplacementNamed(
          context, AppRoutes.subscriptonRequestScreen);
      notifyListeners();
    } catch (error) {
      showToast(friendlyError(error, fallback: 'Could not approve subscription. Please try again.'));
      print("Error approving subscription: $error");
    }
  }

  /// Admin sets any status on a subscription, then refreshes the list.
  Future<void> updateSubscriptionStatus(
      BuildContext context, String userSubscriptionId, String status) async {
    try {
      final ok = await _adminServices.updateSubscriptionStatus(
          userSubscriptionId, status);
      showToast(
        ok ? '✅ Status updated to "$status"' : '❌ Failed to update status',
        isSuccess: ok,
      );
      if (context.mounted) {
        Navigator.pushReplacementNamed(
            context, AppRoutes.subscriptonRequestScreen);
      }
      notifyListeners();
    } catch (error) {
      showToast('❌ Failed to update status: $error');
      print("Error updating subscription status: $error");
    }
  }

  Future<void> denySubscription(
      BuildContext context, String userSubscriptionId) async {
    try {
      bool response = await _adminServices.denySubscription(userSubscriptionId);
      if (response) {
        showToast('✅ Subscription denied successfully', isSuccess: true);
      } else {
        showToast('❌ Subscription denied failed');
      }
      Navigator.pushReplacementNamed(
          context, AppRoutes.subscriptonRequestScreen);
      notifyListeners();
    } catch (error) {
      showToast('❌ Error denying subscription : $error');
      print("Error denying subscription: $error");
    }
  }

  Future<void> handleCancel(
      BuildContext context, String userSubscriptionId) async {
    try {
      _isLoading = true;
      notifyListeners();

      bool response = await _adminServices.handleCancel(userSubscriptionId);
      if (response) {
        showToast('Subscription cancelled successfully', isSuccess: true);
      } else {
        showToast('❌ Subscription cancelled failed');
      }
      Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
    } catch (error) {
      showToast('❌ Error denying subscription : $error');
      print("Error denying subscription: $error");
    }
    _isLoading = false; // ✅ Stop loader when data is fetched
    notifyListeners();
  }

  Future<void> fetchUserSubscriptions(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      print("📢 Fetching active and past subscriptions for user: $userId...");

      // Fetch active subscriptions
      activeSubscriptions =
          await _adminServices.getSubscriptionsByUserId(userId);

      // Fetch past subscriptions
      pastSubscriptions =
          await _adminServices.getPastSubscriptionsByUserId(userId);

      // // Combine both into _subscriptions list
      // _subscriptions = [...activeSubscriptions, ...pastSubscriptions];

      print("✅ All subscriptions fetched: $_subscriptions");
    } catch (e) {
      print("❌ Error fetching subscriptions: $e");
    }
    _isLoading = false;
    notifyListeners();
  }

  void _setSubscribedUsers(int value) {
    // 👈 private setter
    _subscribedUsers = value;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifyListeners();
    });
  }
}
