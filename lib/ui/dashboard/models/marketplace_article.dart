class MarketplaceStore {
  const MarketplaceStore({
    required this.id,
    required this.name,
    required this.groupId,
    required this.groupName,
    required this.isActive,
  });

  final int id;
  final String name;
  final int? groupId;
  final String? groupName;
  final bool isActive;

  factory MarketplaceStore.fromJson(Map<String, dynamic> json) {
    return MarketplaceStore(
      id: _toInt(json['id']),
      name: json['name']?.toString() ?? '',
      groupId: json['group_id'] is int ? json['group_id'] as int : null,
      groupName: json['group_name']?.toString(),
      isActive: _toBool(json['is_active']),
    );
  }

  String get displayName {
    final String n = name.trim();
    return n.isNotEmpty ? n : (groupName?.trim() ?? 'Boutique');
  }
}

class MarketplaceArticle {
  const MarketplaceArticle({
    required this.id,
    required this.sku,
    required this.name,
    required this.description,
    required this.unitPriceCents,
    required this.currency,
    required this.stockQuantity,
    required this.imageUrl,
  });

  final int id;
  final String sku;
  final String name;
  final String? description;
  final int unitPriceCents;
  final String currency;
  final int stockQuantity;
  final String? imageUrl;

  double get unitPrice => unitPriceCents / 100;

  String get priceLabel {
    final int whole = unitPriceCents ~/ 100;
    return '$whole $currency';
  }

  String get searchableText {
    return <String>[name, sku, description ?? ''].join(' ').toLowerCase();
  }

  factory MarketplaceArticle.fromJson(Map<String, dynamic> json) {
    return MarketplaceArticle(
      id: _toInt(json['id']),
      sku: json['sku']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: _normalizedString(json['description']),
      unitPriceCents: _toInt(json['unit_price_cents']),
      currency: json['currency']?.toString() ?? 'XOF',
      stockQuantity: _toInt(json['stock_quantity']),
      imageUrl: _normalizedString(json['image_url']),
    );
  }
}

int _toInt(Object? value) {
  if (value is int) return value;
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

bool _toBool(Object? value) {
  if (value is bool) return value;
  if (value is int) return value != 0;
  if (value is String) return value.toLowerCase() == 'true' || value == '1';
  return false;
}

String? _normalizedString(Object? value) {
  final String trimmed = value?.toString().trim() ?? '';
  return trimmed.isEmpty ? null : trimmed;
}
