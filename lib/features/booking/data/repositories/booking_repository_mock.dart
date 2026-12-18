import '../../../../core/config/env.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../mock/mock_database.dart';
import '../../../../mock/mock_data.dart';
import '../../domain/entities/create_booking_request.dart';
import '../../domain/repositories/booking_repository.dart';
import '../models/booking_item_model.dart';
import '../models/booking_model.dart';

class BookingRepositoryMock implements BookingRepository {
  BookingRepositoryMock([MockDatabase? db]) : _db = db ?? MockDatabase.instance;

  final MockDatabase _db;

  @override
  Future<BookingModel> createBooking(CreateBookingRequest request) async {
    await Future<void>.delayed(Env.mockDelay);
    final concert = _db.concerts.firstWhere(
      (c) => c.id == request.concertId,
      orElse: () => throw const ApiException('Konser tidak ditemukan'),
    );
    final cat = concert.ticketCategories.firstWhere(
      (t) => t.id == request.ticketCategoryId,
      orElse: () => throw const ApiException('Kategori tiket tidak ditemukan'),
    );
    if (cat.remaining < request.quantity) {
      throw const ApiException('Maaf, kuota tiket tidak mencukupi');
    }

    final code = _db.generateBookingCode();
    final gateNo = concert.ticketCategories.indexOf(cat) + 1;
    final items = <BookingItemModel>[
      for (var i = 0; i < request.holders.length; i++)
        BookingItemModel(
          id: '${code}_$i',
          ticketCategory: cat,
          holderName: request.holders[i].name,
          holderIdNumber: request.holders[i].idNumber,
          qrCode: 'AFTERTIX|$code|${i + 1}',
          seat: cat.name == 'Festival' ? null : '${String.fromCharCode(65 + i)}-${20 + i}',
          gate: 'Gate $gateNo',
        ),
    ];

    final subtotal = cat.price * request.quantity;
    final fee = MockDatabase.serviceFee(subtotal);
    final tax = MockDatabase.taxOf(subtotal);
    final booking = BookingModel(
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
      status: BookingStatus.pending,
      createdAt: DateTime.now(),
      paymentDeadline: DateTime.now().add(Env.paymentTime),
    );
    _db.bookings.insert(0, booking);
    return booking;
  }

  @override
  Future<List<BookingModel>> getMyBookings() async {
    await Future<void>.delayed(Env.mockDelay);
    _expireOverdue();
    final list = [..._db.bookings]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<BookingModel> getBookingById(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    _expireOverdue();
    return _db.bookings.firstWhere(
      (b) => b.id == id,
      orElse: () => throw const ApiException('Booking tidak ditemukan', statusCode: 404),
    );
  }

  @override
  Future<BookingModel> cancelBooking(String id) async {
    await Future<void>.delayed(Env.mockDelay);
    final b = await getBookingById(id);
    final updated = b.copyWith(status: BookingStatus.cancelled);
    _db.replaceBooking(updated);
    return updated;
  }

  void _expireOverdue() {
    final now = DateTime.now();
    for (final b in [..._db.bookings]) {
      if (b.status == BookingStatus.pending &&
          b.paymentDeadline != null &&
          b.paymentDeadline!.isBefore(now)) {
        _db.replaceBooking(b.copyWith(status: BookingStatus.expired));
      }
    }
  }
}
