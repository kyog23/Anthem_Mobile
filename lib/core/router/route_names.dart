/// Path route terpusat. Gunakan helper method untuk route berparameter.
abstract final class RoutePaths {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';

  // Tab utama (bottom nav)
  static const String home = '/home';
  static const String explore = '/explore';
  static const String bookings = '/bookings';
  static const String profile = '/profile';

  static const String notifications = '/notifications';
  static const String editProfile = '/profile/edit';

  static const String concertDetail = '/concert/:id';
  static const String buyTicket = '/concert/:id/buy';
  static const String payment = '/payment/:bookingId';
  static const String paymentWaiting = '/payment/:bookingId/waiting';
  static const String paymentSuccess = '/payment/:bookingId/success';
  static const String eTicket = '/ticket/:bookingId';

  static String concert(String id) => '/concert/$id';
  static String buy(String concertId) => '/concert/$concertId/buy';
  static String pay(String bookingId) => '/payment/$bookingId';
  static String waiting(String bookingId) => '/payment/$bookingId/waiting';
  static String success(String bookingId) => '/payment/$bookingId/success';
  static String ticket(String bookingId) => '/ticket/$bookingId';

  static const Set<String> publicRoutes = {splash, login, register};
}
