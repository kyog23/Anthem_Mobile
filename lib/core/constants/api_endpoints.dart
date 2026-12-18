/// Daftar endpoint REST API backend Aftertix (`basePath: /api`).
abstract final class ApiEndpoints {
  static const String _api = '/api';

  // Auth & Akun
  static const String register = '$_api/auth/register';
  static const String login = '$_api/auth/login';
  static const String authMe = '$_api/auth/me';
  static const String profileMe = '$_api/profile/me';

  // Katalog Event, Kategori & Venue
  static const String events = '$_api/events';
  static String eventDetail(String slug) => '$_api/events/$slug';
  static const String categories = '$_api/categories';
  static const String venues = '$_api/venues';

  // Checkout, Order & Pembayaran Simulator
  static const String orders = '$_api/orders';
  static String payOrder(String id) => '$_api/orders/$id/pay';

  // Tiket Saya
  static const String tickets = '$_api/tickets';
}
