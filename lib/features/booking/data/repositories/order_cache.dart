import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/booking_model.dart';

final orderCacheProvider = Provider<OrderCache>((ref) => OrderCache());

/// Cache sesi lokal untuk order yang baru dibuat via `POST /api/orders`
/// dan hasil mapping tiket dari `GET /api/tickets`.
class OrderCache {
  final Map<String, BookingModel> _byId = {};

  void save(BookingModel booking) {
    _byId[booking.id] = booking;
  }

  BookingModel? get(String id) => _byId[id];

  void remove(String id) {
    _byId.remove(id);
  }

  List<BookingModel> get pendingOrders {
    final now = DateTime.now();
    return _byId.values.where((b) {
      if (b.status != BookingStatus.pending) return false;
      if (b.paymentDeadline != null && b.paymentDeadline!.isBefore(now)) {
        return false;
      }
      return true;
    }).toList();
  }

  /// Cari order `paid` lokal berdasarkan slug event agar E-Ticket setelah bayar
  /// langsung terisi `ticket_code` asli dari `GET /api/tickets`.
  void syncPaidOrderItemsByEventSlug(String eventSlug, BookingModel syncedFromTickets) {
    if (eventSlug.isEmpty) return;
    for (final entry in _byId.entries.toList()) {
      final b = entry.value;
      if (b.status == BookingStatus.paid &&
          b.concert.slug == eventSlug &&
          b.items.any((it) => it.qrCode.startsWith('PENDING|'))) {
        _byId[entry.key] = BookingModel(
          id: b.id,
          bookingCode: b.bookingCode,
          userId: b.userId,
          concert: b.concert,
          items: syncedFromTickets.items,
          subtotal: b.subtotal,
          serviceFee: b.serviceFee,
          tax: b.tax,
          discount: b.discount,
          total: b.total,
          status: BookingStatus.paid,
          createdAt: b.createdAt,
          paymentMethod: b.paymentMethod,
          paymentDeadline: b.paymentDeadline,
          paymentCode: b.paymentCode,
          paidAt: b.paidAt,
        );
      }
    }
  }

  void clear() => _byId.clear();
}
