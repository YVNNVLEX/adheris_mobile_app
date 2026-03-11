class AdherentProfile {
  const AdherentProfile({
    required this.id,
    required this.memberNumber,
    required this.status,
  });

  final int id;
  final String? memberNumber;
  final String? status;

  factory AdherentProfile.fromJson(Map<String, dynamic> json) {
    return AdherentProfile(
      id: _toInt(json['id']),
      memberNumber: json['member_number']?.toString(),
      status: json['status']?.toString(),
    );
  }
}

class AuthenticatedUser {
  const AuthenticatedUser({
    required this.id,
    required this.name,
    required this.email,
    required this.roles,
    required this.adherent,
  });

  final int id;
  final String name;
  final String email;
  final List<String> roles;
  final AdherentProfile? adherent;

  factory AuthenticatedUser.fromJson(Map<String, dynamic> json) {
    final Object? rawRoles = json['roles'];
    final List<String> parsedRoles = rawRoles is List
        ? rawRoles.map((role) => role.toString()).toList(growable: false)
        : <String>[];

    final Object? rawAdherent = json['adherent'];

    return AuthenticatedUser(
      id: _toInt(json['id']),
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      roles: parsedRoles,
      adherent: rawAdherent is Map<String, dynamic>
          ? AdherentProfile.fromJson(rawAdherent)
          : null,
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
