import 'member_meeting.dart';

class DashboardUserGroup {
  const DashboardUserGroup({
    required this.id,
    required this.name,
    required this.roleInGroup,
    required this.isPrimary,
  });

  final int id;
  final String name;
  final String? roleInGroup;
  final bool isPrimary;

  factory DashboardUserGroup.fromJson(Map<String, dynamic> json) {
    return DashboardUserGroup(
      id: _toInt(json['id']),
      name: json['name']?.toString() ?? '',
      roleInGroup: json['role_in_group']?.toString(),
      isPrimary: _toBool(json['is_primary']),
    );
  }
}

class DashboardUserSummary {
  const DashboardUserSummary({
    required this.name,
    required this.email,
    required this.memberNumber,
    required this.status,
    required this.statusLabel,
    required this.entryDate,
    required this.entryDateLabel,
    required this.initials,
    required this.groups,
  });

  final String name;
  final String? email;
  final String? memberNumber;
  final String? status;
  final String statusLabel;
  final DateTime? entryDate;
  final String entryDateLabel;
  final String initials;
  final List<DashboardUserGroup> groups;

  String get primaryGroupName {
    for (final DashboardUserGroup group in groups) {
      if (group.isPrimary) {
        return group.name;
      }
    }

    return groups.isNotEmpty ? groups.first.name : 'Aucun groupe';
  }

  factory DashboardUserSummary.fromJson(Map<String, dynamic> json) {
    final Object? rawGroups = json['groups'];

    return DashboardUserSummary(
      name: json['name']?.toString() ?? 'Adherent',
      email: json['email']?.toString(),
      memberNumber: json['member_number']?.toString(),
      status: json['status']?.toString(),
      statusLabel: json['status_label']?.toString() ?? '-',
      entryDate: _toDateTime(json['entry_date']),
      entryDateLabel: json['entry_date_label']?.toString() ?? '-',
      initials: json['initials']?.toString() ?? 'AD',
      groups: rawGroups is List
          ? rawGroups
                .whereType<Map<String, dynamic>>()
                .map(DashboardUserGroup.fromJson)
                .toList(growable: false)
          : const <DashboardUserGroup>[],
    );
  }
}

class DashboardCotisationSummary {
  const DashboardCotisationSummary({
    required this.year,
    required this.currency,
    required this.status,
    required this.statusLabel,
    required this.hasData,
    required this.amountDueCents,
    required this.amountPaidCents,
    required this.amountRemainingCents,
    required this.progressRatio,
    required this.progressPercentage,
    required this.certificateAvailable,
  });

  final int year;
  final String currency;
  final String? status;
  final String statusLabel;
  final bool hasData;
  final int amountDueCents;
  final int amountPaidCents;
  final int amountRemainingCents;
  final double progressRatio;
  final double progressPercentage;
  final bool certificateAvailable;

  bool get isPaid => status == 'PAID' || status == 'PAYE' || status == 'UP_TO_DATE';

  factory DashboardCotisationSummary.fromJson(Map<String, dynamic> json) {
    return DashboardCotisationSummary(
      year: _toInt(json['year']),
      currency: json['currency']?.toString() ?? 'CFA',
      status: json['status']?.toString(),
      statusLabel: json['status_label']?.toString() ?? '-',
      hasData: _toBool(json['has_data']),
      amountDueCents: _toInt(json['amount_due_cents']),
      amountPaidCents: _toInt(json['amount_paid_cents']),
      amountRemainingCents: _toInt(json['amount_remaining_cents']),
      progressRatio: _toDouble(json['progress_ratio']),
      progressPercentage: _toDouble(json['progress_percentage']),
      certificateAvailable: _toBool(json['certificate_available']),
    );
  }
}

class DashboardSummary {
  const DashboardSummary({
    required this.user,
    required this.latestMeeting,
    required this.cotisations,
  });

  final DashboardUserSummary user;
  final MemberMeeting? latestMeeting;
  final DashboardCotisationSummary cotisations;

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    final Object? rawUser = json['user'];
    final Object? rawMeeting = json['latest_meeting'];
    final Object? rawCotisations = json['cotisations'];

    if (rawUser is! Map<String, dynamic>) {
      throw const FormatException('Dashboard user summary missing.');
    }
    if (rawCotisations is! Map<String, dynamic>) {
      throw const FormatException('Dashboard cotisation summary missing.');
    }

    return DashboardSummary(
      user: DashboardUserSummary.fromJson(rawUser),
      latestMeeting: rawMeeting is Map<String, dynamic>
          ? MemberMeeting.fromJson(rawMeeting)
          : null,
      cotisations: DashboardCotisationSummary.fromJson(rawCotisations),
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

double _toDouble(Object? value) {
  if (value is double) {
    return value;
  }

  if (value is int) {
    return value.toDouble();
  }

  if (value is String) {
    return double.tryParse(value) ?? 0;
  }

  return 0;
}

DateTime? _toDateTime(Object? value) {
  if (value == null) {
    return null;
  }

  return DateTime.tryParse(value.toString());
}
