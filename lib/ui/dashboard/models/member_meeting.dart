class MeetingGroupSummary {
  const MeetingGroupSummary({required this.id, required this.name});

  final int id;
  final String name;

  factory MeetingGroupSummary.fromJson(Map<String, dynamic> json) {
    return MeetingGroupSummary(
      id: _toInt(json['id']),
      name: json['name']?.toString() ?? '',
    );
  }
}

class MeetingOrganizerSummary {
  const MeetingOrganizerSummary({required this.id, required this.name});

  final int id;
  final String name;

  factory MeetingOrganizerSummary.fromJson(Map<String, dynamic> json) {
    return MeetingOrganizerSummary(
      id: _toInt(json['id']),
      name: json['name']?.toString() ?? '',
    );
  }
}

class MeetingAttendanceSummary {
  const MeetingAttendanceSummary({
    required this.status,
    required this.statusLabel,
    required this.checkedInAt,
  });

  final String? status;
  final String statusLabel;
  final DateTime? checkedInAt;

  factory MeetingAttendanceSummary.fromJson(Map<String, dynamic> json) {
    return MeetingAttendanceSummary(
      status: json['status']?.toString(),
      statusLabel: json['status_label']?.toString() ?? 'Non repondu',
      checkedInAt: _toDateTime(json['checked_in_at']),
    );
  }
}

class MeetingAttachment {
  const MeetingAttachment({
    required this.id,
    required this.title,
    required this.summary,
    required this.fileName,
    required this.mimeType,
    required this.documentDateLabel,
    required this.downloadAvailable,
    required this.downloadUrl,
  });

  final int id;
  final String title;
  final String? summary;
  final String fileName;
  final String? mimeType;
  final String documentDateLabel;
  final bool downloadAvailable;
  final String? downloadUrl;

  String get displayTitle {
    final String trimmedTitle = title.trim();
    if (trimmedTitle.isNotEmpty) {
      return trimmedTitle;
    }

    final String trimmedFileName = fileName.trim();
    return trimmedFileName.isNotEmpty ? trimmedFileName : 'Document';
  }

  factory MeetingAttachment.fromJson(Map<String, dynamic> json) {
    return MeetingAttachment(
      id: _toInt(json['id']),
      title: json['title']?.toString() ?? '',
      summary: _normalizedString(json['summary']),
      fileName: json['file_name']?.toString() ?? '',
      mimeType: _normalizedString(json['mime_type']),
      documentDateLabel: json['document_date_label']?.toString() ?? '-',
      downloadAvailable: _toBool(json['download_available']),
      downloadUrl: _normalizedString(json['download_url']),
    );
  }
}

class MemberMeeting {
  const MemberMeeting({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.status,
    required this.normalizedStatus,
    required this.statusLabel,
    required this.meetingDateLabel,
    required this.meetingTimeLabel,
    required this.scheduledAt,
    required this.group,
    required this.organizer,
    required this.attendance,
    required this.isPending,
    required this.minutesAvailable,
    required this.minutesHtml,
    required this.attachments,
  });

  final int id;
  final String title;
  final String? description;
  final String? location;
  final String status;
  final String normalizedStatus;
  final String statusLabel;
  final String meetingDateLabel;
  final String meetingTimeLabel;
  final DateTime? scheduledAt;
  final MeetingGroupSummary? group;
  final MeetingOrganizerSummary? organizer;
  final MeetingAttendanceSummary? attendance;
  final bool isPending;
  final bool minutesAvailable;
  final String? minutesHtml;
  final List<MeetingAttachment> attachments;

  bool get isCancelled => normalizedStatus.toUpperCase() == 'CANCELLED';

  bool get isCompleted => normalizedStatus.toUpperCase() == 'COMPLETED';

  bool get hasMinutesContent => minutesHtml?.trim().isNotEmpty == true;

  String get groupLabel {
    final String name = group?.name.trim() ?? '';
    return name.isNotEmpty ? name : 'Tous';
  }

  String get locationLabel {
    final String value = location?.trim() ?? '';
    return value.isNotEmpty ? value : 'Lieu non defini';
  }

  String get attendanceLabel => attendance?.statusLabel ?? 'Non repondu';

  String get searchableText {
    return <String>[
      title,
      description ?? '',
      location ?? '',
      group?.name ?? '',
      statusLabel,
      attendanceLabel,
      organizer?.name ?? '',
      if (isCancelled) 'annulee',
    ].join(' ').toLowerCase();
  }

  factory MemberMeeting.fromJson(Map<String, dynamic> json) {
    final Object? rawGroup = json['group'];
    final Object? rawOrganizer = json['organizer'];
    final Object? rawAttendance = json['attendance'];
    final Object? rawAttachments = json['attachments'];

    return MemberMeeting(
      id: _toInt(json['id']),
      title: json['title']?.toString() ?? 'Reunion',
      description: json['description']?.toString(),
      location: json['location']?.toString(),
      status: json['status']?.toString() ?? 'PENDING',
      normalizedStatus: json['normalized_status']?.toString() ?? 'PENDING',
      statusLabel: json['status_label']?.toString() ?? 'En attente',
      meetingDateLabel: json['meeting_date_label']?.toString() ?? '-',
      meetingTimeLabel: json['meeting_time_label']?.toString() ?? '-',
      scheduledAt: _toDateTime(json['scheduled_at']),
      group: rawGroup is Map<String, dynamic>
          ? MeetingGroupSummary.fromJson(rawGroup)
          : null,
      organizer: rawOrganizer is Map<String, dynamic>
          ? MeetingOrganizerSummary.fromJson(rawOrganizer)
          : null,
      attendance: rawAttendance is Map<String, dynamic>
          ? MeetingAttendanceSummary.fromJson(rawAttendance)
          : null,
      isPending: _toBool(json['is_pending']),
      minutesAvailable: _toBool(json['minutes_available']),
      minutesHtml: _normalizedString(json['minutes_html']),
      attachments: rawAttachments is List
          ? rawAttachments
                .whereType<Map<String, dynamic>>()
                .map(MeetingAttachment.fromJson)
                .toList(growable: false)
          : const <MeetingAttachment>[],
    );
  }
}

int _toInt(Object? value) {
  if (value is int) {
    return value;
  }

  if (value is String) {
    return int.tryParse(value) ?? 0;
  }

  return 0;
}

bool _toBool(Object? value) {
  if (value is bool) {
    return value;
  }

  if (value is int) {
    return value != 0;
  }

  if (value is String) {
    return value.toLowerCase() == 'true' || value == '1';
  }

  return false;
}

DateTime? _toDateTime(Object? value) {
  if (value == null) {
    return null;
  }

  return DateTime.tryParse(value.toString());
}

String? _normalizedString(Object? value) {
  final String trimmed = value?.toString().trim() ?? '';
  return trimmed.isEmpty ? null : trimmed;
}
