class ReviewModel {
  ReviewModel({
    required this.id,
    required this.bookingId,
    required this.rating,
    this.comment,
    this.safetyRating,
    this.cleanlinessRating,
    this.accessibilityRating,
  });

  final String id;
  final String bookingId;
  final int rating; // 1-5
  final String? comment;
  final int? safetyRating;
  final int? cleanlinessRating;
  final int? accessibilityRating;

  Map<String, dynamic> toCreateJson() => {
        'rating': rating,
        if (comment != null) 'comment': comment,
        if (safetyRating != null) 'safetyRating': safetyRating,
        if (cleanlinessRating != null) 'cleanlinessRating': cleanlinessRating,
        if (accessibilityRating != null) 'accessibilityRating': accessibilityRating,
      };

  factory ReviewModel.fromJson(Map<String, dynamic> json) => ReviewModel(
        id: json['id'] as String,
        bookingId: json['bookingId'] as String,
        rating: json['rating'] as int,
        comment: json['comment'] as String?,
        safetyRating: json['safetyRating'] as int?,
        cleanlinessRating: json['cleanlinessRating'] as int?,
        accessibilityRating: json['accessibilityRating'] as int?,
      );
}
