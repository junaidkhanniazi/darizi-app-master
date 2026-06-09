class MeasurementModel {
  String id;
  String gender;
  String clothingType;
  Map<String, double> measurements;
  DateTime createdAt;

  MeasurementModel({
    required this.id,
    required this.gender,
    required this.clothingType,
    required this.measurements,
    required this.createdAt,
  });

  MeasurementModel copyWith({
    String? id,
    String? gender,
    String? clothingType,
    Map<String, double>? measurements,
    DateTime? createdAt,
  }) {
    return MeasurementModel(
      id: id ?? this.id,
      gender: gender ?? this.gender,
      clothingType: clothingType ?? this.clothingType,
      measurements: measurements ?? this.measurements,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "gender": gender,
      "clothingType": clothingType,
      "measurements": measurements,
      "createdAt": createdAt.millisecondsSinceEpoch,
    };
  }

  factory MeasurementModel.fromMap(Map<String, dynamic> map) {
    return MeasurementModel(
      id: map["id"] ?? "",
      gender: map["gender"] ?? "",
      clothingType: map["clothingType"] ?? "",
      measurements: Map<String, double>.from(
        (map["measurements"] ?? {}).map(
          (key, value) => MapEntry(key, (value as num).toDouble()),
        ),
      ),
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        map["createdAt"] ?? DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }
}