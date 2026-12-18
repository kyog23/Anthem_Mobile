import 'package:anthem_mobile/app.dart';
import 'package:anthem_mobile/core/storage/local_storage.dart';
import 'package:anthem_mobile/features/auth/data/repositories/auth_repository_mock.dart';
import 'package:anthem_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:anthem_mobile/features/booking/data/repositories/booking_repository_mock.dart';
import 'package:anthem_mobile/features/booking/presentation/providers/booking_providers.dart';
import 'package:anthem_mobile/features/concert/data/repositories/concert_repository_mock.dart';
import 'package:anthem_mobile/features/concert/presentation/providers/concert_providers.dart';
import 'package:anthem_mobile/features/notification/data/repositories/notification_repository_mock.dart';
import 'package:anthem_mobile/features/notification/presentation/providers/notification_providers.dart';
import 'package:anthem_mobile/features/payment/data/repositories/payment_repository_mock.dart';
import 'package:anthem_mobile/features/payment/presentation/providers/payment_providers.dart';
import 'package:anthem_mobile/mock/mock_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Aftertix flow: Splash -> Login -> Register -> Home', (tester) async {
    await initializeDateFormatting('id_ID');
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authRepositoryProvider.overrideWithValue(AuthRepositoryMock()),
          concertRepositoryProvider.overrideWithValue(ConcertRepositoryMock()),
          bookingRepositoryProvider.overrideWithValue(BookingRepositoryMock()),
          paymentRepositoryProvider.overrideWithValue(PaymentRepositoryMock()),
          notificationRepositoryProvider.overrideWithValue(NotificationRepositoryMock()),
        ],
        child: const AnthemApp(),
      ),
    );

    // 1. Splash screen menampilkan branding Aftertix
    expect(find.text('After'), findsOneWidget);
    expect(find.text('tix'), findsOneWidget);

    // 2. Setelah splash selesai -> langsung ke Login screen
    await tester.pump(const Duration(milliseconds: 2400));
    await tester.pumpAndSettle();
    expect(find.text('Masuk ke Akunmu'), findsOneWidget);

    // 3. Dari Login bisa pindah ke Register screen
    await tester.ensureVisible(find.text('Daftar Sekarang'));
    await tester.tap(find.text('Daftar Sekarang'));
    await tester.pumpAndSettle();
    expect(find.text('Buat Akun Baru'), findsOneWidget);

    // 4. Kembali ke Login, isi form login, lalu masuk ke Home page
    await tester.ensureVisible(find.text('Masuk'));
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Masuk ke Akunmu'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), MockData.demoUser.email);
    await tester.enterText(fields.at(1), MockData.demoPassword);
    await tester.pump();
    await tester.tap(find.text('Masuk'));

    // Selesaikan mockDelay login (800ms) + transisi + mockDelay fetch konser (800ms)
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Sedang Open Ticket'), findsOneWidget);

    // Bersihkan widget tree agar timer periodik (carousel/countdown) ikut dispose
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
