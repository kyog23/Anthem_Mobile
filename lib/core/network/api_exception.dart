import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Exception terpadu untuk semua error jaringan / API.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  factory ApiException.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException('Koneksi ke server timeout. Coba lagi ya.');
      case DioExceptionType.connectionError:
        return ApiException(
          kIsWeb
              ? 'Gagal terhubung ke server (periksa koneksi internet atau konfigurasi CORS backend).'
              : 'Tidak dapat terhubung ke server. Periksa koneksi internetmu.',
        );
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode;
        final data = e.response?.data;
        String? serverMsg;
        if (data is Map) {
          final raw = data['error'] ?? data['message'];
          if (raw is String && raw.trim().isNotEmpty) {
            serverMsg = raw.trim();
          }
        } else if (data is String && data.trim().isNotEmpty) {
          serverMsg = data.trim();
        }
        return ApiException(
          serverMsg ?? _fallbackMessage(status),
          statusCode: status,
        );
      case DioExceptionType.cancel:
        return const ApiException('Permintaan dibatalkan.');
      default:
        return const ApiException('Terjadi kesalahan jaringan. Coba lagi nanti.');
    }
  }

  static String _fallbackMessage(int? status) => switch (status) {
        400 => 'Data yang dikirim tidak valid. Periksa kembali isianmu.',
        401 => 'Sesi tidak valid atau email/password salah.',
        403 => 'Akses ditolak untuk akun ini.',
        404 => 'Data tidak ditemukan.',
        409 => 'Permintaan bentrok dengan status saat ini (kuota/data sudah dipakai).',
        503 => 'Layanan pembayaran sedang tidak aktif. Coba lagi nanti.',
        _ => 'Terjadi kesalahan pada server. Coba lagi nanti.',
      };

  @override
  String toString() => message;
}
