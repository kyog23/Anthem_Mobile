import 'dart:math';

import '../features/auth/data/models/user_model.dart';
import '../features/booking/data/models/booking_item_model.dart';
import '../features/booking/data/models/booking_model.dart';
import '../features/concert/data/models/concert_model.dart';
import '../features/notification/data/models/notification_model.dart';
import 'mock_data.dart';

/// "Database" in-memory untuk mock repository.
/// Data akan ter-reset saat aplikasi di-restart.
class MockDatabase {
  MockDatabase._() {
    _seed();
  }

  static final MockDatabase instance = MockDatabase._();

  final Random _random = Random();

  final Map<String, (UserModel, String)> users = {};
  late List<ConcertModel> concerts;
  final List<BookingModel> bookings = [];
  late List<NotificationModel> notifications;

  void _seed() {
    users[MockData.demoUser.email] = (MockData.demoUser, MockData.demoPassword);
    concerts = MockData.concerts();
    notifications = MockData.notifications();

    // Booking contoh agar tab "Tiket Saya" tidak kosong.
    final pop = concerts.firstWhere((c) => c.id == 'c004');
    final jazz = concerts.firstWhere((c) => c.id == 'c003');
    final rock = concerts.firstWhere((c) => c.id == 'c005');

    bookings.addAll([
      _seedBooking(pop, catIndex: 2, qty: 2, status: BookingStatus.paid, daysAgo: 2),
      _seedBooking(jazz, catIndex: 3, qty: 1, status: BookingStatus.used, daysAgo: 40),
      _seedBooking(rock, catIndex: 0, qty: 2, status: BookingStatus.cancelled, daysAgo: 12),
    ]);
  }

  BookingModel _seedBooking(
    ConcertModel concert, {
    required int catIndex,
    required int qty,
    required BookingStatus status,
    required int daysAgo,
  }) {
    final cat = concert.ticketCategories[catIndex];
    final code = generateBookingCode();
    final holders = ['Raka Pratama', 'Salsa Maharani', 'Dimas Arya', 'Nadia Putri'];
    final items = List.generate(
      qty,
      (i) => BookingItemModel(
        id: '${code}_$i',
        ticketCategory: cat,
        holderName: holders[i],
        holderIdNumber: '317101${(1000000000 + _random.nextInt(899999999))}',
        qrCode: 'AFTERTIX|$code|${i + 1}',
        seat: cat.name == 'Festival' ? null : '${String.fromCharCode(65 + i)}-${12 + i}',
        gate: 'Gate ${catIndex + 1}',
      ),
    );
    final subtotal = cat.price * qty;
    final fee = serviceFee(subtotal);
    final tax = taxOf(subtotal);
    final created = DateTime.now().subtract(Duration(days: daysAgo));
    return BookingModel(
      id: 'bk_$code',
      bookingCode: code,
      userId: MockData.demoUser.id,
      concert: concert,
      items: items,
      subtotal: subtotal,
      serviceFee: fee,
      tax: tax,
      discount: 0,
      total: subtotal + fee + tax,
      status: status,
      createdAt: created,
      paymentMethod: MockData.paymentMethods.first,
      paidAt: status == BookingStatus.paid || status == BookingStatus.used ? created : null,
    );
  }

  String generateBookingCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    return 'AFT-${List.generate(6, (_) => chars[_random.nextInt(chars.length)]).join()}';
  }

  String generateId(String prefix) =>
      '${prefix}_${DateTime.now().microsecondsSinceEpoch}${_random.nextInt(999)}';

  String generateVaNumber() =>
      List.generate(16, (i) => i < 5 ? '88608'[i] : '${_random.nextInt(10)}').join();

  /// Biaya layanan 3% (min Rp 5.000).
  static int serviceFee(int subtotal) => max(5000, (subtotal * 0.03).round());

  /// Pajak (mock, disederhanakan): 2% dari subtotal.
  static int taxOf(int subtotal) => (subtotal * 0.02).round();

  void replaceBooking(BookingModel booking) {
    final i = bookings.indexWhere((b) => b.id == booking.id);
    if (i >= 0) bookings[i] = booking;
  }
}
