import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../../../concert/data/models/concert_model.dart';
import '../../../concert/data/models/ticket_category_model.dart';
import '../../domain/entities/create_booking_request.dart';
import '../../domain/repositories/booking_repository.dart';
import '../models/booking_item_model.dart';
import '../models/booking_model.dart';
import 'order_cache.dart';

/// Implementasi Order & Tiket untuk backend Aftertix (`POST /api/orders`, `GET /api/tickets`).
class BookingRepositoryImpl implements BookingRepository {
  BookingRepositoryImpl(this._client, this._cache);

  final DioClient _client;
  final OrderCache _cache;

  @override
  Future<BookingModel> createBooking(CreateBookingRequest request) async {
    final res = await _client.post(ApiEndpoints.orders, data: request.toOrderJson());
    final map = res is Map ? Map<String, dynamic>.from(res) : const <String, dynamic>{};

    final orderId = (map['id'] ?? '').toString();
    if (orderId.isEmpty) {
      throw const ApiException('Server tidak mengembalikan ID order.');
    }
    final orderNumber = (map['order_number'] as String?)?.trim().isNotEmpty == true
        ? map['order_number'] as String
        : orderId.substring(0, orderId.length >= 8 ? 8 : orderId.length).toUpperCase();

    final subtotal = (map['subtotal'] as num? ?? 0).round();
    final discount = (map['discount_amount'] as num? ?? 0).round();
    final total = (map['total_amount'] as num?)?.round() ?? (subtotal - discount);
    final createdAt = DateTime.tryParse(map['created_at'] as String? ?? '') ?? DateTime.now();
    final expiresAt = DateTime.tryParse(map['expires_at'] as String? ?? '') ??
        createdAt.add(const Duration(minutes: 15));

    final concert = request.concert ??
        ConcertModel(
          id: request.concertId,
          slug: request.concertId,
          title: 'Event Aftertix',
          artists: const [],
          genre: 'Konser',
          description: '',
          posterUrl: '',
          bannerUrl: '',
          venue: '-',
          city: '-',
          address: '',
          latitude: 0,
          longitude: 0,
          startDate: createdAt,
          endDate: createdAt,
          saleStart: createdAt,
          saleEnd: createdAt,
          status: ConcertStatus.open,
          minPrice: subtotal,
          totalQuota: request.quantity,
          remainingQuota: request.quantity,
        );

    final category = request.ticketCategory ??
        TicketCategoryModel(
          id: request.ticketCategoryId,
          concertId: concert.id,
          name: 'Tiket',
          description: '',
          price: request.quantity > 0 ? (subtotal ~/ request.quantity) : subtotal,
          quota: request.quantity,
          remaining: request.quantity,
          maxPerUser: 10,
        );

    final items = [
      for (var i = 0; i < request.holders.length; i++)
        BookingItemModel(
          id: '${orderId}_$i',
          ticketCategory: category,
          holderName: request.holders[i].name,
          holderIdNumber: request.holders[i].idNumber,
          qrCode: 'PENDING|$orderNumber|${i + 1}',
        ),
    ];

    final booking = BookingModel(
      id: orderId,
      bookingCode: orderNumber,
      userId: '',
      concert: concert,
      items: items,
      subtotal: subtotal,
      serviceFee: 0,
      tax: 0,
      discount: discount,
      total: total,
      status: BookingStatus.fromValue(map['status'] as String?),
      createdAt: createdAt,
      paymentDeadline: expiresAt,
    );

    _cache.save(booking);
    return booking;
  }

