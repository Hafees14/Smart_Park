import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/errors/app_exceptions.dart';
import '../models/booking_model.dart';

/// FR-5 / FR-6 / FR-7 / FR-8: booking creation, extension, and buffer
/// rules. All overlap/buffer validation is enforced authoritatively on
/// the server (BookingManager in the UML design) — the client only
/// surfaces the result. This prevents a modified client from ever
/// creating an overlapping booking.
class BookingRepository {
  BookingRepository(this._dio);
  final Dio _dio;

  Future<BookingModel> create(BookingModel draft) async {
    try {
      final res = await _dio.post(ApiEndpoints.bookings, data: draft.toCreateJson());
      return BookingModel.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        throw BookingConflictException(
          e.response?.data?['message']?.toString() ?? 'This slot is no longer available.',
        );
      }
      rethrow;
    }
  }

  Future<BookingModel> extend(String bookingId, DateTime newEndTime, {bool usePremiumBuffer = false}) async {
    final res = await _dio.post(ApiEndpoints.bookingExtend(bookingId), data: {
      'newEndTime': newEndTime.toIso8601String(),
      'usePremiumBuffer': usePremiumBuffer,
    });
    return BookingModel.fromJson(res.data as Map<String, dynamic>);
  }

  Future<List<BookingModel>> myBookings() async {
    final res = await _dio.get(ApiEndpoints.bookings);
    return (res.data['results'] as List)
        .map((e) => BookingModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<BookingModel> getById(String id) async {
    final res = await _dio.get(ApiEndpoints.bookingById(id));
    return BookingModel.fromJson(res.data as Map<String, dynamic>);
  }
}

final bookingRepository = BookingRepository(ApiClient.instance.dio);
