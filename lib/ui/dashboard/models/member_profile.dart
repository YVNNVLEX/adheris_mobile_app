class MemberProfileGroup {
  const MemberProfileGroup({required this.id, required this.name, this.code});

  final int id;
  final String name;
  final String? code;

  String get label {
    final String trimmedName = name.trim();
    if (trimmedName.isNotEmpty) {
      return trimmedName;
    }

    return code?.trim().isNotEmpty == true ? code!.trim() : 'Groupe';
  }

  factory MemberProfileGroup.fromJson(Map<String, dynamic> json) {
    return MemberProfileGroup(
      id: _toInt(json['id']),
      name: json['name']?.toString() ?? '',
      code: json['code']?.toString(),
    );
  }
}

class MemberProfileMembership {
  const MemberProfileMembership({
    required this.id,
    required this.isPrimary,
    required this.startedAt,
    required this.endedAt,
    required this.group,
  });

  final int id;
  final bool isPrimary;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final MemberProfileGroup? group;

  bool get isActive => endedAt == null;

  factory MemberProfileMembership.fromJson(Map<String, dynamic> json) {
    final Object? rawGroup = json['group'];

    return MemberProfileMembership(
      id: _toInt(json['id']),
      isPrimary: _toBool(json['is_primary']),
      startedAt: _toDateTime(json['started_at']),
      endedAt: _toDateTime(json['ended_at']),
      group: rawGroup is Map<String, dynamic>
          ? MemberProfileGroup.fromJson(rawGroup)
          : null,
    );
  }
}

class MemberProfile {
  const MemberProfile({
    required this.id,
    required this.memberNumber,
    required this.status,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.email,
    required this.address,
    required this.profession,
    required this.emergencyContactName,
    required this.emergencyContactPhone,
    required this.birthDate,
    required this.entryDate,
    required this.memberships,
  });

  final int id;
  final String? memberNumber;
  final String? status;
  final String firstName;
  final String lastName;
  final String? phone;
  final String? email;
  final String? address;
  final String? profession;
  final String? emergencyContactName;
  final String? emergencyContactPhone;
  final DateTime? birthDate;
  final DateTime? entryDate;
  final List<MemberProfileMembership> memberships;

  String get fullName {
    final String joined = <String>[
      firstName.trim(),
      lastName.trim(),
    ].where((String value) => value.isNotEmpty).join(' ');

    return joined.isEmpty ? 'Utilisateur' : joined;
  }

  String get initials {
    final List<String> tokens = <String>[
      firstName.trim(),
      lastName.trim(),
    ].where((String value) => value.isNotEmpty).toList(growable: false);

    if (tokens.isEmpty) {
      return 'U';
    }

    return tokens
        .take(2)
        .map((String token) => token.substring(0, 1).toUpperCase())
        .join();
  }

  List<MemberProfileMembership> get activeMemberships {
    return memberships
        .where((MemberProfileMembership membership) => membership.isActive)
        .toList(growable: false);
  }

  String get activeGroupsLabel {
    final List<String> labels = activeMemberships
        .map(
          (MemberProfileMembership membership) => membership.group?.label ?? '',
        )
        .where((String label) => label.trim().isNotEmpty)
        .toList(growable: false);

    if (labels.isEmpty) {
      return 'Aucun groupe actif';
    }

    return labels.join(', ');
  }

  String get entryDateLabel => _formatDate(entryDate);

  String get birthDateLabel => _formatDate(birthDate);

  factory MemberProfile.fromJson(Map<String, dynamic> json) {
    final Object? rawMemberships = json['group_memberships'];
    final Object? rawPortalUser = json['portal_user'];
    final Map<String, dynamic>? portalUser =
        rawPortalUser is Map<String, dynamic> ? rawPortalUser : null;

    return MemberProfile(
      id: _toInt(json['id']),
      memberNumber: json['member_number']?.toString(),
      status: json['status']?.toString(),
      firstName: json['first_name']?.toString() ?? '',
      lastName: json['last_name']?.toString() ?? '',
      phone: _normalizedString(json['phone']),
      email:
          _normalizedString(json['email']) ??
          _normalizedString(portalUser?['email']),
      address: _normalizedString(json['address']),
      profession: _normalizedString(json['profession']),
      emergencyContactName: _normalizedString(json['emergency_contact_name']),
      emergencyContactPhone: _normalizedString(json['emergency_contact_phone']),
      birthDate: _toDateTime(json['birth_date']),
      entryDate: _toDateTime(json['entry_date']),
      memberships: rawMemberships is List
          ? rawMemberships
                .whereType<Map<String, dynamic>>()
                .map(MemberProfileMembership.fromJson)
                .toList(growable: false)
          : const <MemberProfileMembership>[],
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
    final String normalized = value.trim().toLowerCase();
    return normalized == '1' || normalized == 'true';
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

String _formatDate(DateTime? date) {
  if (date == null) {
    return '-';
  }

  final String day = date.day.toString().padLeft(2, '0');
  final String month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}
