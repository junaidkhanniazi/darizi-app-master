class OrderModel {
  final String orderId;
  final String clientId;
  final String userName;
  final String clothingType;
  final String status;
  final double price; // Price is the total amount
  final String dueDate;
  final String phoneNumber; // Added phone number
  final String address; // Added address
  final double advanceAmount; // Added advance amount
  final double dueAmount; // Added due amount
  final String specialInstruction; // Added special instruction
  final String orderNumber; // New Order Number Field

  OrderModel({
    required this.orderId,
    required this.clientId,
    required this.userName,
    required this.clothingType,
    required this.status,
    required this.price,
    required this.dueDate,
    required this.phoneNumber,
    required this.address,
    required this.advanceAmount,
    required this.dueAmount,
    required this.specialInstruction,
    required this.orderNumber, // Initialize order number
  });

  // Convert Firebase data to OrderModel
factory OrderModel.fromMap(Map<String, dynamic> map, String firebaseKey) {
  return OrderModel(
    orderId: map['orderId'] ?? firebaseKey,  // ✅ Assign Firebase key if orderId is missing
    clientId: map['clientId'] ?? '',
    userName: map['userName'] ?? '',
    clothingType: map['clothingType'] ?? '',
    status: map['status'] ?? 'Received',
    price: (map['price'] ?? 0).toDouble(),
    dueDate: map['dueDate'] ?? '',
    phoneNumber: map['phoneNumber'] ?? '',
    address: map['address'] ?? '',
    advanceAmount: (map['advanceAmount'] ?? 0).toDouble(),
    dueAmount: (map['dueAmount'] ?? 0).toDouble(),
    specialInstruction: map['specialInstruction'] ?? '',
    orderNumber: map['orderNumber'] ?? '',
  );
}

  // Create a copy of OrderModel with updated fields
  OrderModel copyWith({
    String? orderId,
    String? clientId,
    String? userName,
    String? clothingType,
    String? status,
    double? price,
    String? dueDate,
    String? phoneNumber,
    String? address,
    double? advanceAmount,
    double? dueAmount,
    String? specialInstruction,
    String? orderNumber,
  }) {
    return OrderModel(
      orderId: orderId ?? this.orderId,
      clientId: clientId ?? this.clientId,
      userName: userName ?? this.userName,
      clothingType: clothingType ?? this.clothingType,
      status: status ?? this.status,
      price: price ?? this.price,
      dueDate: dueDate ?? this.dueDate,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      advanceAmount: advanceAmount ?? this.advanceAmount,
      dueAmount: dueAmount ?? this.dueAmount,
      specialInstruction: specialInstruction ?? this.specialInstruction,
      orderNumber: orderNumber ?? this.orderNumber,
    );
  }

  // Convert OrderModel to Firebase format
  Map<String, dynamic> toMap() {
    return {
      'orderId': orderId,
      'clientId': clientId,
      'userName': userName,
      'clothingType': clothingType,
      'status': status,
      'price': price,
      'dueDate': dueDate,
      'phoneNumber': phoneNumber,
      'address': address,
      'advanceAmount': advanceAmount,
      'dueAmount': dueAmount,
      'specialInstruction': specialInstruction,
      'orderNumber': orderNumber, // Save order number
    };
  }
}
