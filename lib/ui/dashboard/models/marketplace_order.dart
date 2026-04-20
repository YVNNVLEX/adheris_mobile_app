class MarketplaceOrderItem {
  const MarketplaceOrderItem({
    required this.id,
    required this.articleId,
    required this.articleName,
    required this.articleSku,
    required this.quantity,
    required this.unitPriceCents,
    required this.lineTotalCents,
    required this.currency,
    required this.imageUrl,
  });

  final int id;
  final int? articleId;
  final String articleName;
  final String articleSku;
  final int quantity;
  final int unitPriceCents;
  final int lineTotalCents;
  final String currency;
  final String? imageUrl;

  String get unitPriceLabel => '${unitPriceCents ~/ 100} $currency';
  String get lineTotalLabel => '${lineTotalCents ~/ 100} $currency';

  factory MarketplaceOrderItem.fromJson(Map<String, dynamic> json) {
    return MarketplaceOrderItem(
      id: _toInt(json['id']),
      articleId: json['article_id'] is int ? json['article_id'] as int : null,
      articleName: json['article_name']?.toString() ?? '',
      articleSku: json['article_sku']?.toString() ?? '',
      quantity: _toInt(json['quantity']),
      unitPriceCents: _toInt(json['unit_price_cents']),
      lineTotalCents: _toInt(json['line_total_cents']),
      currency: json['currency']?.toString() ?? 'XOF',
      imageUrl: _normalizedString(json['image_url']),
    );
  }
}

class MarketplaceOrderStore {
  const MarketplaceOrderStore({
    required this.id,
    required this.name,
    required this.groupId,
    required this.groupName,
  });

  final int id;
  final String name;
  final int? groupId;
  final String? groupName;

  factory MarketplaceOrderStore.fromJson(Map<String, dynamic> json) {
    return MarketplaceOrderStore(
      id: _toInt(json['id']),
      name: json['name']?.toString() ?? '',
      groupId: json['group_id'] is int ? json['group_id'] as int : null,
      groupName: json['group_name']?.toString(),
    );
  }
}

class MarketplaceOrder {
  const MarketplaceOrder({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.statusLabel,
    required this.orderedAt,
    required this.orderedAtLabel,
    required this.totalQuantity,
    required this.totalAmountCents,
    required this.currency,
    required this.memberNote,
    required this.adminNote,
    required this.store,
    required this.items,
  });

  final int id;
  final String orderNumber;
  final String status;
  final String statusLabel;
  final DateTime? orderedAt;
  final String orderedAtLabel;
  final int totalQuantity;
  final int totalAmountCents;
  final String currency;
  final String? memberNote;
  final String? adminNote;
  final MarketplaceOrderStore? store;
  final List<MarketplaceOrderItem> items;

  String get totalLabel => '${totalAmountCents ~/ 100} $currency';

  bool get isPending => status == 'PENDING';
  bool get isApproved => status == 'APPROVED';
  bool get isRejected => status == 'REJECTED';
  bool get isPaid => status == 'PAID';
  bool get isReady => status == 'READY_FOR_PICKUP';
  bool get isCompleted => status == 'COMPLETED';

  factory MarketplaceOrder.fromJson(Map<String, dynamic> json) {
    final Object? rawStore = json['store'];
    final Object? rawItems = json['items'];

    return MarketplaceOrder(
      id: _toInt(json['id']),
      orderNumber: json['order_number']?.toString() ?? '',
      status: json['status']?.toString() ?? 'PENDING',
      statusLabel: json['status_label']?.toString() ?? 'En attente',
      orderedAt: _toDateTime(json['ordered_at']),
      orderedAtLabel: json['ordered_at_label']?.toString() ?? '-',
      totalQuantity: _toInt(json['total_quantity']),
      totalAmountCents: _toInt(json['total_amount_cents']),
      currency: json['currency']?.toString() ?? 'XOF',
      memberNote: _normalizedString(json['member_note']),
      adminNote: _normalizedString(json['admin_note']),
      store: rawStore is Map<String, dynamic>
          ? MarketplaceOrderStore.fromJson(rawStore)
          : null,
      items: rawItems is List
          ? rawItems
                .whereType<Map<String, dynamic>>()
                .map(MarketplaceOrderItem.fromJson)
                .toList(growable: false)
          : const <MarketplaceOrderItem>[],
    );
  }
}

int _toInt(Object? value) {
  if (value is int) return value;
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

DateTime? _toDateTime(Object? value) {
  if (value == null) return null;
  return DateTime.tryParse(value.toString());
}

String? _normalizedString(Object? value) {
  final String trimmed = value?.toString().trim() ?? '';
  return trimmed.isEmpty ? null : trimmed;
}
