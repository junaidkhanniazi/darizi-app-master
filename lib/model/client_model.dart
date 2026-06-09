class ClientModel {
  String id;
  String name;
  String phone;
  String address;
  String userId;

  ClientModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    required this.userId,
  });

  ClientModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? address,
    String? gender,
    String? userId,
  }) {
    return ClientModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      userId: userId ?? this.userId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "name": name,
      "phone": phone,
      "address": address,
      "userId": userId,
    };
  }

  factory ClientModel.fromMap(Map<String, dynamic> map) {
    return ClientModel(
      id: map["id"] ?? "",
      name: map["name"] ?? "",
      phone: map["phone"] ?? "",
      address: map["address"] ?? "",
      userId: map["userId"] ?? "",
    );
  }
}