  @override
  Future<List<BookingModel>> getMyBookings() async {
    final res = await _client.get(ApiEndpoints.tickets);
    final rawTickets = res is List ? res.whereType<Map>().toList() : const <Map>[];

    // Kelompokkan tiket per (event_slug, status) agar multi-tiket dalam 1 konser
    // rapi di tab "Tiket Saya" dan bisa di-swipe di halaman E-Ticket.
    final grouped = <String, List<Map<String, dynamic>>>{};
    for (final raw in rawTickets) {
      final t = Map<String, dynamic>.from(raw);
      final slug = (t['event_slug'] as String?)?.trim() ?? (t['event_title'] as String?) ?? '';
      final status = _mapTicketStatus(t['status'] as String?).value;
      final key = '$slug::$status';
      grouped.putIfAbsent(key, () => []).add(t);
    }

    final bookings = <BookingModel>[];
    for (final entry in grouped.entries) {
      final tickets = entry.value;
      final first = tickets.first;
      final eventSlug = (first['event_slug'] as String?)?.trim() ?? '';
      final eventTitle = (first['event_title'] as String?)?.trim() ?? 'Konser Aftertix';
      final venueName = (first['venue_name'] as String?)?.trim() ?? '-';
      final city = (first['city'] as String?)?.trim() ?? '-';
      final startAt = DateTime.tryParse(first['start_at'] as String? ?? '') ?? DateTime.now();
      final status = _mapTicketStatus(first['status'] as String?);
      final firstTicketId = (first['id'] ?? '').toString();
      final firstCode = (first['ticket_code'] as String?)?.trim() ?? firstTicketId;

      final concert = ConcertModel(
        id: eventSlug.isNotEmpty ? eventSlug : firstTicketId,
        slug: eventSlug,
        title: eventTitle,
        artists: const [],
        genre: 'Konser',
        description: '',
        posterUrl: '',
        bannerUrl: '',
        venue: venueName,
        city: city,
        address: '',
        latitude: 0,
        longitude: 0,
        startDate: startAt,
        endDate: startAt,
        saleStart: startAt,
        saleEnd: startAt,
        status: ConcertStatus.open,
        minPrice: 0,
        totalQuota: tickets.length,
        remainingQuota: tickets.length,
      );

      final items = tickets.map((t) {
        final ticketId = (t['id'] ?? '').toString();
        final ticketName = (t['ticket_name'] as String?)?.trim() ?? 'Tiket';
        final holderName = (t['holder_name'] as String?)?.trim() ?? 'Pemegang Tiket';
        final ticketCode = (t['ticket_code'] as String?)?.trim() ?? ticketId;

        return BookingItemModel(
          id: ticketId,
          ticketCategory: TicketCategoryModel(
            id: ticketId,
            concertId: concert.id,
            name: ticketName,
            description: '',
            price: 0,
            quota: 1,
            remaining: 1,
            maxPerUser: 10,
          ),
          holderName: holderName,
          holderIdNumber: '-',
          qrCode: ticketCode,
        );
      }).toList();

      final booking = BookingModel(
        id: 'tix_$firstTicketId',
        bookingCode: firstCode,
        userId: '',
        concert: concert,
        items: items,
        subtotal: 0,
        serviceFee: 0,
        tax: 0,
        discount: 0,
        total: 0,
        status: status,
        createdAt: startAt,
        paidAt: status == BookingStatus.paid || status == BookingStatus.used ? startAt : null,
      );

      _cache.save(booking);
      _cache.syncPaidOrderItemsByEventSlug(eventSlug, booking);
      bookings.add(booking);
    }

    // Gabungkan order pending sesi ini (yang belum kedaluwarsa 15 menit).
    return [..._cache.pendingOrders, ...bookings];
  }

  @override
  Future<BookingModel> getBookingById(String id) async {
    final cached = _cache.get(id);
    if (cached != null) {
      // Jika order baru saja dibayar dan QR masih placeholder, sinkronkan dari GET /api/tickets.
      if (cached.status == BookingStatus.paid &&
          cached.items.any((it) => it.qrCode.startsWith('PENDING|'))) {
        try {
          await getMyBookings();
        } catch (_) {
          // Gunakan cache bila sinkronisasi tiket gagal sementara.
        }
        return _cache.get(id) ?? cached;
      }
      return cached;
    }

    final list = await getMyBookings();
    for (final b in list) {
      if (b.id == id || b.bookingCode == id) return b;
    }
    throw const ApiException('Data pemesanan atau tiket tidak ditemukan.');
  }

  @override
  Future<BookingModel> cancelBooking(String id) async {
    final existing = _cache.get(id);
    _cache.remove(id);
    if (existing == null) {
      throw const ApiException('Pesanan tidak ditemukan.');
    }
    return existing.copyWith(status: BookingStatus.cancelled);
  }

  static BookingStatus _mapTicketStatus(String? raw) {
    final v = (raw ?? '').trim().toLowerCase();
    return switch (v) {
      'used' || 'checked_in' || 'redeemed' => BookingStatus.used,
      'cancelled' || 'canceled' || 'refunded' => BookingStatus.cancelled,
      'expired' => BookingStatus.expired,
      'pending' => BookingStatus.pending,
      _ => BookingStatus.paid,
    };
  }
}
