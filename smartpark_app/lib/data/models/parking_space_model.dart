class ParkingSpaceModel {
  ParkingSpaceModel({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.description,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.pricePerHour,
    required this.images,
    this.isActive = true,
    this.distanceMeters,
  });

  final String id;
  final String ownerId;
  final String title;
  final String description;
  final String address;
  final double latitude;
  final double longitude;
  final double pricePerHour;
  final List<String> images;
  final bool isActive;
  final double? distanceMeters; // populated by search results only

  factory ParkingSpaceModel.fromJson(Map<String, dynamic> json) => ParkingSpaceModel(
        id: json['id'] as String,
        ownerId: json['ownerId'] as String,
        title: json['title'] as String,
        description: json['description'] as String? ?? '',
        address: json['address'] as String,
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        pricePerHour: (json['pricePerHour'] as num).toDouble(),
        images: (json['images'] as List?)?.map((e) => e as String).toList() ?? [],
        isActive: json['isActive'] as bool? ?? true,
        distanceMeters: (json['distanceMeters'] as num?)?.toDouble(),
      );
}
