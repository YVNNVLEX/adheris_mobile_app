class UserTransaction {
  const UserTransaction({
    required this.id,
    required this.operationType,
    required this.direction,
    required this.amountCents,
    required this.currency,
    required this.description,
    required this.operationDate,
    required this.receiptNumber,
    required this.receiptDownloadUrl,
  });

  final int id;
  final String operationType;
  final String direction;
  final int amountCents;
  final String currency;
  final String? description;
  final DateTime? operationDate;
  final String? receiptNumber;
  final String? receiptDownloadUrl;

  bool get isOutgoing => direction.toUpperCase() == 'OUT';

  bool get canDownloadReceipt => receiptDownloadUrl?.trim().isNotEmpty == true;

  String get title {
    final String raw = description?.trim() ?? '';
    if (raw.isNotEmpty) {
      return raw;
    }

    return operationType.replaceAll('_', ' ');
  }

  String get signedAmount {
    final String sign = isOutgoing ? '-' : '+';
    final double amount = amountCents / 100;
    return '$sign ${amount.toStringAsFixed(0)} $currency';
  }

  String get displayDate {
    if (operationDate == null) {
      return '-';
    }

    final DateTime date = operationDate!;
    final String day = date.day.toString().padLeft(2, '0');
    final String month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  String get searchableText {
    return <String>[
      title,
      operationType,
      direction,
      signedAmount,
      displayDate,
      receiptNumber ?? '',
    ].join(' ').toLowerCase();
  }

  factory UserTransaction.fromJson(Map<String, dynamic> json) {
    final int resolvedId = _toInt(json['id']);
    final String? resolvedReceiptNumber = _normalizedString(
      json['receipt_number'],
    );

    return UserTransaction(
      id: resolvedId,
      operationType: json['operation_type']?.toString() ?? 'TRANSACTION',
      direction: json['direction']?.toString() ?? 'IN',
      amountCents: _toInt(json['amount_cents']),
      currency: json['currency']?.toString() ?? 'XOF',
      description: json['description']?.toString(),
      operationDate: _toDateTime(json['operation_date']),
      receiptNumber: resolvedReceiptNumber,
      receiptDownloadUrl:
          _normalizedString(json['receipt_download_url']) ??
          _normalizedString(json['receipt_download_path']) ??
          (resolvedReceiptNumber != null
              ? '/member/receipts/$resolvedId'
              : null),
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
