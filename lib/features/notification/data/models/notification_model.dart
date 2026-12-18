enum NotificationType {
  promo('promo'),
  payment('payment'),
  reminder('reminder'),
  info('info');

  const NotificationType(this.value);
  final String value;

  static NotificationType fromValue(String? v) =>
      NotificationType.values.firstWhere((e) => e.value == v, orElse: () => NotificationType.info);
}

class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final DateTime createdAt;
  final bool isRead;

  factory NotificationModel.fromJson(Map<String, dynamic> json) => NotificationModel(
        id: json['id'] as String,
        title: json['title'] as String,
        body: json['body'] as String,
        type: NotificationType.fromValue(json['type'] as String?),
        createdAt: DateTime.parse(json['created_at'] as String),
        isRead: json['is_read'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'type': type.value,
        'created_at': createdAt.toIso8601String(),
        'is_read': isRead,
      };

  NotificationModel copyWith({bool? isRead}) => NotificationModel(
        id: id,
        title: title,
        body: body,
        type: type,
        createdAt: createdAt,
        isRead: isRead ?? this.isRead,
      );
}
