import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/env.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/models/booking_model.dart';
import '../../data/repositories/booking_repository_impl.dart';
import '../../data/repositories/booking_repository_mock.dart';
import '../../data/repositories/order_cache.dart';
import '../../domain/repositories/booking_repository.dart';

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return Env.useMock
      ? BookingRepositoryMock()
      : BookingRepositoryImpl(
          ref.watch(dioClientProvider),
          ref.watch(orderCacheProvider),
        );
});

final myBookingsProvider = FutureProvider<List<BookingModel>>((ref) {
  return ref.watch(bookingRepositoryProvider).getMyBookings();
});

final bookingDetailProvider = FutureProvider.family<BookingModel, String>((ref, id) {
  return ref.watch(bookingRepositoryProvider).getBookingById(id);
});
