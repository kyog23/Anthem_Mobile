import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/env.dart';
import '../../../../core/network/dio_client.dart';
import '../../../booking/data/repositories/order_cache.dart';
import '../../../booking/presentation/providers/booking_providers.dart';
import '../../data/models/payment_method_model.dart';
import '../../data/repositories/payment_repository_impl.dart';
import '../../data/repositories/payment_repository_mock.dart';
import '../../domain/repositories/payment_repository.dart';

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  return Env.useMock
      ? PaymentRepositoryMock()
      : PaymentRepositoryImpl(
          ref.watch(dioClientProvider),
          ref.watch(orderCacheProvider),
          ref.watch(bookingRepositoryProvider),
        );
});

final paymentMethodsProvider = FutureProvider<List<PaymentMethodModel>>((ref) {
  return ref.watch(paymentRepositoryProvider).getPaymentMethods();
});
