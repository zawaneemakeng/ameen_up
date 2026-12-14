/// POST /notifications/* — readAt เป็น DateTime? (null = ยังไม่อ่าน) ตรงกับคอลัมน์ read_at
class NotificationItem {
  final String id;
  final String title;
  final String message;

  /// TERMS / NEWS / ACCOUNT / GENERAL — ค่าใหม่ที่ไม่รู้จักต้อง fallback ได้เสมอ
  final String category;

  final String? referenceType;
  final String? referenceId;

  /// null = ยังไม่อ่าน
  final DateTime? readAt;
  final DateTime createdAt;

  const NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.category,
    this.referenceType,
    this.referenceId,
    this.readAt,
    required this.createdAt,
  });

  bool get isRead => readAt != null;

  NotificationItem copyWith({DateTime? readAt}) => NotificationItem(
    id: id,
    title: title,
    message: message,
    category: category,
    referenceType: referenceType,
    referenceId: referenceId,
    readAt: readAt ?? this.readAt,
    createdAt: createdAt,
  );

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: json['id'] as String,
      title: json['title'] as String,
      message: json['message'] as String,
      category: json['category'] as String,
      referenceType: json['reference_type'] as String?,
      referenceId: json['reference_id'] as String?,
      readAt: json['read_at'] != null
          ? DateTime.parse(json['read_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}

class NotificationListResponse {
  final List<NotificationItem> items;
  final int unreadCount;

  const NotificationListResponse({
    required this.items,
    required this.unreadCount,
  });

  factory NotificationListResponse.fromJson(Map<String, dynamic> json) {
    return NotificationListResponse(
      items: (json['items'] as List)
          .map((e) => NotificationItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      unreadCount: json['unread_count'] as int,
    );
  }
}

class MarkNotificationReadRequest {
  final String notificationId;
  const MarkNotificationReadRequest({required this.notificationId});

  Map<String, dynamic> toJson() => {'notification_id': notificationId};
}
