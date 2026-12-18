import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/env.dart';
import '../storage/secure_storage.dart';
import 'api_exception.dart';
import 'auth_interceptor.dart';

final dioClientProvider = Provider<DioClient>((ref) {
  return DioClient(ref.watch(secureStorageProvider));
});

/// Wrapper Dio untuk komunikasi dengan backend Aftertix (Go REST API).
class DioClient {
  DioClient(SecureStorage storage, {String? baseUrl})
      : _dio = Dio(
          BaseOptions(
            baseUrl: baseUrl ?? Env.baseUrl,
            connectTimeout: Env.connectTimeout,
            receiveTimeout: Env.receiveTimeout,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        ) {
    _dio.interceptors.add(AuthInterceptor(storage));
    if (kDebugMode) {
      _dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true));
    }
  }

  final Dio _dio;

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
    Options? options,
  }) =>
      _request(() => _dio.get(path, queryParameters: query, options: options));

  Future<dynamic> post(
    String path, {
    Object? data,
    Options? options,
  }) =>
      _request(() => _dio.post(path, data: data, options: options));

  Future<dynamic> put(
    String path, {
    Object? data,
    Options? options,
  }) =>
      _request(() => _dio.put(path, data: data, options: options));

  Future<dynamic> delete(String path, {Options? options}) =>
      _request(() => _dio.delete(path, options: options));

  Future<dynamic> _request(Future<Response<dynamic>> Function() call) async {
    try {
      final res = await call();
      return res.data;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
