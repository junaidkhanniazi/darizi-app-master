class ClientModel {
  String id;
  String name;
  String email;
  String phone;
  String address;
  String gender;
  String clothingType;
  bool isUrgent;
  bool measurementGiven;
  String armLengthType;
  Map<String, Map<String, double>> measurements; // Clothing Type → Measurements
  double totalAmount;
  double advancedAmount;
  double dueAmount;
  String userId; // Added to identify which user this client belongs to

  ClientModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.gender,
    required this.clothingType,
    this.isUrgent = false,
    this.measurementGiven = false,
    this.armLengthType = "Half",
    this.measurements = const {}, // Default empty map
    this.totalAmount = 0.0,
    this.advancedAmount = 0.0,
    this.dueAmount = 0.0,
    required this.userId, // userId to associate client with a user
  });

  ClientModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? address,
    String? gender,
    String? clothingType,
    bool? isUrgent,
    bool? measurementGiven,
    String? armLengthType,
    Map<String, Map<String, double>>? measurements,
    double? totalAmount,
    double? advancedAmount,
    double? dueAmount,
    String? userId, // userId to identify which user the client belongs to
  }) {
    return ClientModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      gender: gender ?? this.gender,
      clothingType: clothingType ?? this.clothingType,
      isUrgent: isUrgent ?? this.isUrgent,
      measurementGiven: measurementGiven ?? this.measurementGiven,
      armLengthType: armLengthType ?? this.armLengthType,
      measurements: measurements ?? this.measurements,
      totalAmount: totalAmount ?? this.totalAmount,
      advancedAmount: advancedAmount ?? this.advancedAmount,
      dueAmount: dueAmount ?? this.dueAmount,
      userId: userId ?? this.userId, // Assign userId
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'gender': gender,
      'clothingType': clothingType,
      'isUrgent': isUrgent,
      'measurementGiven': measurementGiven,
      'armLengthType': armLengthType,
      'measurements': {clothingType: measurements[clothingType] ?? {}},
      'totalAmount': totalAmount,
      'advancedAmount': advancedAmount,
      'dueAmount': dueAmount,
      'userId': userId, // Store userId to link client with user
    };
  }

  factory ClientModel.fromMap(Map<String, dynamic> map) {
    return ClientModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      address: map['address'] ?? '',
      gender: map['gender'] ?? '',
      clothingType: map['clothingType'] ?? '',
      isUrgent: map['isUrgent'] ?? false,
      measurementGiven: map['measurementGiven'] ?? false,
      armLengthType: map['armLengthType'] ?? 'Half',
      measurements: _parseMeasurements(map['measurements']),
      totalAmount: (map['totalAmount'] ?? 0).toDouble(),
      advancedAmount: (map['advancedAmount'] ?? 0).toDouble(),
      dueAmount: (map['dueAmount'] ?? 0).toDouble(),
      userId: map['userId'] ?? '', // Fetch userId from the map
    );
  }

  static Map<String, Map<String, double>> _parseMeasurements(dynamic data) {
    if (data == null || data is! Map) {
      // Not a nested map: return empty
      return {};
    }

    final Map<String, Map<String, double>> parsedMeasurements = {};

    (data).forEach((clothingType, measurementsMap) {
      if (measurementsMap is! Map) return;

      final inner = <String, double>{};
      (measurementsMap).forEach((key, value) {
        inner[key.toString()] = _parseToDouble(value);
      });

      parsedMeasurements[clothingType.toString()] = inner;
    });

    return parsedMeasurements;
  }

  static double _parseToDouble(dynamic value) {
    if (value is int) return value.toDouble();
    if (value is double) return value;
    return double.tryParse(value.toString()) ?? 0.0;
  }
}
