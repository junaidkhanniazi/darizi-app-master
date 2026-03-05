import 'package:flutter/material.dart';
import 'package:tailor_managment_system/model/subscription_model.dart';
import 'package:tailor_managment_system/model/user_model.dart';
import 'package:tailor_managment_system/model/user_subscription_model.dart';
import '../services/admin_services.dart'; // Import your service class

class UserSubscriptionProvider with ChangeNotifier {
  final AdminServices _adminServices = AdminServices();
  List<UserSubscriptionModel> _userSubscriptions = [];
  bool _isLoading = false;

  List<UserSubscriptionModel> get userSubscriptions => _userSubscriptions;
  bool get isLoading => _isLoading;

  // Fetch all subscriptions
  Future<void> fetchAllSubscriptions() async {
    _isLoading = true;
    notifyListeners();

    try {
      _userSubscriptions = [];
      List<UserSubscriptionModel> subscriptions =
          await _adminServices.fetchAllSubscriptions();

      for (var userSubscription in subscriptions) {
        // Fetch user details
        UserModel? user =
            await _adminServices.fetchUserById(userSubscription.userId);

        // Fetch subscription details
        SubscriptionModel? subscription = await _adminServices
            .fetchSubscriptionById(userSubscription.subscriptionId);

        // Assign user and subscription details to subscription model
        UserSubscriptionModel fullSubscription = userSubscription.copyWith(
          user: user,
          subscription: subscription,
        );

        _userSubscriptions.add(fullSubscription);
      }
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print("❌ Error fetching subscriptions: $e");
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get All Subscriptions
  List<UserSubscriptionModel> getAllSubscriptions() {
    return _userSubscriptions;
  }

  // Get Active Subscriptions
  List<UserSubscriptionModel> getActiveSubscriptions() {
    return _userSubscriptions
        .where((sub) => sub.subscriptionStatus.toLowerCase() == "active")
        .toList();
  }

  // Get Inactive Subscriptions
  List<UserSubscriptionModel> getInactiveSubscriptions() {
    return _userSubscriptions
        .where((sub) => sub.subscriptionStatus.toLowerCase() == "inactive")
        .toList();
  }

  // Get Pending Subscriptions
  List<UserSubscriptionModel> getPendingSubscriptions() {
    return _userSubscriptions
        .where((sub) => sub.subscriptionStatus.toLowerCase() == "pending")
        .toList();
  }

  // Get Expired Subscriptions
  List<UserSubscriptionModel> getExpiredSubscriptions() {
    DateTime now = DateTime.now();
    return _userSubscriptions
        .where((sub) =>
            sub.subscriptionStatus.toLowerCase() != "active" &&
            sub.endDate.isBefore(now))
        .toList();
  }
}
