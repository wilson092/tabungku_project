import 'package:dio/dio.dart';
import '../config.dart';
import '../storage/token_storage.dart';
import 'auth_interceptor.dart';

class ApiClient {
  ApiClient(TokenStorage storage, Future<void> Function() onUnauthorized)
      : dio = Dio(BaseOptions(
          baseUrl: AppConfig.apiBaseUrl,
          connectTimeout: const Duration(seconds: 12),
          sendTimeout: const Duration(seconds: 12),
          receiveTimeout: const Duration(seconds: 18),
          headers: const {'Accept': 'application/json'},
        )) {
    dio.interceptors.add(
        AuthInterceptor(tokenStorage: storage, onUnauthorized: onUnauthorized));
  }

  final Dio dio;
}
