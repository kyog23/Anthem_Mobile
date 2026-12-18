import 'package:dio/dio.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/auth_response.dart';
import '../models/user_model.dart';

/// Implementasi Auth untuk backend Aftertix (`https://aftertix-backend-production.up.railway.app`).
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._client);

  final DioClient _client;

  @override
  Future<AuthResponse> login({required String email, required String password}) async {
    final res = await _client.post(
      ApiEndpoints.login,
      data: {'email': email.trim(), 'password': password},
    );
    final map = _asMap(res);
    final token = (map['access_token'] as String?)?.trim() ?? '';
    if (token.isEmpty) {
      throw const ApiException('Token autentikasi tidak ditemukan dari server.');
    }
    return _buildAuthResponse(
      token: token,
      fallbackId: map['id']?.toString() ?? '',
      fallbackEmail: email.trim(),
    );
  }

  @override
  Future<AuthResponse> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    final cleanEmail = email.trim();
    final cleanPhone = phone.trim();
    final payload = <String, dynamic>{
      'full_name': fullName.trim(),
      'email': cleanEmail,
      'password': password,
      if (cleanPhone.isNotEmpty) 'phone_number': cleanPhone,
    };

    final res = await _client.post(ApiEndpoints.register, data: payload);
    final map = _asMap(res);
    var token = (map['access_token'] as String?)?.trim() ?? '';

    // Beberapa alur backend membuat akun di /register dan mengharuskan /login untuk JWT.
    if (token.isEmpty) {
      final loginRes = await _client.post(
        ApiEndpoints.login,
        data: {'email': cleanEmail, 'password': password},
      );
      token = (_asMap(loginRes)['access_token'] as String?)?.trim() ?? '';
    }
    if (token.isEmpty) {
      throw const ApiException('Pendaftaran berhasil, silakan login menggunakan akun barumu.');
    }

    return _buildAuthResponse(
      token: token,
      fallbackId: map['id']?.toString() ?? '',
      fallbackName: fullName.trim(),
      fallbackEmail: cleanEmail,
      fallbackPhone: cleanPhone,
    );
  }

  @override
  Future<void> forgotPassword(String email) async {
    throw const ApiException('Fitur reset password belum tersedia di server saat ini.');
  }

  @override
  Future<UserModel> me() async {
    final accountRes = await _client.get(ApiEndpoints.authMe);
    return _hydrateProfile(_asMap(accountRes));
  }

  @override
  Future<UserModel> updateProfile(UserModel user) async {
    throw const ApiException('Fitur ubah profil belum tersedia di server saat ini.');
  }

  @override
  Future<void> logout() async {
    // JWT bersifat stateless di backend; sesi cukup dibersihkan di penyimpanan lokal.
  }

  Future<AuthResponse> _buildAuthResponse({
    required String token,
    String fallbackId = '',
    String fallbackName = '',
    String fallbackEmail = '',
    String fallbackPhone = '',
  }) async {
    final authOpts = Options(headers: {'Authorization': 'Bearer $token'});
    Map<String, dynamic> accountMap;
    try {
      final accountRes = await _client.get(ApiEndpoints.authMe, options: authOpts);
      accountMap = _asMap(accountRes);
    } catch (_) {
      accountMap = {
        'id': fallbackId,
        'full_name': fallbackName,
        'email': fallbackEmail,
      };
    }

    final user = await _hydrateProfile(
      accountMap,
      options: authOpts,
      fallbackPhone: fallbackPhone,
    );
    final exp = (accountMap['exp'] as num?)?.toInt();
    final iat = (accountMap['iat'] as num?)?.toInt();
    final expiresIn = (exp != null && iat != null && exp > iat) ? (exp - iat) : 0;

    return AuthResponse(
      accessToken: token,
      refreshToken: '',
      expiresIn: expiresIn,
      user: user,
    );
  }

  Future<UserModel> _hydrateProfile(
    Map<String, dynamic> accountMap, {
    Options? options,
    String fallbackPhone = '',
  }) async {
    var user = UserModel.fromJson(accountMap);
    if (user.phone.isEmpty && fallbackPhone.isNotEmpty) {
      user = user.copyWith(phone: fallbackPhone);
    }
    try {
      final profileRes = await _client.get(ApiEndpoints.profileMe, options: options);
      final profile = _asMap(profileRes);
      final avatar = (profile['avatar_url'] as String?)?.trim();
      final username = (profile['username'] as String?)?.trim();
      final createdAtStr = profile['created_at'] as String?;
      user = user.copyWith(
        avatarUrl: (avatar != null && avatar.isNotEmpty) ? avatar : user.avatarUrl,
        username: (username != null && username.isNotEmpty) ? username : user.username,
        createdAt: (createdAtStr != null && createdAtStr.isNotEmpty)
            ? DateTime.tryParse(createdAtStr) ?? user.createdAt
            : user.createdAt,
      );
    } catch (_) {
      // Profil tambahan bersifat opsional; gunakan data /api/auth/me bila belum ada.
    }
    return user;
  }

  static Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return const {};
  }
}
