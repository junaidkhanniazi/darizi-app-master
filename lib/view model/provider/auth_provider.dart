// ignore_for_file: unused_local_variable

import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tailor_managment_system/core/constant/approutes/approutes.dart';
import 'package:tailor_managment_system/core/utils/app_error.dart';
import 'package:tailor_managment_system/model/user_model.dart';
import 'package:tailor_managment_system/view%20model/services/auth_services.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // **Check Login Status on App Start**
  Future<void> checkLoginStatus(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    String? currentUserJson = prefs.getString('currentUser');
    User? firebaseUser = _firebaseAuth.currentUser;

    if (firebaseUser != null) {
      // Fetch the updated user details from Firestore
      UserModel? updatedUser = await _authService.getCurrentUser();

      if (updatedUser != null) {
        _currentUser = updatedUser;
        await prefs.setString('currentUser', jsonEncode(updatedUser.toJson()));
        notifyListeners();

        if (_currentUser?.role == 'admin') {
          Navigator.pushReplacementNamed(context, AppRoutes.adminDashboard);
        } else {
          String subscriptionStatus =
              await _authService.checkSubscriptionStatus(firebaseUser.uid);

          bool isFreePlan =
              await _authService.isUserOnFreePlan(firebaseUser.uid);

          if (subscriptionStatus.toLowerCase() == 'active' || isFreePlan) {
            Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
          } else if (subscriptionStatus.toLowerCase() == 'pending') {
            showToast("Your subscription is pending. Please wait.");
            Navigator.pushReplacementNamed(context, AppRoutes.login);
          } else if (subscriptionStatus.toLowerCase() == 'expired') {
            showToast("Your subscription is expired. Please renew your plan.");
            Navigator.pushReplacementNamed(context, AppRoutes.subscriptionPlans,
                arguments: {'userId': _currentUser!.uid});
          } else {
            showToast("Your subscription is cancelled.");
            Navigator.pushReplacementNamed(context, AppRoutes.subscriptionPlans,
                arguments: {'userId': _currentUser!.uid});
          }
        }
      }
    } else {
      await prefs.remove('currentUser');
      _currentUser = null;
      notifyListeners();
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    }
  }

  // **Signup Function**
  Future<void> signUp({
    required String shopName,
    required String email,
    required String password,
    required String shopAddress,
    required BuildContext context,
  }) async {
    _setLoading(true);

    try {
      UserModel? user = await _authService.signUp(
        shopName: shopName,
        email: email,
        password: password,
        shopAddress: shopAddress,
      );

      if (user != null) {
        _currentUser = user;

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('currentUser', jsonEncode(user.toJson()));

        showToast("Account created successfully! Verify your email.");
        Navigator.pushReplacementNamed(context, AppRoutes.login);
      }
    } catch (e) {
      showToast(friendlyError(e));
    } finally {
      _setLoading(false);
    }
  }

  // Future<void> buySubscription({
  //   required String subscriptionId,
  //   required String subscriptionName,
  //   required String subscriptionDuration,
  //   required String subscriptionPrice,
  //   required BuildContext context,
  // }) async {
  //   _setLoading(true);

  //   try {
  //     List<String> result = await _authService.processSubscription(
  //       subscriptionId: subscriptionId,
  //       subscriptionName: subscriptionName,
  //       subscriptionDuration: subscriptionDuration,
  //       subscriptionPrice: subscriptionPrice,
  //     );

  //     if (result.length >= 2) {
  //       String status = result[0];
  //       String userSubscriptionId = result[1];

  //       if (status == "error") {
  //         showToast("Error during subscription purchase. Please try again.");
  //       } else if (status == "active") {
  //         showToast("Subscription successfully purchased", isSuccess: true);
  //         Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
  //       } else if (status == "pending") {
  //         showToast("Subscription under process please wait.", isSuccess: true);
  //         print("Subscription under process please wait. $userSubscriptionId");
  //         Navigator.pushReplacementNamed(
  //             context, AppRoutes.uploadSubscriptionProve,
  //             arguments: {'userSubscriptionId': userSubscriptionId});
  //       }
  //     } else {
  //       showToast("Unexpected error. Please try again.");
  //     }
  //   } catch (e) {
  //     showToast("Error during subscription purchase: ${e.toString()}");
  //     print('Error during subscription purchase: ${e.toString()}');
  //   } finally {
  //     _setLoading(false);
  //   }
  // }

  Future<void> buySubscription({
    required String subscriptionId,
    required String subscriptionName,
    required String subscriptionDuration,
    required String subscriptionPrice,
    required BuildContext context,
  }) async {
    _setLoading(true);

    try {
      /// FREE PLAN
      if (subscriptionPrice == "0") {
        await _authService.processSubscription(
          subscriptionId: subscriptionId,
          subscriptionName: subscriptionName,
          subscriptionDuration: subscriptionDuration,
          subscriptionPrice: subscriptionPrice,
          
        );

        showToast("Free plan activated!", isSuccess: true);

        Navigator.pushReplacementNamed(context, AppRoutes.dashboard);

        _setLoading(false);
        return;
      }

      /// PAID PLAN
      List<String> result = await _authService.processSubscription(
        subscriptionId: subscriptionId,
        subscriptionName: subscriptionName,
        subscriptionDuration: subscriptionDuration,
        subscriptionPrice: subscriptionPrice,
      );

      if (result.length >= 2) {
        String status = result[0];
        String userSubscriptionId = result[1];

        if (status == "active") {
          Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
        } else if (status == "pending") {
          Navigator.pushReplacementNamed(
            context,
            AppRoutes.uploadSubscriptionProve,
            arguments: {'userSubscriptionId': userSubscriptionId},
          );
        }
      }
    } catch (e) {
      showToast(friendlyError(e));
    } finally {
      _setLoading(false);
    }
  }

  Future<void> uploadSubscriptionReceipt({
    required String usersSubscriptionId,
    required File image,
    required BuildContext context,
  }) async {
    _setLoading(true);
    try {
      // Attempt to upload and get back the payment_status ('pending' or 'approved')
      String paymentStatus = await _authService.uploadSubscriptionReceipt(
        usersSubscriptionId: usersSubscriptionId,
        image: image,
      );

      if (paymentStatus == 'approved') {
        showToast("✔️ Receipt approved and subscription activated!",
            isSuccess: true);
        Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
      } else {
        showToast(" Receipt uploaded! Awaiting admin approval.",
            isSuccess: true);
        Navigator.pop(context);
      }
    } catch (e) {
      // Any error during upload
      showToast(friendlyError(e), isSuccess: false);
      print("Error saving receipt in database: ${e.toString()}");
    } finally {
      _setLoading(false);
    }
  }

  // **Sign In Function**
  Future<void> signIn({
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    _setLoading(true);

    try {
      // Sign in using Firebase Authentication (returns null if not verified)
      UserModel? user = await _authService.signIn(
        email: email,
        password: password,
      );

      // 🚨 Check if email is not verified (AuthService returns null in that case)
      if (user == null) {
        showToast(
          "Your email is not verified yet. A new verification link has been sent to your inbox.",
          isSuccess: false,
        );
        _setLoading(false);
        return; // Stop login process
      }

      _currentUser = user;

      // Save the user data to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('currentUser', jsonEncode(user.toJson()));

      if (user.role == 'admin') {
        // showToast("Login successful!", isSuccess: true);
        Navigator.pushReplacementNamed(context, AppRoutes.adminDashboard);
      } else {
        String subscriptionStatus =
            await _authService.checkSubscriptionStatus(user.uid!);

        if (subscriptionStatus.toLowerCase() == 'active') {
          // showToast("Login successful!", isSuccess: true);
          Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
        } else if (subscriptionStatus.toLowerCase() == 'pending') {
          showToast("Your subscription is pending. Please wait.");
          Navigator.pushReplacementNamed(context, AppRoutes.login);
        } else if (subscriptionStatus.toLowerCase() == 'expired') {
          showToast("Your subscription is expired. Please renew your plan.");
          Navigator.pushReplacementNamed(
            context,
            AppRoutes.subscriptionPlans,
            arguments: {'userId': _currentUser!.uid},
          );
        } else {
          showToast("Your subscription is cancelled.");
          Navigator.pushReplacementNamed(
            context,
            AppRoutes.subscriptionPlans,
            arguments: {'userId': _currentUser!.uid},
          );
        }
      }
    } catch (e) {
      showToast(friendlyError(e));
    } finally {
      _setLoading(false);
    }
  }

  // **Reset Password**
  Future<void> resetPassword(String email) async {
    try {
      await _authService.resetPassword(email);
      showToast("Password reset email sent. Check your inbox.");
    } catch (e) {
      showToast(friendlyError(e));
    }
  }

  //
  Future<bool> loadUserFromLocalStorage() async {
    final prefs = await SharedPreferences.getInstance();
    String? currentUserJson = prefs.getString('currentUser');
    _currentUser = UserModel.fromJson(jsonDecode(currentUserJson!));
    notifyListeners();
    return true; // User is logged in
  }

  // **Logout Function**
  Future<void> logout(BuildContext context) async {
    try {
      await _authService.logout();

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('currentUser');

      _currentUser = null;
      notifyListeners();

      showToast("Logged out successfully!");
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    } catch (e) {
      showToast(friendlyError(e));
    }
  }

  void showToast(String message, {bool isSuccess = false}) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 1,
      backgroundColor: isSuccess ? const Color(0xFF4CAF50) : Colors.blueAccent,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }

