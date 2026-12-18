import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/env.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../../booking/data/repositories/order_cache.dart';
import '../../../booking/presentation/providers/booking_providers.dart';
import '../../../notification/presentation/providers/notification_providers.dart';
import '../../data/models/auth_response.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/auth_repository_mock.dart';
import '../../domain/repositories/auth_repository.dart';

/// Ganti implementasi cukup lewat `Env.useMock`.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return Env.useMock ? AuthRepositoryMock() : AuthRepositoryImpl(ref.watch(dioClientProvider));
});

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  const AuthState({required this.status, this.user});

  const AuthState.unknown() : this(status: AuthStatus.unknown);
  const AuthState.unauthenticated() : this(status: AuthStatus.unauthenticated);

  final AuthStatus status;
  final UserModel? user;

  bool get isAuthenticated => status == AuthStatus.authenticated;
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);

class AuthNotifier extends Notifier<AuthState> {
  AuthRepository get _repo => ref.read(authRepositoryProvider);
  SecureStorage get _storage => ref.read(secureStorageProvider);

  @override
  AuthState build() => const AuthState.unknown();

  /// Dipanggil di splash: cek token & user yang tersimpan.
  Future<void> restoreSession() async {
    try {
      final token = await _storage.readAccessToken();
      final userJson = await _storage.readUserJson();
      if (token == null || token.isEmpty || userJson == null) {
        state = const AuthState.unauthenticated();
        return;
      }
      var user = UserModel.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
      if (!Env.useMock) {
        // Validasi token ke backend & ambil profil terbaru.
        final remoteUser = await _repo.me();
        user = remoteUser.phone.isEmpty && user.phone.isNotEmpty
            ? remoteUser.copyWith(phone: user.phone)
            : remoteUser;
        await _storage.saveUserJson(jsonEncode(user.toJson()));
      }
      state = AuthState(status: AuthStatus.authenticated, user: user);
    } catch (_) {
      try {
        await _storage.clear();
      } catch (_) {
        // Abaikan error storage lokal.
      }
      state = const AuthState.unauthenticated();
    }
  }

  Future<void> login({required String email, required String password}) async {
    final res = await _repo.login(email: email, password: password);
    await _persist(res);
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    final res = await _repo.register(
      fullName: fullName,
      email: email,
      phone: phone,
      password: password,
    );
    await _persist(res);
  }

  Future<void> forgotPassword(String email) => _repo.forgotPassword(email);

  Future<void> updateProfile({required String fullName, required String phone}) async {
    final current = state.user;
    if (current == null) return;
    final user = await _repo.updateProfile(current.copyWith(fullName: fullName, phone: phone));
    await _storage.saveUserJson(jsonEncode(user.toJson()));
    state = AuthState(status: AuthStatus.authenticated, user: user);
  }

  Future<void> logout() async {
    try {
      await _repo.logout();
    } catch (_) {
      // Abaikan error jaringan, tetap hapus sesi lokal.
    }
    await _storage.clear();
    ref.read(orderCacheProvider).clear();
    ref.invalidate(myBookingsProvider);
    ref.invalidate(notificationsProvider);
    state = const AuthState.unauthenticated();
  }

  Future<void> _persist(AuthResponse res) async {
    await _storage.saveTokens(access: res.accessToken, refresh: res.refreshToken);
    await _storage.saveUserJson(jsonEncode(res.user.toJson()));
    ref.read(orderCacheProvider).clear();
    ref.invalidate(myBookingsProvider);
    ref.invalidate(notificationsProvider);
    state = AuthState(status: AuthStatus.authenticated, user: res.user);
  }
}
