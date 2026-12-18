import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/booking/presentation/pages/e_ticket_page.dart';
import '../../features/booking/presentation/pages/my_bookings_page.dart';
import '../../features/concert/presentation/pages/concert_detail_page.dart';
import '../../features/concert/presentation/pages/open_ticket_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/main_shell/presentation/pages/main_shell_page.dart';
import '../../features/notification/presentation/pages/notification_page.dart';
import '../../features/payment/presentation/pages/payment_page.dart';
import '../../features/payment/presentation/pages/payment_success_page.dart';
import '../../features/payment/presentation/pages/payment_waiting_page.dart';
import '../../features/profile/presentation/pages/edit_profile_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../../features/ticket_purchase/presentation/pages/buy_ticket_page.dart';
import 'route_names.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.listen(authProvider, (_, _) => refreshNotifier.refresh());
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: RoutePaths.splash,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final location = state.matchedLocation;

      if (auth.status == AuthStatus.unknown) {
        return location == RoutePaths.splash ? null : RoutePaths.splash;
      }

      final isPublic = RoutePaths.publicRoutes.contains(location);
      if (!auth.isAuthenticated && !isPublic) {
        return RoutePaths.login;
      }

      if (auth.isAuthenticated &&
          (location == RoutePaths.login || location == RoutePaths.register)) {
        return RoutePaths.home;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: RoutePaths.splash,
        pageBuilder: (_, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          child: const SplashPage(),
          transitionDuration: const Duration(milliseconds: 280),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      ),
      GoRoute(
        path: RoutePaths.login,
        pageBuilder: (_, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          child: const LoginPage(),
          transitionDuration: const Duration(milliseconds: 360),
          transitionsBuilder: (_, animation, _, child) {
            final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween(begin: const Offset(0, 0.04), end: Offset.zero).animate(curved),
                child: child,
              ),
            );
          },
        ),
      ),
      GoRoute(
        path: RoutePaths.register,
        pageBuilder: (_, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          child: const RegisterPage(),
          transitionDuration: const Duration(milliseconds: 320),
          transitionsBuilder: (_, animation, _, child) {
            final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween(begin: const Offset(0.06, 0), end: Offset.zero).animate(curved),
                child: child,
              ),
            );
          },
        ),
      ),

      // Bottom Navigation Shell (4 Tab)
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => MainShellPage(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: RoutePaths.home, builder: (_, _) => const HomePage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: RoutePaths.explore, builder: (_, _) => const OpenTicketPage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: RoutePaths.bookings, builder: (_, _) => const MyBookingsPage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: RoutePaths.profile, builder: (_, _) => const ProfilePage()),
            ],
          ),
        ],
      ),

      // Halaman Full-Screen (di atas bottom nav)
      GoRoute(
        path: RoutePaths.notifications,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const NotificationPage(),
      ),
      GoRoute(
        path: RoutePaths.editProfile,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const EditProfilePage(),
      ),
      GoRoute(
        path: RoutePaths.concertDetail,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, s) => ConcertDetailPage(concertId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: RoutePaths.buyTicket,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, s) => BuyTicketPage(concertId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: RoutePaths.payment,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, s) => PaymentPage(bookingId: s.pathParameters['bookingId']!),
      ),
      GoRoute(
        path: RoutePaths.paymentWaiting,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, s) => PaymentWaitingPage(bookingId: s.pathParameters['bookingId']!),
      ),
      GoRoute(
        path: RoutePaths.paymentSuccess,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, s) => PaymentSuccessPage(bookingId: s.pathParameters['bookingId']!),
      ),
      GoRoute(
        path: RoutePaths.eTicket,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, s) => ETicketPage(bookingId: s.pathParameters['bookingId']!),
      ),
    ],
  );
});
