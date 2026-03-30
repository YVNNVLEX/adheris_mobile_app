enum MemberNotificationFilter {
  all,
  unread,
  read;

  String? get queryValue {
    switch (this) {
      case MemberNotificationFilter.all:
        return null;
      case MemberNotificationFilter.unread:
        return 'unread';
      case MemberNotificationFilter.read:
        return 'read';
    }
  }

  String get label {
    switch (this) {
      case MemberNotificationFilter.all:
        return 'Toutes';
      case MemberNotificationFilter.unread:
        return 'Non lues';
      case MemberNotificationFilter.read:
        return 'Lues';
    }
  }
}

class MemberNotification {
  const MemberNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.actionUrl,
    required this.metadata,
    required this.event,
    required this.isRead,
    required this.readAt,
    required this.createdAt,
    required this.createdAtLabel,
    required this.createdAtHuman,
  });

  final String id;
  final String type;
  final String title;
  final String message;
  final String? actionUrl;
  final Map<String, dynamic> metadata;
  final String event;
  final bool isRead;
  final DateTime? readAt;
  final DateTime? createdAt;
  final String createdAtLabel;
  final String createdAtHuman;

  factory MemberNotification.fromJson(Map<String, dynamic> json) {
    final Object? rawMetadata = json['metadata'];

    return MemberNotification(
      id: json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? 'Notification',
      title: json['title']?.toString() ?? 'Notification',
      message: json['message']?.toString() ?? '',
      actionUrl: _stringOrNull(json['action_url']),
      metadata: rawMetadata is Map<String, dynamic>
          ? Map<String, dynamic>.from(rawMetadata)
          : <String, dynamic>{},
      event: json['event']?.toString() ?? '',
      isRead: json['is_read'] == true,
      readAt: _parseDateTime(json['read_at']),
      createdAt: _parseDateTime(json['created_at']),
      createdAtLabel: json['created_at_label']?.toString() ?? '-',
      createdAtHuman: json['created_at_human']?.toString() ?? '',
    );
  }

  String get displayTime =>
      createdAtHuman.trim().isNotEmpty ? createdAtHuman : createdAtLabel;
}

class MemberNotificationsPage {
  const MemberNotificationsPage({
    required this.notifications,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    required this.perPage,
    required this.unreadCount,
  });

  const MemberNotificationsPage.empty()
    : notifications = const <MemberNotification>[],
      currentPage = 1,
      lastPage = 1,
      total = 0,
      perPage = 0,
      unreadCount = 0;

  final List<MemberNotification> notifications;
  final int currentPage;
  final int lastPage;
  final int total;
  final int perPage;
  final int unreadCount;

  bool get hasNotifications => notifications.isNotEmpty;

  factory MemberNotificationsPage.fromJson(Map<String, dynamic> json) {
    final Object? rawRows = json['data'];
    final List<MemberNotification> rows = rawRows is List
        ? rawRows
              .whereType<Map<String, dynamic>>()
              .map(MemberNotification.fromJson)
              .toList(growable: false)
        : const <MemberNotification>[];

    final Object? rawSummary = json['summary'];
    final Map<String, dynamic> summary = rawSummary is Map<String, dynamic>
        ? Map<String, dynamic>.from(rawSummary)
        : const <String, dynamic>{};

    return MemberNotificationsPage(
      notifications: rows,
      currentPage: _toInt(json['current_page'], fallback: 1),
      lastPage: _toInt(json['last_page'], fallback: 1),
      total: _toInt(json['total']),
      perPage: _toInt(json['per_page']),
      unreadCount: _toInt(summary['unread_count']),
    );
  }
}

DateTime? _parseDateTime(Object? value) {
  if (value == null) {
    return null;
  }

  return DateTime.tryParse(value.toString());
}

String? _stringOrNull(Object? value) {
  final String candidate = value?.toString().trim() ?? '';
  return candidate.isEmpty ? null : candidate;
}

int _toInt(Object? value, {int fallback = 0}) {
  if (value is int) {
    return value;
  }

  if (value is String) {
    return int.tryParse(value) ?? fallback;
  }

  return fallback;
}
