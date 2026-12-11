enum BookingStatus { pending, confirmed, active, completed, cancelled, extended }

class BookingModel {
  BookingModel({
    required this.id,
    required this.driverId,
    required this.parkingId,
    required this.startTime,
    required this.endTime,
    required this.status,
    this.bufferEnd,
    this.usedPremiumBufferMinutes = 0,
    this.totalAmount,
  });

  final String id;
  final String driverId;
  final String parkingId;
  final DateTime startTime;
  final DateTime endTime;
  final BookingStatus status;

  /// FR-7: mandatory buffer period after [endTime] before the slot can
  /// be booked by someone else.
  final DateTime? bufferEnd;

  /// FR-8: up to 30 minutes of the buffer period may be used at double
  /// rate. Tracked here purely for display; the server is authoritative
  /// on whether premium-buffer usage is permitted and how it's billed.
  final int usedPremiumBufferMinutes;

  final double? totalAmount;

  factory BookingModel.fromJson(Map<String, dynamic> json) => BookingModel(
        id: json['id'] as String,
        driverId: json['driverId'] as String,
        parkingId: json['parkingId'] as String,
        startTime: DateTime.parse(json['startTime'] as String),
        endTime: DateTime.parse(json['endTime'] as String),
        status: BookingStatus.values.firstWhere(
          (s) => s.name == json['status'],
          orElse: () => BookingStatus.pending,
        ),
        bufferEnd: json['bufferEnd'] != null ? DateTime.parse(json['bufferEnd'] as String) : null,
        usedPremiumBufferMinutes: json['usedPremiumBufferMinutes'] as int? ?? 0,
        totalAmount: (json['totalAmount'] as num?)?.toDouble(),
      );

  Map<String, dynamic> toCreateJson() => {
        'parkingId': parkingId,
        'startTime': startTime.toIso8601String(),
        'endTime': endTime.toIso8601String(),
      };
}
