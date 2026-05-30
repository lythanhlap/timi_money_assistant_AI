class NotificationModel {
  final int id;
  final int? userId;
  final String title;
  final String content;
  final String type;
  final bool isRead;
  final DateTime? sentAt;
  final DateTime? createdAt;

  const NotificationModel({
    required this.id,
    this.userId,
    required this.title,
    required this.content,
    required this.type,
    required this.isRead,
    this.sentAt,
    this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: _toInt(json['id']),
      userId: json['user_id'] == null ? null : _toInt(json['user_id']),
      title: json['title']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      type: json['type']?.toString() ?? 'reminder',
      isRead: json['is_read'] == true || json['is_read'] == 1,
      sentAt: _toDate(json['sent_at']),
      createdAt: _toDate(json['created_at']),
    );
  }

  NotificationModel copyWith({
    int? id,
    int? userId,
    String? title,
    String? content,
    String? type,
    bool? isRead,
    DateTime? sentAt,
    DateTime? createdAt,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      content: content ?? this.content,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
      sentAt: sentAt ?? this.sentAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static DateTime? _toDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }
}
