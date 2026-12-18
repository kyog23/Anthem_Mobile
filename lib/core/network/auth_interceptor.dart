import 'package:dio/dio.dart';

import '../constants/api_endpoints.dart';
import '../storage/secure_storage.dart';

/// Menyisipkan header `Authorization: Bearer <jwt>` ke request yang butuh autentikasi.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._storage);

  final SecureStorage _storage;

  static bool _isPublicAuthPath(String path) =>
      path.endsWith(ApiEndpoints.login) || path.endsWith(ApiEndpoints.register);

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final hasAuthHeader = options.headers.containsKey('Authorization');
    if (!hasAuthHeader && !_isPublicAuthPath(options.path)) {
      final token = await _storage.readAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401 && !_isPublicAuthPath(err.requestOptions.path)) {
      try {
        await _storage.clear();
      } catch (_) {
        // Abaikan error storage lokal saat membersihkan sesi expired.
      }
    }
    handler.next(err);
  }
}
