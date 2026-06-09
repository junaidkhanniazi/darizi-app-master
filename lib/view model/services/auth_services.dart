import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:tailor_managment_system/model/user_model.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:intl/intl.dart'; // To handle date formatting

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firebase = FirebaseFirestore.instance;

  Future<bool> isUserOnFreePlan(String userId) async {
    // Field names must match what processSubscription writes (snake_case).
    // Scoped to the ACTIVE doc so a superseded/old free record doesn't count.
    final doc = await FirebaseFirestore.instance
        .collection('user_subscriptions')
        .where('user_id', isEqualTo: userId)
        .where('subscription_status', isEqualTo: 'active')
        .where('plan_price', isEqualTo: '0')
        .get();

    return doc.docs.isNotEmpty;
  }

  Future<String> checkSubscriptionStatus(String userId) async {
    String SubscriptionStatus = 'inactive';
    try {
      // Prefer the ACTIVE entitlement so a separate pending upgrade request can
      // never downgrade the user's access. Fall back to any subscription doc
      // (e.g. pending/expired) only when there is no active one.
      QuerySnapshot subscriptionSnapshot = await FirebaseFirestore.instance
          .collection('user_subscriptions')
          .where('user_id', isEqualTo: userId)
          .where('subscription_status', isEqualTo: 'active')
          .limit(1)
          .get();
      if (subscriptionSnapshot.docs.isEmpty) {
        subscriptionSnapshot = await FirebaseFirestore.instance
            .collection('user_subscriptions')
            .where('user_id', isEqualTo: userId)
            .limit(1)
            .get();
      }

      if (subscriptionSnapshot.docs.isNotEmpty) {
        var subscription =
            subscriptionSnapshot.docs.first.data() as Map<String, dynamic>;
        // Get the subscription status and expiration date (null-safe).
        final String subscriptionStatus =
            (subscription['subscription_status'] as String?) ?? 'inactive';
        final Timestamp? endDateTimestamp =
            subscription['end_date'] as Timestamp?;
        final DateTime currentDate = DateTime.now();

        SubscriptionStatus = subscriptionStatus;

        if (subscriptionStatus == 'active' && endDateTimestamp != null) {
          final DateTime endDate = endDateTimestamp.toDate();
          final Duration difference = endDate.difference(currentDate);
          if (difference.inDays <= 7 && difference.inDays > 0) {
            // await sendEmailReminder(userId);
          }
          if (difference.isNegative) {
            // Subscription lapsed: persist AND return 'expired' so the caller
            // routes the user to renew (previously returned stale 'active').
            await _updateSubscriptionStatus(userId, 'expired');
            return 'expired';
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

      // Auto-assign the Free plan so the shop owner can use all features
      // immediately (they're prompted to upgrade once they hit the limit).
      await _assignFreePlan();

      // Send email verification to the user
      await userCredential.user!.sendEmailVerification();

      return userModel;
    } catch (e) {
      throw Exception("Error during signup: ${e.toString()}");
    }
  }

  // Finds the configured Free plan (price "0") and activates it for the
  // currently signed-in user so they can use all features right away.
  // No-op if no Free plan is configured.
  Future<void> _assignFreePlan() async {
    try {
      final freePlan = await _firebase
          .collection('subscriptions')
          .where('planPrice', isEqualTo: '0')
          .limit(1)
          .get();
      if (freePlan.docs.isEmpty) return;

      final plan = freePlan.docs.first;
      final data = plan.data();
      await processSubscription(
        subscriptionId: plan.id,
        subscriptionName: (data['planName'] ?? 'Free').toString(),
        subscriptionDuration: (data['planDuration'] ?? '1 month').toString(),
        subscriptionPrice: '0',
      );
    } catch (e) {
      print("Free plan auto-assignment skipped: $e");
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
      // String subscriptionStatus =
      //     subscriptionName.trim().toLowerCase() == 'free'
      //         ? 'active'
      //         : 'pending';

      final bool isFree = subscriptionPrice == "0";
      final String subscriptionStatus = isFree ? "active" : "pending";

      // Does the user already have a live (active) entitlement?
      final activeSnap = await userSubscriptions
          .where('user_id', isEqualTo: userId)
          .where('subscription_status', isEqualTo: 'active')
          .limit(1)
          .get();
      final bool hasActive = activeSnap.docs.isNotEmpty;

      String userSubscriptionId = "";
      String latestStatus = subscriptionStatus;

      if (!isFree && hasActive) {
        // ---- UPGRADE ----
        // The shop owner already has an active plan. Stage the new (paid) plan
        // as a SEPARATE pending request and leave the active plan untouched, so
        // they keep full access (and their current customer limit) until an
        // admin approves the payment. On approval the new plan supersedes the
        // old one (see AdminServices.approveSubscription).
        final pendingSnap = await userSubscriptions
            .where('user_id', isEqualTo: userId)
            .where('subscription_status', isEqualTo: 'pending')
            .limit(1)
            .get();

        final Map<String, dynamic> payload = {
          'user_id': userId,
          'subscription_id': subscriptionId,
          'plan_name': subscriptionName,
          'plan_price': subscriptionPrice,
          'plan_duration': subscriptionDuration,
          'subscription_status': 'pending',
          'payment_status': 'awaiting_receipt',
          'start_date': currentDate,
          'end_date': endDate,
          'updated_at': currentDate,
        };

        if (pendingSnap.docs.isNotEmpty) {
          // Replace any earlier (unapproved) upgrade request.
          userSubscriptionId = pendingSnap.docs.first.id;
          await userSubscriptions.doc(userSubscriptionId).update(payload);
        } else {
          final ref = await userSubscriptions
              .add({...payload, 'created_at': currentDate});
          userSubscriptionId = ref.id;
          await ref.update({'user_subscription_id': userSubscriptionId});
        }
        latestStatus = 'pending';
        print('Upgrade request staged (active plan preserved).');
      } else {
        // ---- INITIAL subscription (free signup, or no active entitlement) ----
        final existing = await userSubscriptions
            .where('user_id', isEqualTo: userId)
            .limit(1)
            .get();

        final Map<String, dynamic> payload = {
          'subscription_id': subscriptionId,
          'plan_name': subscriptionName,
          'plan_price': subscriptionPrice,
          'plan_duration': subscriptionDuration,
          'subscription_status': subscriptionStatus,
          'start_date': currentDate,
          'end_date': endDate,
          'updated_at': currentDate,
        };

        if (existing.docs.isNotEmpty) {
          userSubscriptionId = existing.docs.first.id;
          await userSubscriptions.doc(userSubscriptionId).update(payload);
        } else {
          final ref = await userSubscriptions
              .add({'user_id': userId, ...payload, 'created_at': currentDate});
          userSubscriptionId = ref.id;
          await ref.update({'user_subscription_id': userSubscriptionId});
        }
        latestStatus = subscriptionStatus;
        print('Subscription created/updated successfully.');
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
    // Calendar-accurate durations (in months) rather than fixed-day
    // approximations, so e.g. a "3 month" plan bought on Jan 15 expires Apr 15.
    final Map<String, int> monthsMap = {
      '1 month': 1,
      '2 months': 2,
      '3 months': 3,
      '6 months': 6,
      '1 year': 12,
      '2 years': 24,
      '5 years': 60,
    };

    final int? months = monthsMap[planDuration];
    if (months == null) {
      throw ArgumentError('Invalid plan duration: $planDuration');
    }

    // DateTime normalises month overflow into the year automatically.
    final DateTime expiry = DateTime(
      currentDate.year,
      currentDate.month + months,
      currentDate.day,
      currentDate.hour,
      currentDate.minute,
      currentDate.second,
    );
    return Timestamp.fromDate(expiry);
  }

  Future<String> uploadSubscriptionReceipt({
    required String usersSubscriptionId,
    required File image,
  }) async {
    String subscriptionStatus = 'inactive';
    try {
      final String? uid = _auth.currentUser?.uid;
      if (uid == null) {
        Fluttertoast.showToast(
            msg: "❌ You must be logged in to upload a receipt.");
        return subscriptionStatus;
      }

      // Upload the receipt to Firebase Storage so the admin can view it from
      // ANY device. We persist the download URL, not a device-local path.
      final Reference storageRef = FirebaseStorage.instance
          .ref()
          .child('receipts/$uid/$usersSubscriptionId.jpg');
      final TaskSnapshot task = await storageRef.putFile(
        image,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      final String downloadUrl = await task.ref.getDownloadURL();

      // Query Firestore for the subscription. Scoped by user_id so the query is
      // provably the caller's own doc (the security rules reject a query that
      // filters only on user_subscription_id).
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('user_subscriptions')
          .where('user_id', isEqualTo: uid)
          .where('user_subscription_id', isEqualTo: usersSubscriptionId)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        await querySnapshot.docs.first.reference.update({
          'payment_status': 'pending',
          'subscription_receipt_path': downloadUrl, // Cloud Storage URL
          'payment_date': Timestamp.now(),
        });
        subscriptionStatus = querySnapshot.docs.first['subscription_status'];
        return subscriptionStatus;
      } else {
        Fluttertoast.showToast(msg: "❌ No matching subscription found.");
        return subscriptionStatus;
      }
    } catch (e) {
      print("❎ Error uploading receipt: $e");
      Fluttertoast.showToast(
          msg: "❌ Failed to upload receipt. Please try again.");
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

      // Re-authenticate the user with their current password (never logged).
      AuthCredential credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );

      // Perform re-authentication
      await user.reauthenticateWithCredential(credential);

      // Change the password in Firebase Auth (the ONLY credential store).
      // The password is never written to Firestore.
      await user.updatePassword(newPassword);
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
