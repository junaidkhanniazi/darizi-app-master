class OrderModel {
  String orderId;
  String clientId;
  String measurementId;

  String clothingType;
  bool isUrgent;
  bool measurementGiven;
  String armLengthType;

  double totalAmount;
  double advancedAmount;
  double dueAmount;

  String dueDate;
  String userName;
  String phoneNumber;
  String address;
  String specialInstruction;
  String orderNumber;
  String status;

  OrderModel({
    required this.orderId,
    required this.clientId,
    required this.measurementId,
    required this.clothingType,
    required this.isUrgent,
    required this.measurementGiven,
    required this.armLengthType,
    required this.totalAmount,
    required this.advancedAmount,
    required this.dueAmount,
    required this.dueDate,
    required this.userName,
    required this.phoneNumber,
    required this.address,
    required this.specialInstruction,
    required this.orderNumber,
    this.status = "Received",
  });

  OrderModel copyWith({
    String? orderId,
    String? clientId,
    String? measurementId,
    String? clothingType,
    bool? isUrgent,
    bool? measurementGiven,
    String? armLengthType,
    double? totalAmount,
    double? advancedAmount,
    double? dueAmount,
    String? dueDate,
    String? userName,
    String? phoneNumber,
    String? address,
    String? specialInstruction,
    String? orderNumber,
    String? status,
  }) {
    return OrderModel(
      orderId: orderId ?? this.orderId,
      clientId: clientId ?? this.clientId,
      measurementId: measurementId ?? this.measurementId,
      clothingType: clothingType ?? this.clothingType,
      isUrgent: isUrgent ?? this.isUrgent,
      measurementGiven: measurementGiven ?? this.measurementGiven,
      armLengthType: armLengthType ?? this.armLengthType,
      totalAmount: totalAmount ?? this.totalAmount,
      advancedAmount: advancedAmount ?? this.advancedAmount,
      dueAmount: dueAmount ?? this.dueAmount,
      dueDate: dueDate ?? this.dueDate,
      userName: userName ?? this.userName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      specialInstruction: specialInstruction ?? this.specialInstruction,
      orderNumber: orderNumber ?? this.orderNumber,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "orderId": orderId,
      "clientId": clientId,
      "measurementId": measurementId,
      "clothingType": clothingType,
      "isUrgent": isUrgent,
      "measurementGiven": measurementGiven,
      "armLengthType": armLengthType,
      "totalAmount": totalAmount,
      "advancedAmount": advancedAmount,
      "dueAmount": dueAmount,
      "dueDate": dueDate,
      "userName": userName,
      "phoneNumber": phoneNumber,
      "address": address,
      "specialInstruction": specialInstruction,
      "orderNumber": orderNumber,
      "status": status,
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map, String firebaseKey) {
    return OrderModel(
      orderId: map["orderId"] ?? firebaseKey,
      clientId: map["clientId"] ?? "",
      measurementId: map["measurementId"] ?? "",
      clothingType: map["clothingType"] ?? "",
      isUrgent: map["isUrgent"] ?? false,
      measurementGiven: map["measurementGiven"] ?? false,
      armLengthType: map["armLengthType"] ?? "Half",
      totalAmount: (map["totalAmount"] ?? 0).toDouble(),
      advancedAmount: (map["advancedAmount"] ?? 0).toDouble(),
      dueAmount: (map["dueAmount"] ?? 0).toDouble(),
      dueDate: map["dueDate"] ?? "",
      userName: map["userName"] ?? "",
      phoneNumber: map["phoneNumber"] ?? "",
      address: map["address"] ?? "",
      specialInstruction: map["specialInstruction"] ?? "",
      orderNumber: map["orderNumber"] ?? "",
      status: map["status"] ?? "Received",
    );
  }
}