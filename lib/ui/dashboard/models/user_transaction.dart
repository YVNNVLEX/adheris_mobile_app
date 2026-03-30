class UserTransaction {
  const UserTransaction({
    required this.id,
    required this.operationType,
    required this.direction,
    required this.amountCents,
    required this.currency,
    required this.description,
    required this.operationDate,
  });

  final int id;
  final String operationType;
  final String direction;
  final int amountCents;
  final String currency;
  final String? description;
  final DateTime? operationDate;

  bool get isOutgoing => direction.toUpperCase() == 'OUT';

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
    ].join(' ').toLowerCase();
  }

  factory UserTransaction.fromJson(Map<String, dynamic> json) {
    return UserTransaction(
      id: _toInt(json['id']),
      operationType: json['operation_type']?.toString() ?? 'TRANSACTION',
      direction: json['direction']?.toString() ?? 'IN',
      amountCents: _toInt(json['amount_cents']),
      currency: json['currency']?.toString() ?? 'XOF',
      description: json['description']?.toString(),
      operationDate: _toDateTime(json['operation_date']),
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
