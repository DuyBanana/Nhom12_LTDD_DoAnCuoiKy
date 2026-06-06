enum NotificationType {
  borrowRequest,
  borrowApproved,
  borrowRejected,
  borrowReturned,
  newMessage,
  reviewReceived,
}

class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.type,
    required this.isRead,
    this.relatedId,
  });

  final String id;
  final String title;
  final String body;
  final String time;
  final NotificationType type;
  final bool isRead;
  final String? relatedId;

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      time: json['created_at'] ?? '',
      type: NotificationType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => NotificationType.newMessage,
      ),
      isRead: json['is_read'] ?? false,
      relatedId: json['related_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'type': type.name,
      'related_id': relatedId,
      'is_read': isRead,
    };
  }
}
