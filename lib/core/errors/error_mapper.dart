import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'app_exception.dart';

abstract final class ErrorMapper {
  static Future<AppException> fromDio(DioException error,
      {bool duringLogin = false}) async {
    final status = error.response?.statusCode;
    if (status == 401) {
      return AppException(
        duringLogin
            ? 'Email/username atau password salah.'
            : 'Sesi berakhir, silakan login lagi.',
        statusCode: status,
        isUnauthorized: !duringLogin,
      );
    }
    if (status == 403) {
      return AppException('Anda tidak memiliki akses.', statusCode: status);
    }
    if (status == 404) {
      return AppException('Data tidak ditemukan.', statusCode: status);
    }
    if (status == 400 || status == 422) {
      return AppException(_validationMessage(error.response?.data),
          statusCode: status);
    }
    if (status != null && status >= 500) {
      return AppException('Server sedang bermasalah.', statusCode: status);
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const AppException('Server terlalu lama merespons.');
      case DioExceptionType.connectionError:
      case DioExceptionType.unknown:
        if (!await _hasConnection()) {
          return const AppException('Tidak ada koneksi internet.');
        }
        return const AppException('Server tidak dapat dihubungi.');
      case DioExceptionType.cancel:
        return const AppException('Permintaan dibatalkan.');
      case DioExceptionType.badCertificate:
        return const AppException(
            'Sertifikat server tidak dapat diverifikasi.');
      case DioExceptionType.badResponse:
        return const AppException('Terjadi kesalahan yang tidak terduga.');
    }
  }

  static String _validationMessage(dynamic data) {
    final detail = data is Map ? data['detail'] : null;
    if (detail is String && detail.trim().isNotEmpty) {
      return detail;
    }
    if (detail is List) {
      final messages = detail
          .map((item) {
            if (item is Map && item['msg'] is String) {
              return item['msg'].toString();
            }
            return item.toString();
          })
          .where((message) => message.trim().isNotEmpty)
          .toList();
      if (messages.isNotEmpty) {
        return messages.join('\n');
      }
    }
    return 'Periksa kembali data yang dimasukkan.';
  }

  static Future<bool> _hasConnection() async {
    try {
      final result = await Connectivity()
          .checkConnectivity()
          .timeout(const Duration(seconds: 2));
      return result.any((item) => item != ConnectivityResult.none);
    } catch (_) {
      return true;
    }
  }
}
