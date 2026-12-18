import 'ticket_category_model.dart';

enum ConcertStatus {
  open('open', 'OPEN'),
  sellingFast('selling_fast', 'SELLING FAST'),
  comingSoon('coming_soon', 'COMING SOON'),
  soldOut('sold_out', 'SOLD OUT'),
  closed('closed', 'CLOSED');

  const ConcertStatus(this.value, this.label);

  final String value;
  final String label;

  bool get canBuy => this == ConcertStatus.open || this == ConcertStatus.sellingFast;

  static ConcertStatus fromValue(String? v) =>
      ConcertStatus.values.firstWhere((e) => e.value == v, orElse: () => ConcertStatus.closed);
}

class ConcertModel {
  const ConcertModel({
    required this.id,
    this.slug = '',
    required this.title,
    required this.artists,
    required this.genre,
    this.categorySlug = '',
    required this.description,
    required this.posterUrl,
    required this.bannerUrl,
    required this.venue,
    required this.city,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.startDate,
    required this.endDate,
    required this.saleStart,
    required this.saleEnd,
    required this.status,
    required this.minPrice,
    required this.totalQuota,
    required this.remainingQuota,
    this.ticketCategories = const [],
    this.terms = const [],
    this.isFeatured = false,
    this.popularity = 0,
  });

  final String id;
  final String slug;
  final String title;
  final List<String> artists;
  final String genre;
  final String categorySlug;
  final String description;
  final String posterUrl;
  final String bannerUrl;
  final String venue;
  final String city;
  final String address;
  final double latitude;
  final double longitude;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime saleStart;
  final DateTime saleEnd;
  final ConcertStatus status;
  final int minPrice;
  final int totalQuota;
  final int remainingQuota;
  final List<TicketCategoryModel> ticketCategories;
  final List<String> terms;
  final bool isFeatured;
  final int popularity;

  /// Identifier route untuk detail event (`/api/events/{slug}`).
  String get routeKey => slug.isNotEmpty ? slug : id;

  double get soldRatio => totalQuota <= 0 ? 0 : (1 - (remainingQuota / totalQuota)).clamp(0.0, 1.0);
  String get artistLine => artists.join(' • ');

  /// Mengganti kategori tiket sekaligus menghitung ulang sisa kuota & status.
  ConcertModel copyWithCategories(List<TicketCategoryModel> categories) {
    final remaining = categories.fold<int>(0, (s, c) => s + c.remaining);
    return ConcertModel(
      id: id,
      slug: slug,
      title: title,
      artists: artists,
      genre: genre,
      categorySlug: categorySlug,
      description: description,
      posterUrl: posterUrl,
      bannerUrl: bannerUrl,
      venue: venue,
      city: city,
      address: address,
      latitude: latitude,
      longitude: longitude,
      startDate: startDate,
      endDate: endDate,
      saleStart: saleStart,
      saleEnd: saleEnd,
      status: remaining == 0 ? ConcertStatus.soldOut : status,
      minPrice: minPrice,
      totalQuota: totalQuota,
      remainingQuota: remaining,
      ticketCategories: categories,
      terms: terms,
      isFeatured: isFeatured,
      popularity: popularity,
    );
  }

  /// Parsing dari `dto.PublicEventCard` (`GET /api/events`).
  factory ConcertModel.fromPublicEventCard(Map<String, dynamic> json) {
    final id = (json['id'] ?? '').toString();
    final slug = (json['slug'] as String?)?.trim() ?? '';
    final banner = (json['banner_url'] as String?)?.trim() ?? '';
    final catMap = json['category'] is Map ? Map<String, dynamic>.from(json['category'] as Map) : const <String, dynamic>{};
    final venueMap = json['venue'] is Map ? Map<String, dynamic>.from(json['venue'] as Map) : const <String, dynamic>{};

    final startAt = DateTime.tryParse(json['start_at'] as String? ?? '') ?? DateTime.now();
    final endAt = DateTime.tryParse(json['end_at'] as String? ?? '') ?? startAt;
    final rawMinPrice = json['min_price'] as num?;

    return ConcertModel(
      id: id,
      slug: slug,
      title: json['title'] as String? ?? '',
      artists: const [],
      genre: (catMap['name'] as String?)?.trim().isNotEmpty == true
          ? catMap['name'] as String
          : 'Konser',
      categorySlug: (catMap['slug'] as String?)?.trim() ?? '',
      description: '',
      posterUrl: banner,
      bannerUrl: banner,
      venue: (venueMap['name'] as String?)?.trim() ?? '-',
      city: (venueMap['city'] as String?)?.trim() ?? '-',
      address: '',
      latitude: 0,
      longitude: 0,
      startDate: startAt,
      endDate: endAt,
      saleStart: startAt,
      saleEnd: endAt,
      status: rawMinPrice != null ? ConcertStatus.open : ConcertStatus.comingSoon,
      minPrice: rawMinPrice?.round() ?? 0,
      totalQuota: 0,
      remainingQuota: 0,
      isFeatured: true,
    );
  }

