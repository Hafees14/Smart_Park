import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';
import '../../core/constants/api_endpoints.dart';
import '../models/parking_space_model.dart';

/// FR-3 / FR-4: listing creation (owner) and search/discovery (driver).
class ParkingRepository {
  ParkingRepository(this._dio);
  final Dio _dio;

  Future<List<ParkingSpaceModel>> search({
    required double lat,
    required double lng,
    double radiusKm = 2.0,
    double? maxPrice,
    String? vehicleType,
  }) async {
    final res = await _dio.get(ApiEndpoints.parkingSearch, queryParameters: {
      'lat': lat,
      'lng': lng,
      'radiusKm': radiusKm,
      if (maxPrice != null) 'maxPrice': maxPrice,
      if (vehicleType != null) 'vehicleType': vehicleType,
    });
    return (res.data['results'] as List)
        .map((e) => ParkingSpaceModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ParkingSpaceModel> getById(String id) async {
    final res = await _dio.get(ApiEndpoints.parkingSpaceById(id));
    return ParkingSpaceModel.fromJson(res.data as Map<String, dynamic>);
  }

  Future<ParkingSpaceModel> create({
    required String title,
    required String description,
    required String address,
    required double latitude,
    required double longitude,
    required double pricePerHour,
  }) async {
    final res = await _dio.post(ApiEndpoints.parkingSpaces, data: {
      'title': title,
      'description': description,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'pricePerHour': pricePerHour,
    });
    return ParkingSpaceModel.fromJson(res.data as Map<String, dynamic>);
  }

  Future<List<ParkingSpaceModel>> myListings() async {
    final res = await _dio.get(ApiEndpoints.parkingSpaces, queryParameters: {'mine': true});
    return (res.data['results'] as List)
        .map((e) => ParkingSpaceModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

final parkingRepository = ParkingRepository(ApiClient.instance.dio);
