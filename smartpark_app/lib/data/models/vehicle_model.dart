enum VehicleType { car, motorcycle, van, suv, ev }

class VehicleModel {
  VehicleModel({
    required this.id,
    required this.userId,
    required this.registrationNumber,
    required this.type,
  });

  final String id;
  final String userId;
  final String registrationNumber;
  final VehicleType type;

  factory VehicleModel.fromJson(Map<String, dynamic> json) => VehicleModel(
        id: json['id'] as String,
        userId: json['userId'] as String,
        registrationNumber: json['registrationNumber'] as String,
        type: VehicleType.values.firstWhere(
          (t) => t.name == json['vehicleType'],
          orElse: () => VehicleType.car,
        ),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'registrationNumber': registrationNumber,
        'vehicleType': type.name,
      };
}
