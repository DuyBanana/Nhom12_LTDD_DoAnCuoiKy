class ReviewModel {
  const ReviewModel({
    required this.id,
    required this.reviewerId,
    required this.targetId,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.isBookReview = true,
  });

  final String id;
  final String reviewerId;
  final String targetId; // Book ID or User ID
  final double rating;
  final String comment;
  final DateTime createdAt;
  final bool isBookReview;

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'] ?? '',
      reviewerId: json['reviewerId'] ?? '',
      targetId: json['targetId'] ?? '',
      rating: (json['rating'] ?? 0.0).toDouble(),
      comment: json['comment'] ?? '',
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
      isBookReview: json['isBookReview'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'reviewerId': reviewerId,
      'targetId': targetId,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt.toIso8601String(),
      'isBookReview': isBookReview,
    };
  }
}
