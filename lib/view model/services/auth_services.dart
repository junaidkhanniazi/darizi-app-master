import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:path_provider/path_provider.dart';
import 'package:tailor_managment_system/model/user_model.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:intl/intl.dart'; // To handle date formatting

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firebase = FirebaseFirestore.instance;

  Future<String> checkSubscriptionStatus(String userId) async {
    String SubscriptionStatus = 'inactive';
    try {
      QuerySnapshot subscriptionSnapshot = await FirebaseFirestore.instance
          .collection('user_subscriptions')
          .where('user_id', isEqualTo: userId)
          .limit(1)
          .get();

      if (subscriptionSnapshot.docs.isNotEmpty) {
        var subscription =
            subscriptionSnapshot.docs.first.data() as Map<String, dynamic>;
        // Get the subscription status and expiration date
        String subscriptionStatus = subscription['subscription_status'];
        Timestamp endDateTimestamp = subscription['end_date'];
        DateTime endDate = endDateTimestamp.toDate();
        DateTime currentDate = DateTime.now();

        SubscriptionStatus = subscriptionStatus;

        if (subscriptionStatus == 'active') {
          Duration difference = endDate.difference(currentDate);
          if (difference.inDays <= 7 && difference.inDays > 0) {
            // await sendEmailReminder(userId);
          }
          if (difference.isNegative) {
            await _updateSubscriptionStatus(userId, 'inactive');
            return SubscriptionStatus;
          }
          return SubscriptionStatus;
        } else {
          return SubscriptionStatus;
        }
      } else {
        return SubscriptionStatus;
      }
    } catch (e) {
      print("Error checking subscription status: $e");
      return SubscriptionStatus;
    }
  }

