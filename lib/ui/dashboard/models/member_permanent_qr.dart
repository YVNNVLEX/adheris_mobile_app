class MemberPermanentQr {
  const MemberPermanentQr({
    required this.adherentId,
    required this.memberNumber,
    required this.qrToken,
    this.qrUrl,
  });

  final int adherentId;
  final String? memberNumber;
  final String qrToken;
  final String? qrUrl;

  String get qrPayload => qrUrl?.trim().isNotEmpty == true ? qrUrl!.trim() : qrToken;

  factory MemberPermanentQr.fromJson(Map<String, dynamic> json) {
    return MemberPermanentQr(
      adherentId: _toInt(json['adherent_id']),
      memberNumber: _normalizedString(json['member_number']),
      qrToken: json['qr_token']?.toString() ?? '',
      qrUrl: _normalizedString(json['qr_url']),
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

String? _normalizedString(Object? value) {
  final String trimmed = value?.toString().trim() ?? '';
  return trimmed.isEmpty ? null : trimmed;
}
