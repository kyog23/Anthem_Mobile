import '../../../../core/config/env.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../mock/mock_database.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/auth_response.dart';
import '../models/user_model.dart';

class AuthRepositoryMock implements AuthRepository {
  AuthRepositoryMock([MockDatabase? db]) : _db = db ?? MockDatabase.instance;

  final MockDatabase _db;
  UserModel? _current;

  AuthResponse _issue(UserModel user) {
    _current = user;
    return AuthResponse(
      accessToken: 'mock_access_${user.id}_${DateTime.now().millisecondsSinceEpoch}',
      refreshToken: 'mock_refresh_${user.id}',
      expiresIn: 3600,
      user: user,
    );
  }

  @override
  Future<AuthResponse> login({required String email, required String password}) async {
    await Future<void>.delayed(Env.mockDelay);
    final entry = _db.users[email.trim().toLowerCase()];
    if (entry == null || entry.$2 != password) {
      throw const ApiException('Email atau password salah', statusCode: 401);
    }
    return _issue(entry.$1);
  }

  @override
  Future<AuthResponse> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    await Future<void>.delayed(Env.mockDelay);
    final key = email.trim().toLowerCase();
    if (_db.users.containsKey(key)) {
      throw const ApiException('Email sudah terdaftar', statusCode: 409);
    }
    final user = UserModel(
      id: _db.generateId('usr'),
      fullName: fullName.trim(),
      email: key,
      phone: phone.trim(),
      avatarUrl: null,
      createdAt: DateTime.now(),
    );
    _db.users[key] = (user, password);
    return _issue(user);
  }

  @override
  Future<void> forgotPassword(String email) => Future<void>.delayed(Env.mockDelay);

  @override
  Future<UserModel> me() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final user = _current;
    if (user == null) throw const ApiException('Sesi berakhir', statusCode: 401);
    return user;
  }

  @override
  Future<UserModel> updateProfile(UserModel user) async {
    await Future<void>.delayed(Env.mockDelay);
    _current = user;
    final entry = _db.users[user.email];
    if (entry != null) _db.users[user.email] = (user, entry.$2);
    return user;
  }

  @override
  Future<void> logout() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    _current = null;
  }
}
