import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../../../booking/data/models/booking_model.dart';
import '../../../booking/data/repositories/order_cache.dart';
import '../../../booking/domain/repositories/booking_repository.dart';
import '../../domain/repositories/payment_repository.dart';
import '../models/payment_method_model.dart';

/// Implementasi Pembayaran Simulator untuk backend Aftertix (`POST /api/orders/{id}/pay`).
class PaymentRepositoryImpl implements PaymentRepository {
  PaymentRepositoryImpl(this._client, this._cache, this._bookingRepo);

  final DioClient _client;
  final OrderCache _cache;
  final BookingRepository _bookingRepo;

  /// Metode simulasi yang didukung oleh enum `dto.PayRequest.method` di backend.
  static const List<PaymentMethodModel> _simulatorMethods = [
    PaymentMethodModel(
      code: 'qris',
      name: 'QRIS (Semua E-Wallet & Mobile Banking)',
      type: PaymentType.qris,
      fee: 0,
      brandColor: 'E11D48',
    ),
    PaymentMethodModel(
      code: 'va_bca',
      name: 'BCA Virtual Account',
      type: PaymentType.va,
      fee: 0,
      brandColor: '0066AE',
    ),
    PaymentMethodModel(
      code: 'ewallet',
      name: 'E-Wallet (Simulator)',
      type: PaymentType.ewallet,
      fee: 0,
      brandColor: '00AA13',
    ),
  ];

  @override
  Future<List<PaymentMethodModel>> getPaymentMethods() async => _simulatorMethods;

  @override
  Future<int> applyPromo({required String code, required int subtotal}) async {
    throw const ApiException('Kode promo belum tersedia saat ini.');
  }

  @override
  Future<BookingModel> createPayment({
    required String bookingId,
    required String methodCode,
    String? promoCode,
  }) async {
    final res = await _client.post(
      ApiEndpoints.payOrder(bookingId),
      data: {'method': methodCode},
    );
    final map = res is Map ? Map<String, dynamic>.from(res) : const <String, dynamic>{};
    final statusStr = (map['status'] as String?)?.toLowerCase() ?? 'paid';
    final status = BookingStatus.fromValue(statusStr);
    final method = _simulatorMethods.firstWhere(
      (m) => m.code == methodCode,
      orElse: () => _simulatorMethods.first,
    );

    final cached = _cache.get(bookingId);
    if (cached != null) {
      final updated = cached.copyWith(
        status: status,
        paymentMethod: method,
        paymentCode: 'SIMULATOR|${methodCode.toUpperCase()}|${cached.bookingCode}',
        paidAt: status == BookingStatus.paid ? DateTime.now() : null,
      );
      _cache.save(updated);

      if (status == BookingStatus.paid) {
        try {
          // Segera sinkronkan tiket asli (beserta `ticket_code` QR) dari GET /api/tickets.
          await _bookingRepo.getMyBookings();
        } catch (_) {
          // Tetap lanjut ke layar sukses walau sinkronisasi ulang ditunda.
        }
        return _cache.get(bookingId) ?? updated;
      }
      return updated;
    }

    return _bookingRepo.getBookingById(bookingId);
  }

  @override
  Future<BookingModel> checkPaymentStatus(String bookingId) =>
      _bookingRepo.getBookingById(bookingId);
}