// Function to update user details
  Future<void> updateUserDetails({
    String? shopName,
    String? shopAddress,
    String? shopTagline,
    String? email,
    required BuildContext context, // Added BuildContext here for navigation
  }) async {
    if (_currentUser == null) {
      showToast("User not logged in.");
      return;
    }

    _setLoading(true);
    try {
      // Update user with provided fields, default will be current values.
      // shopTagline is passed through as-is (including an empty string) so the
      // owner can clear it; null means "leave unchanged".
      final updatedUser = _currentUser!.copyWith(
        shopName: shopName ?? _currentUser!.shopName,
        shopAddress: shopAddress ?? _currentUser!.shopAddress,
        shopTagline: shopTagline ?? _currentUser!.shopTagline,
        email: email ?? _currentUser!.email,
      );

      await _authService.updateUserDetails(updatedUser);
      _currentUser = updatedUser;

      // Save the updated user locally
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('currentUser', jsonEncode(updatedUser.toJson()));

      notifyListeners();
      showToast("Profile updated successfully!");

      // Navigate back to the PersonalProfileScreen after successful update
      Navigator.pushReplacementNamed(context, AppRoutes.profilescreen);
    } catch (e) {
      showToast(friendlyError(e));
    } finally {
      _setLoading(false);
    }
  }

//change password
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required BuildContext context,
  }) async {
    _setLoading(true);
    try {
      // Call AuthService to change the password
      await _authService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      showToast("Password changed successfully!");

      // After password is changed, you can navigate the user to another screen (e.g., login or profile)
      Navigator.pushReplacementNamed(
          context, AppRoutes.dashboard); // You can customize this navigation
    } catch (e) {
      showToast(friendlyError(e));
    } finally {
      _setLoading(false);
    }
  }

  // In AuthProvider
  Future<void> deleteAccount({
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    try {
      await _authService.deleteAccount(email: email, password: password);

      // Clear local storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('currentUser');
      _currentUser = null;
      notifyListeners();

      showToast("Account deleted successfully!");

      // 🛠 Safe Navigation (use root navigator)
    } catch (e) {
      showToast(friendlyError(e));
    }
  }
}
