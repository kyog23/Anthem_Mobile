import '../../../booking/data/models/booking_model.dart';
import '../../data/models/payment_method_model.dart';

abstract interface class PaymentRepository {
  Future<List<PaymentMethodModel>> getPaymentMethods();

  /// Mengembalikan nominal diskon bila kode promo valid.
  Future<int> applyPromo({required String code, required int subtotal});

  /// Membuat transaksi pembayaran → booking berisi kode VA / QR & deadline.
  Future<BookingModel> createPayment({
    required String bookingId,
    required String methodCode,
    String? promoCode,
  });

  /// Cek status pembayaran (polling / callback dari payment gateway).
  Future<BookingModel> checkPaymentStatus(String bookingId);
}
