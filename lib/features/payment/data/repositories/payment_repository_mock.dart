import 'dart:math';

import '../../../../core/config/env.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../mock/mock_data.dart';
import '../../../../mock/mock_database.dart';
import '../../../booking/data/models/booking_model.dart';
import '../../domain/repositories/payment_repository.dart';
import '../models/payment_method_model.dart';

class PaymentRepositoryMock implements PaymentRepository {
  PaymentRepositoryMock([MockDatabase? db]) : _db = db ?? MockDatabase.instance;

  final MockDatabase _db;

  @override
  Future<List<PaymentMethodModel>> getPaymentMethods() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return MockData.paymentMethods;
  }

  @override
  Future<int> applyPromo({required String code, required int subtotal}) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final promo = MockData.promoCodes[code.trim().toUpperCase()];
    if (promo == null) throw const ApiException('Kode promo tidak valid');
    final (percent, cap) = promo;
    return percent > 0 ? min((subtotal * percent).round(), cap) : cap;
  }

  @override
  Future<BookingModel> createPayment({
    required String bookingId,
    required String methodCode,
    String? promoCode,
  }) async {
    await Future<void>.delayed(Env.mockDelay);
    final booking = _db.bookings.firstWhere(
      (b) => b.id == bookingId,
      orElse: () => throw const ApiException('Booking tidak ditemukan'),
    );
    final method = MockData.paymentMethods.firstWhere((m) => m.code == methodCode);

    var discount = 0;
    if (promoCode != null && promoCode.isNotEmpty) {
      discount = await applyPromo(code: promoCode, subtotal: booking.subtotal);
    }

    final code = switch (method.type) {
      PaymentType.va => _db.generateVaNumber(),
      PaymentType.qris => 'QRIS|AFTERTIX|${booking.bookingCode}|${booking.total}',
      PaymentType.ewallet => '${method.code}://pay/${booking.bookingCode}',
      PaymentType.card => 'CARD-${booking.bookingCode}',
    };

    final updated = booking.copyWith(
      paymentMethod: method,
      paymentCode: code,
      paymentDeadline: DateTime.now().add(Env.paymentTime),
      discount: discount,
      total: booking.subtotal + booking.serviceFee + booking.tax + method.fee - discount,
    );
    _db.replaceBooking(updated);
    return updated;
  }

  /// Di mock: langsung dianggap LUNAS untuk simulasi alur.
  @override
  Future<BookingModel> checkPaymentStatus(String bookingId) async {
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    final booking = _db.bookings.firstWhere((b) => b.id == bookingId);
    if (booking.status != BookingStatus.pending) return booking;

    final updated = booking.copyWith(status: BookingStatus.paid, paidAt: DateTime.now());
    _db.replaceBooking(updated);

    // Kurangi kuota kategori tiket.
    final ci = _db.concerts.indexWhere((c) => c.id == booking.concert.id);
    if (ci >= 0) {
      final c = _db.concerts[ci];
      final catId = booking.items.first.ticketCategory.id;
      final cats = c.ticketCategories
          .map((t) => t.id == catId ? t.copyWith(remaining: max(0, t.remaining - booking.quantity)) : t)
          .toList();
      _db.concerts[ci] = c.copyWithCategories(cats);
    }
    return updated;
  }
}
