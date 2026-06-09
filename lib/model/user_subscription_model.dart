import 'package:cloud_firestore/cloud_firestore.dart';
import 'user_model.dart'; // Import your UserModel
import 'subscription_model.dart'; // Import your SubscriptionModel

class UserSubscriptionModel {
  final String userSubscriptionId;
  final String userId;
  final String subscriptionId;
  final String paymentStatus;
  final String subscriptionReceiptPath;
  final DateTime paymentDate;
  final double amountPaid;
  final String subscriptionStatus;
  final DateTime startDate;
  final DateTime endDate;

  final UserModel? user; // Add user reference
  final SubscriptionModel? subscription; // Add subscription reference

  UserSubscriptionModel({
    required this.userSubscriptionId,
    required this.userId,
    required this.subscriptionId,
    required this.paymentStatus,
    required this.subscriptionReceiptPath,
    required this.paymentDate,
    required this.amountPaid,
    required this.subscriptionStatus,
    required this.startDate,
    required this.endDate,
    this.user, // Optional user field
    this.subscription, // Optional subscription field
  });

  Map<String, dynamic> toMap() {
    return {
      'user_subscription_id': userSubscriptionId,
      'user_id': userId,
      'subscription_id': subscriptionId,
      'payment_status': paymentStatus,
      'subscription_receipt_path': subscriptionReceiptPath,
      'payment_date': Timestamp.fromDate(paymentDate),
      'amount_paid': amountPaid,
      'subscription_status': subscriptionStatus,
      'start_date': Timestamp.fromDate(startDate),
      'end_date': Timestamp.fromDate(endDate),
    };
  }

  factory UserSubscriptionModel.fromMap(Map<String, dynamic> map, String id) {
    return UserSubscriptionModel(
      userSubscriptionId: id,
      userId: map['user_id'] ?? '',
      subscriptionId: map['subscription_id'] ?? '',
      paymentStatus: map['payment_status'] ?? '',
      subscriptionReceiptPath: map['subscription_receipt_path'] ?? '',
      paymentDate: (map['payment_date'] is Timestamp)
          ? (map['payment_date'] as Timestamp).toDate()
          : DateTime.now(), // Default value

      amountPaid: (map['amount_paid'] is num)
          ? (map['amount_paid'] as num).toDouble()
          : double.tryParse(map['amount_paid']?.toString() ?? '') ?? 0.0,

      subscriptionStatus: map['subscription_status'] ?? '',

      startDate: (map['start_date'] is Timestamp)
          ? (map['start_date'] as Timestamp).toDate()
          : DateTime.now(), // Default value

      endDate: (map['end_date'] is Timestamp)
          ? (map['end_date'] as Timestamp).toDate()
          : DateTime.now(), // Default value
    );
  }

  UserSubscriptionModel copyWith({
    UserModel? user,
    SubscriptionModel? subscription,
  }) {
    return UserSubscriptionModel(
      userSubscriptionId: userSubscriptionId,
      userId: userId,
      subscriptionId: subscriptionId,
      paymentStatus: paymentStatus,
      subscriptionReceiptPath: subscriptionReceiptPath,
      paymentDate: paymentDate,
      amountPaid: amountPaid,
      subscriptionStatus: subscriptionStatus,
      startDate: startDate,
      endDate: endDate,
      user: user ?? this.user,
      subscription: subscription ?? this.subscription,
    );
  }
}
