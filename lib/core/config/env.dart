/// Konfigurasi environment aplikasi.
///
/// Secara default terhubung ke backend produksi Aftertix di Railway (`useMock = false`).
abstract final class Env {
  static const String appName = 'Aftertix';

  /// `true`  -> pakai data dummy (mock) di memori.
  /// `false` -> pakai REST API backend Aftertix.
  static const bool useMock = false;

  /// Base URL backend Aftertix. Bisa di-override saat build:
  /// `flutter run --dart-define=BASE_URL=https://aftertix-backend-production.up.railway.app`
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'https://aftertix-backend-production.up.railway.app',
  );

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 20);

  /// Simulasi delay jaringan untuk mock repository (hanya aktif saat `useMock = true`).
  static const Duration mockDelay = Duration(milliseconds: 800);

  /// Batas waktu reservasi tiket sebelum pembayaran (sesuai backend: 15 menit).
  static const Duration reservationTime = Duration(minutes: 15);

  /// Batas waktu pembayaran setelah memilih metode.
  static const Duration paymentTime = Duration(minutes: 15);

  /// Maksimal item per order sesuai aturan backend (`POST /api/orders`: 1–10 item).
  static const int maxTicketPerUser = 10;
}