  /// Parsing dari `dto.PublicEventDetailResponse` (`GET /api/events/{slug}`).
  factory ConcertModel.fromPublicEventDetail(Map<String, dynamic> json) {
    final event = json['event'] is Map
        ? Map<String, dynamic>.from(json['event'] as Map)
        : json;
    final id = (event['id'] ?? '').toString();
    final slug = (event['slug'] as String?)?.trim() ?? '';

    final catMap = event['category'] is Map
        ? Map<String, dynamic>.from(event['category'] as Map)
        : const <String, dynamic>{};
    final venueMap = event['venue'] is Map
        ? Map<String, dynamic>.from(event['venue'] as Map)
        : const <String, dynamic>{};

    final rawImages = (json['images'] as List<dynamic>? ?? [])
        .whereType<Map>()
        .map((e) => (e['image_url'] as String?)?.trim() ?? '')
        .where((e) => e.isNotEmpty)
        .toList();

    final banner = (event['banner_url'] as String?)?.trim().isNotEmpty == true
        ? (event['banner_url'] as String).trim()
        : (rawImages.isNotEmpty ? rawImages.first : '');

    final artistMaps = (json['artists'] as List<dynamic>? ?? []).whereType<Map>().toList()
      ..sort((a, b) {
        final ah = a['is_headliner'] == true ? 0 : 1;
        final bh = b['is_headliner'] == true ? 0 : 1;
        return ah.compareTo(bh);
      });
    final artists = artistMaps
        .map((e) => (e['name'] as String?)?.trim() ?? '')
        .where((e) => e.isNotEmpty)
        .toList();

    final tickets = (json['tickets'] as List<dynamic>? ?? [])
        .whereType<Map>()
        .map((e) => TicketCategoryModel.fromPublicEventTicket(Map<String, dynamic>.from(e), id))
        .toList();

    final startAt = DateTime.tryParse(event['start_at'] as String? ?? '') ?? DateTime.now();
    final endAt = DateTime.tryParse(event['end_at'] as String? ?? '') ?? startAt;

    final remainingTotal = tickets.fold<int>(0, (s, t) => s + t.remaining);
    final minPrice = tickets.isEmpty
        ? 0
        : tickets.map((t) => t.price).reduce((a, b) => a < b ? a : b);

    final ConcertStatus status;
    if (tickets.any((t) => t.saleStatus == 'on_sale' && t.remaining > 0)) {
      status = remainingTotal <= 20 ? ConcertStatus.sellingFast : ConcertStatus.open;
    } else if (tickets.any((t) => t.saleStatus == 'not_started')) {
      status = ConcertStatus.comingSoon;
    } else if (tickets.isNotEmpty &&
        tickets.every((t) => t.saleStatus == 'sold_out' || t.remaining <= 0)) {
      status = ConcertStatus.soldOut;
    } else if (tickets.isNotEmpty && tickets.every((t) => t.saleStatus == 'ended')) {
      status = ConcertStatus.closed;
    } else {
      status = ConcertStatus.comingSoon;
    }

    final schedules = (json['schedules'] as List<dynamic>? ?? []).whereType<Map>().toList();
    final scheduleNotes = [
      for (final s in schedules)
        if ((s['title'] as String?)?.trim().isNotEmpty == true)
          '${(s['stage_name'] as String?)?.trim().isNotEmpty == true ? '${s['stage_name']} — ' : ''}${s['title']}',
    ];

    return ConcertModel(
      id: id,
      slug: slug,
      title: event['title'] as String? ?? '',
      artists: artists,
      genre: (catMap['name'] as String?)?.trim().isNotEmpty == true
          ? catMap['name'] as String
          : 'Konser',
      categorySlug: (catMap['slug'] as String?)?.trim() ?? '',
      description: (event['description'] as String?)?.trim() ?? '',
      posterUrl: banner,
      bannerUrl: banner,
      venue: (venueMap['name'] as String?)?.trim() ?? '-',
      city: (venueMap['city'] as String?)?.trim() ?? '-',
      address: (venueMap['address'] as String?)?.trim() ?? '',
      latitude: (venueMap['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (venueMap['longitude'] as num?)?.toDouble() ?? 0,
      startDate: startAt,
      endDate: endAt,
      saleStart: startAt,
      saleEnd: endAt,
      status: status,
      minPrice: minPrice,
      totalQuota: remainingTotal,
      remainingQuota: remainingTotal,
      ticketCategories: tickets,
      terms: scheduleNotes.isNotEmpty
          ? scheduleNotes
          : const [
              'E-ticket berlaku untuk 1 orang per tiket.',
              'Tunjukkan QR Code tiket resmi Aftertix di gerbang masuk venue.',
              'Tiket yang sudah dibeli tidak dapat dikembalikan.',
            ],
      isFeatured: true,
    );
  }

  factory ConcertModel.fromJson(Map<String, dynamic> json) => ConcertModel(
        id: (json['id'] ?? '').toString(),
        slug: json['slug'] as String? ?? '',
        title: json['title'] as String? ?? '',
        artists: (json['artists'] as List<dynamic>? ?? []).cast<String>(),
        genre: json['genre'] as String? ?? 'Konser',
        categorySlug: json['category_slug'] as String? ?? '',
        description: json['description'] as String? ?? '',
        posterUrl: json['poster_url'] as String? ?? '',
        bannerUrl: json['banner_url'] as String? ?? json['poster_url'] as String? ?? '',
        venue: json['venue'] as String? ?? '-',
        city: json['city'] as String? ?? '-',
        address: json['address'] as String? ?? '',
        latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
        longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
        startDate: DateTime.tryParse(json['start_date'] as String? ?? '') ?? DateTime.now(),
        endDate: DateTime.tryParse(json['end_date'] as String? ?? '') ?? DateTime.now(),
        saleStart: DateTime.tryParse(json['sale_start'] as String? ?? '') ?? DateTime.now(),
        saleEnd: DateTime.tryParse(json['sale_end'] as String? ?? '') ?? DateTime.now(),
        status: ConcertStatus.fromValue(json['status'] as String?),
        minPrice: (json['min_price'] as num? ?? 0).toInt(),
        totalQuota: (json['total_quota'] as num? ?? 0).toInt(),
        remainingQuota: (json['remaining_quota'] as num? ?? 0).toInt(),
        ticketCategories: (json['ticket_categories'] as List<dynamic>? ?? [])
            .map((e) => TicketCategoryModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        terms: (json['terms'] as List<dynamic>? ?? []).cast<String>(),
        isFeatured: json['is_featured'] as bool? ?? false,
        popularity: (json['popularity'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'slug': slug,
        'title': title,
        'artists': artists,
        'genre': genre,
        'category_slug': categorySlug,
        'description': description,
        'poster_url': posterUrl,
        'banner_url': bannerUrl,
        'venue': venue,
        'city': city,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'start_date': startDate.toIso8601String(),
        'end_date': endDate.toIso8601String(),
        'sale_start': saleStart.toIso8601String(),
        'sale_end': saleEnd.toIso8601String(),
        'status': status.value,
        'min_price': minPrice,
        'total_quota': totalQuota,
        'remaining_quota': remainingQuota,
        'ticket_categories': ticketCategories.map((e) => e.toJson()).toList(),
        'terms': terms,
        'is_featured': isFeatured,
        'popularity': popularity,
      };
}
