import 'package:dio/dio.dart';
import 'dart:async';
import '../errors/error_mapper.dart';
import '../storage/token_storage.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(
      {required TokenStorage tokenStorage,
      required Future<void> Function() onUnauthorized})
      : _tokenStorage = tokenStorage,
        _onUnauthorized = onUnauthorized;

  final TokenStorage _tokenStorage;
  final Future<void> Function() _onUnauthorized;

  @override
  Future<void> onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    if (options.extra['skipAuth'] != true) {
      // Do not let the platform storage channel hold a protected request (and
      // Splash's /auth/me check) forever before Dio's network timeout starts.
      String? token;
      try {
        token = await _tokenStorage.read().timeout(const Duration(seconds: 5));
      } on TimeoutException {
        handler.reject(DioException(
          requestOptions: options,
          type: DioExceptionType.connectionTimeout,
        ));
        return;
      } catch (error) {
        handler.reject(DioException(
          requestOptions: options,
          error: error,
          type: DioExceptionType.unknown,
        ));
        return;
      }
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
      DioException err, ErrorInterceptorHandler handler) async {
    final isLogin = err.requestOptions.extra['skipAuth'] == true;
    final mapped = await ErrorMapper.fromDio(err, duringLogin: isLogin);
    if (mapped.isUnauthorized && !isLogin) await _onUnauthorized();
    handler.reject(err.copyWith(error: mapped));
  }
}
