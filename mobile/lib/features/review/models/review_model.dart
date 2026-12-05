class ReviewModel {
  final String id;
  final String userId;
  final String userName;
  final String userAvatar;
  final String foodId;
  final String orderId;
  final int rating;
  final String comment;
  final DateTime createdAt;

  const ReviewModel({
    required this.id,
    required this.userId,
    required this.userName,
    this.userAvatar = '',
    required this.foodId,
    required this.orderId,
    required this.rating,
    this.comment = '',
    required this.createdAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    final userRaw = json['user'];
    final String parsedUserId = userRaw is Map
        ? (userRaw['_id'] ?? userRaw['id'] ?? '').toString()
        : (userRaw?.toString() ?? '');
    final String parsedUserName = userRaw is Map
        ? (userRaw['name'] ?? 'Khách hàng Bếp Việt').toString()
        : 'Khách hàng Bếp Việt';
    final String parsedUserAvatar = userRaw is Map
        ? (userRaw['avatar'] ?? '').toString()
        : '';

    return ReviewModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      userId: parsedUserId,
      userName: parsedUserName,
      userAvatar: parsedUserAvatar,
      foodId: json['food'] is Map
          ? (json['food']['_id'] ?? json['food']['id'] ?? '').toString()
          : (json['food']?.toString() ?? ''),
      orderId: json['order'] is Map
          ? (json['order']['_id'] ?? json['order']['id'] ?? '').toString()
          : (json['order']?.toString() ?? ''),
      rating: (json['rating'] ?? 5) is num
          ? (json['rating'] as num).toInt()
          : int.tryParse(json['rating']?.toString() ?? '5') ?? 5,
      comment: (json['comment'] ?? '').toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
