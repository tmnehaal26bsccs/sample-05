class Review {
  final String id;
  final String sitRequestId;
  final String reviewerId;
  final String revieweeId;
  final int rating;
  final String comment;
  final DateTime createdAt;

  const Review({
    required this.id,
    required this.sitRequestId,
    required this.reviewerId,
    required this.revieweeId,
    required this.rating,
    this.comment = '',
    required this.createdAt,
  }) : assert(rating >= 1 && rating <= 5, 'Rating must be between 1 and 5');

  Map<String, dynamic> toJson() => {
        'id': id,
        'sitRequestId': sitRequestId,
        'reviewerId': reviewerId,
        'revieweeId': revieweeId,
        'rating': rating,
        'comment': comment,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Review.fromJson(Map<String, dynamic> json) => Review(
        id: json['id'] as String,
        sitRequestId: json['sitRequestId'] as String,
        reviewerId: json['reviewerId'] as String,
        revieweeId: json['revieweeId'] as String,
        rating: (json['rating'] as int).clamp(1, 5),
        comment: json['comment'] as String? ?? '',
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
