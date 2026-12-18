class TicketCategoryModel {
  const TicketCategoryModel({
    required this.id,
    required this.concertId,
    required this.name,
    required this.description,
    required this.price,
    required this.quota,
    required this.remaining,
    required this.maxPerUser,
    this.benefits = const [],
    this.isSeated = false,
    this.saleStatus = 'on_sale',
  });

  final String id;
  final String concertId;
  final String name;
  final String description;
  final int price;
  final int quota;
  final int remaining;
  final int maxPerUser;
  final List<String> benefits;
  final bool isSeated;

  /// Status penjualan dari backend: `not_started`, `on_sale`, `sold_out`, `ended`.
  final String saleStatus;

  bool get isSoldOut => remaining <= 0 || saleStatus == 'sold_out';
  bool get isAvailable => !isSoldOut && !isSeated && saleStatus == 'on_sale';
  double get soldRatio => quota <= 0 ? 1 : (1 - (remaining / quota)).clamp(0.0, 1.0);
  bool get isAlmostGone => !isSoldOut && quota > 0 && remaining / quota < 0.15;

  String? get unavailableReason {
    if (isSeated) return 'Tiket berkursi belum didukung';
    return switch (saleStatus) {
      'not_started' => 'Penjualan belum dimulai',
      'ended' => 'Penjualan berakhir',
      'sold_out' => 'Habis',
      _ => remaining <= 0 ? 'Habis' : null,
    };
  }

  factory TicketCategoryModel.fromJson(Map<String, dynamic> json) => TicketCategoryModel(
        id: (json['id'] ?? '').toString(),
        concertId: (json['concert_id'] ?? '').toString(),
        name: json['name'] as String? ?? '',
        description: json['description'] as String? ?? '',
        price: (json['price'] as num? ?? 0).round(),
        quota: (json['quota'] as num?)?.toInt() ?? (json['remaining'] as num? ?? 0).toInt(),
        remaining: (json['remaining'] as num? ?? 0).toInt(),
        maxPerUser:
            ((json['max_per_user'] ?? json['max_per_order']) as num?)?.toInt().clamp(1, 10) ?? 4,
        benefits: (json['benefits'] as List<dynamic>? ?? []).cast<String>(),
        isSeated: json['is_seated'] as bool? ?? false,
        saleStatus: json['sale_status'] as String? ?? 'on_sale',
      );

  /// Parsing dari `dto.PublicEventTicket` (`GET /api/events/{slug}`).
  factory TicketCategoryModel.fromPublicEventTicket(
    Map<String, dynamic> json,
    String concertId,
  ) {
    final remaining = (json['remaining'] as num? ?? 0).toInt();
    final maxPerOrder = ((json['max_per_order'] as num?)?.toInt() ?? 10).clamp(1, 10);
    return TicketCategoryModel(
      id: (json['id'] ?? '').toString(),
      concertId: concertId,
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: (json['price'] as num? ?? 0).round(),
      quota: remaining,
      remaining: remaining,
      maxPerUser: maxPerOrder,
      isSeated: json['is_seated'] as bool? ?? false,
      saleStatus: json['sale_status'] as String? ?? 'on_sale',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'concert_id': concertId,
        'name': name,
        'description': description,
        'price': price,
        'quota': quota,
        'remaining': remaining,
        'max_per_user': maxPerUser,
        'benefits': benefits,
        'is_seated': isSeated,
        'sale_status': saleStatus,
      };

  TicketCategoryModel copyWith({int? remaining}) => TicketCategoryModel(
        id: id,
        concertId: concertId,
        name: name,
        description: description,
        price: price,
        quota: quota,
        remaining: remaining ?? this.remaining,
        maxPerUser: maxPerUser,
        benefits: benefits,
        isSeated: isSeated,
        saleStatus: saleStatus,
      );
}
