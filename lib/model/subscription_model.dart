class SubscriptionModel {
  String id;
  String userId;
  String planName;
  List<String> planDetails;
  String planPrice;
  String planDuration;

  SubscriptionModel({
    required this.id,
    required this.userId,
    required this.planName,
    required this.planPrice,
    required this.planDuration,
    this.planDetails = const [],
  });

  SubscriptionModel copyWith({
    String? id,
    String? userId,
    String? planName,
    List<String>? planDetails,
    String? planPrice,
    String? planDuration,
  }) {
    return SubscriptionModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      planName: planName ?? this.planName,
      planDetails: planDetails ?? this.planDetails,
      planPrice: planPrice ?? this.planPrice,
      planDuration: planDuration ?? this.planDuration,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'planName': planName,
      'planDetails': planDetails,
      'planPrice': planPrice,
      'planDuration': planDuration,
    };
  }

  factory SubscriptionModel.fromMap(Map<String, dynamic> map, String id) {
    return SubscriptionModel(
      id: id,
      userId: map['userId'] ??
          map['user_id'] ??
          '', // Handling different possible keys
      planName: map['planName'] ??
          map['plan_name'] ??
          '', // Ensure correct key mapping
      planPrice: map['planPrice']?.toString() ??
          map['plan_price']?.toString() ??
          '0.0',
      planDuration: map['planDuration'] ?? map['plan_duration'] ?? '',
      planDetails: (map['planDetails'] ?? map['plan_details'] ?? [])
          .map<String>((item) =>
              item.toString()) // Convert Firestore array into List<String>
          .toList(),
    );
  }
}
