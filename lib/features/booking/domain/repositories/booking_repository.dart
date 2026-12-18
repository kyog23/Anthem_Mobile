import '../../data/models/booking_model.dart';
import '../entities/create_booking_request.dart';

abstract interface class BookingRepository {
  /// Membuat booking berstatus `pending` (tiket di-hold sementara).
  Future<BookingModel> createBooking(CreateBookingRequest request);

  Future<List<BookingModel>> getMyBookings();

  Future<BookingModel> getBookingById(String id);

  Future<BookingModel> cancelBooking(String id);
}