// Function to update subscription status (inactive if expired)
  Future<void> _updateSubscriptionStatus(String userId, String status) async {
    try {
      await FirebaseFirestore.instance
          .collection('user_subscriptions')
          .where('user_id', isEqualTo: userId)
          .limit(1)
          .get()
          .then((snapshot) async {
        if (snapshot.docs.isNotEmpty) {
          var subscriptionDoc = snapshot.docs.first;
          await subscriptionDoc.reference.update({
            'subscription_status': status,
          });
        }
      });
    } catch (e) {
      print("Error updating subscription status: $e");
    }
  }

  Future<UserModel?> signUp({
    required String shopName,
    required String email,
    required String password,
    required String shopAddress,
  }) async {
    try {
      // Sign up using Firebase Authentication
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      String uid = userCredential.user!.uid;

      // Create a UserModel object
      UserModel userModel = UserModel(
        uid: uid,
        shopName: shopName,
        email: email,
        password: "", // Do not store password in Firestore
        shopAddress: shopAddress,
        isTermsAccepted: true,
        role: 'client',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        authState: AuthState.loggedIn, // Set authState as loggedIn
      );

      // Save user data to Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .set(userModel.toJson());

      // Send email verification to the user
      await userCredential.user!.sendEmailVerification();

      return userModel;
    } catch (e) {
      throw Exception("Error during signup: ${e.toString()}");
    }
  }

  // Sign in function
  Future<UserModel?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      // Sign in with Firebase Authentication
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? firebaseUser = userCredential.user;

      // 🔐 Check email verification
      if (firebaseUser != null && !firebaseUser.emailVerified) {
        // Send email verification again
        await firebaseUser.sendEmailVerification();

        // Show toast or message to user
        Fluttertoast.showToast(
          msg: "📩 Verification email sent again! Please check your inbox.",
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
        );

        // 👇 Return null or throw controlled message (so login doesn't proceed)
        return null;
      }

      // ✅ Fetch user data from Firestore
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(firebaseUser?.uid)
          .get();

      if (userDoc.exists) {
        Map<String, dynamic> userData = userDoc.data() as Map<String, dynamic>;
        return UserModel.fromJson(userData);
      } else {
        throw Exception("User data not found in Firestore.");
      }
    } on FirebaseAuthException catch (e) {
      String message = "";
      if (e.code == 'user-not-found') {
        message = "No user found for that email.";
      } else if (e.code == 'wrong-password') {
        message = "Incorrect password.";
      } else {
        message = e.message ?? "Login failed.";
      }
      Fluttertoast.showToast(msg: message);
      return null;
    } catch (e) {
      Fluttertoast.showToast(msg: "Error during sign-in: ${e.toString()}");
      return null;
    }
  }

  Future<List<String>> processSubscription({
    required String subscriptionId,
    required String subscriptionName,
    required String subscriptionDuration,
    required String subscriptionPrice,
  }) async {
    String? userId = _auth.currentUser?.uid;

    try {
      final userSubscriptions = _firebase.collection('user_subscriptions');
      final historyTable = _firebase.collection('subscription_history');

      final currentDate = Timestamp.now();
      final endDate = getExpiryDate(
          subscriptionDuration.trim().toLowerCase(), currentDate.toDate());

      // Determine subscription status
      String subscriptionStatus =
          subscriptionName.trim().toLowerCase() == 'free'
              ? 'active'
              : 'pending';

      // Check if the user already has an active subscription
      final existingSubscription =
          await userSubscriptions.where('user_id', isEqualTo: userId).get();

      String userSubscriptionId = ""; // Store the latest subscription ID
      String latestStatus = "pending"; // Default status

      if (existingSubscription.docs.isNotEmpty) {
        // Update the existing subscription
        userSubscriptionId = existingSubscription.docs.first.id;
        await userSubscriptions.doc(userSubscriptionId).update({
          'subscription_id': subscriptionId,
          'plan_name': subscriptionName,
          'plan_price': subscriptionPrice,
          'plan_duration': subscriptionDuration,
          'subscription_status': subscriptionStatus,
          'start_date': currentDate,
          'end_date': endDate,
          'updated_at': currentDate,
        });

        latestStatus = subscriptionStatus;
        print('Subscription updated successfully.');
      } else {
        // Create a new subscription
        DocumentReference newSubscription = await userSubscriptions.add({
          'user_id': userId,
          'subscription_id': subscriptionId,
          'plan_name': subscriptionName,
          'plan_price': subscriptionPrice,
          'plan_duration': subscriptionDuration,
          'subscription_status': subscriptionStatus,
          'start_date': currentDate,
          'end_date': endDate,
          'created_at': currentDate,
        });

        userSubscriptionId = newSubscription.id;

        // Update document with its own ID
        await newSubscription
            .update({'user_subscription_id': userSubscriptionId});

        latestStatus = subscriptionStatus;
        print('Subscription created successfully.');
      }
      final existingHistory = await historyTable
          .where('user_id', isEqualTo: userId)
          .where('subscription_id', isEqualTo: subscriptionId)
          .get();

      if (existingHistory.docs.isNotEmpty) {
        // Update existing history record
        await historyTable.doc(existingHistory.docs.first.id).update({
          'plan_name': subscriptionName,
          'plan_price': subscriptionPrice,
          'plan_duration': subscriptionDuration,
          'subscription_status': subscriptionStatus,
          'start_date': currentDate,
          'end_date': endDate,
          'updated_at': currentDate,
          'user_subscription_id': userSubscriptionId,
        });

        print('Subscription history updated successfully.');
      } else {
        await historyTable.add({
          'user_id': userId,
          'subscription_id': subscriptionId,
          'plan_name': subscriptionName,
          'plan_price': subscriptionPrice,
          'plan_duration': subscriptionDuration,
          'subscription_status': subscriptionStatus,
          'start_date': currentDate,
          'end_date': endDate,
          'created_at': currentDate,
          'user_subscription_id': userSubscriptionId,
        });

        print(
            'Subscription history added successfully. Status: $latestStatus, Subscription ID: $userSubscriptionId');
      }
      // ✅ Ensure a valid return type
      return [latestStatus, userSubscriptionId];
    } catch (e) {
      print('Error during subscription processing: ${e.toString()}');
      return ["error", ""];
    }
  }

  Timestamp getExpiryDate(String planDuration, DateTime currentDate) {
    final Map<String, int> durationMap = {
      '1 month': 30,
      '2 months': 60,
      '3 months': 91,
      '6 months': 183,
      '1 year': 365,
      '2 years': 730,
      '5 years': 1825,
    };

    if (durationMap.containsKey(planDuration)) {
      return Timestamp.fromDate(
          currentDate.add(Duration(days: durationMap[planDuration]!)));
    }

    throw ArgumentError('Invalid plan duration: $planDuration');
  }

  Future<String> uploadSubscriptionReceipt({
    required String usersSubscriptionId,
    required File image,
  }) async {
    String subscriptionStatus = 'inactive';
    try {
      // Get application directory
      Directory appDocDir = await getApplicationDocumentsDirectory();
      String appDocPath = appDocDir.path;

      // Define local file path
      String fileName = "receipt_$usersSubscriptionId.jpg";
      String localFilePath = "$appDocPath/$fileName";

      print('🛣️🛣️$localFilePath');
      await image.copy(localFilePath);
      // Query Firestore for the subscription
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('user_subscriptions')
          .where('user_subscription_id', isEqualTo: usersSubscriptionId)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        await querySnapshot.docs.first.reference.update({
          'payment_status': 'pending',
          'subscription_receipt_path': localFilePath, // Save Local Path
          'payment_date': Timestamp.now(),
        });
        subscriptionStatus = querySnapshot.docs.first['subscription_status'];
        return subscriptionStatus;
      } else {
        Fluttertoast.showToast(msg: "❌ No matching subscription found.");
        return subscriptionStatus;
      }
    } catch (e) {
      print("❎ Error saving receipt locally: $e");
      return subscriptionStatus;
    }
  }

  Future<UserModel?> getCurrentUser() async {
    try {
      User? firebaseUser = _auth.currentUser;
      if (firebaseUser == null) return null;

      String uid = firebaseUser.uid;

      // Fetch user data from Firestore
      DocumentSnapshot snapshot =
          await FirebaseFirestore.instance.collection('users').doc(uid).get();

      if (snapshot.exists) {
        // Convert Firestore document to UserModel
        UserModel user =
            UserModel.fromJson(snapshot.data() as Map<String, dynamic>);

        // **Ensure the authState is logged in**
        user = user.copyWith(authState: AuthState.loggedIn);

        // Optionally update user data in Firestore if needed (you can skip this if no updates are required)
        await _firebase.collection('users').doc(uid).set(user.toJson());

        return user;
      } else {
        return null; // User does not exist in Firestore
      }
    } catch (e) {
      throw Exception("Error fetching user data: ${e.toString()}");
    }
  }

  //update profile
  Future<void> updateUserDetails(UserModel updatedUser) async {
    try {
      final Map<String, dynamic> userData = updatedUser.toJson();

      // ✅ Firestore mein user details update karo
      await _firebase
          .collection('users') // Firestore collection
          .doc(updatedUser.uid) // User ID as document reference
          .update(userData); // Updating user data

      print("✅ User details updated successfully in Firestore.");
    } catch (e) {
      print("❌ Failed to update user details: ${e.toString()}");
      throw Exception("Failed to update user details: ${e.toString()}");
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      throw Exception("Error sending password reset email: ${e.toString()}");
    }
  }

  //change password

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      // Get the current logged-in user
      User? user = _auth.currentUser;

      if (user == null) {
        throw Exception("No user logged in");
      }

      // Log the email to verify the email used for re-authentication
      print("Re-authenticating user: ${user.email}");

      // Re-authenticate the user with current password
      AuthCredential credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      print("Changing password for email: ${user.email}");
      print("Re-authenticating with provided password: $currentPassword");

      // Perform re-authentication
      await user.reauthenticateWithCredential(credential);

      // Now change the password
      await user.updatePassword(newPassword);
      print("Password changed successfully!");

      // Optionally, update the password in the database as well
      DocumentReference userDoc =
          FirebaseFirestore.instance.collection('users').doc(user.uid);

      // Check if the user exists in Firestore
      DocumentSnapshot userSnapshot = await userDoc.get();

      if (userSnapshot.exists) {
        await userDoc.update({'password': newPassword});
        print("User password updated in the database.");
      } else {
        throw Exception("User data not found in the database.");
      }
    } catch (e) {
      print("Error changing password: ${e.toString()}");
      throw Exception("Error changing password: ${e.toString()}");
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw Exception("Error during logout: ${e.toString()}");
    }
  }

  // In AuthService
  Future<void> deleteAccount({
    required String email,
    required String password,
  }) async {
    try {
      User? user = _auth.currentUser;

      if (user == null) {
        throw Exception("No user logged in");
      }

      // 🔑 Re-authenticate with provided password
      AuthCredential credential =
          EmailAuthProvider.credential(email: email, password: password);
      await user.reauthenticateWithCredential(credential);

      // 🗑 Delete user document from Firestore
      await _firebase.collection('users').doc(user.uid).delete();

      // 🗑 Delete user from Authentication
      await user.delete();

      print("✅ Account deleted successfully.");
    } catch (e) {
      print("❌ Error deleting account: $e");
      throw Exception("Error deleting account: ${e.toString()}");
    }
  }
}
