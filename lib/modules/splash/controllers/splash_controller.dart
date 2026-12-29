import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/services/session_service.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/errors/error_mapper.dart';
import '../../../core/storage/token_storage.dart';
import '../../../data/repositories/auth_repository.dart';

class SplashController extends GetxController {
  SplashController(this._storage, this._auth, this._session);
  final TokenStorage _storage;
  final AuthRepository _auth;
  final SessionService _session;
  // Start false so onReady's first check is not rejected by the re-entry guard.
  final isChecking = false.obs;
  final error = RxnString();
  void openLogin() => Get.offAllNamed(Routes.login);

  @override
  void onReady() {
    super.onReady();
    checkSession();
  }

  Future<void> checkSession() async {
    if (isChecking.value) return;
    isChecking.value = true;
    error.value = null;
    try {
      // Secure storage may be unavailable on a device. Handle read failure
      // separately: it does not prove that no token exists.
      String? token;
      try {
        token = await _storage.read().timeout(const Duration(seconds: 5));
      } on TimeoutException {
        error.value = 'Penyimpanan sesi terlalu lama merespons.';
        return;
      } catch (_) {
        error.value = 'Sesi tidak dapat diperiksa. Coba lagi.';
        return;
      }
      if (token == null || !_hasValidJwtExpiry(token)) {
        _session.resetForLogin();
        Get.offAllNamed(Routes.login);
        unawaited(_clearTokenSafely());
        return;
      }
      final user = await _auth.me();
      _session.setUser(user);
      Get.offAllNamed(Routes.home);
    } on DioException catch (exception) {
      final mapped = exception.error is AppException
          ? exception.error! as AppException
          : await ErrorMapper.fromDio(exception);
      if (mapped.isUnauthorized) {
        _session.resetForLogin();
        Get.offAllNamed(Routes.login);
        unawaited(_clearTokenSafely());
      } else {
        error.value = mapped.message;
      }
    } on TimeoutException {
      error.value = 'Penyimpanan sesi terlalu lama merespons.';
    } on AppException catch (exception) {
      error.value = exception.message;
    } catch (_) {
      // A secure-storage platform failure is not proof that the user has no
      // token. Show a retry path instead of silently treating it as logout.
      error.value = 'Sesi tidak dapat diperiksa. Coba lagi.';
    } finally {
      isChecking.value = false;
    }
  }

  Future<void> _clearTokenSafely() async {
    try {
      await _storage.clear().timeout(const Duration(seconds: 5));
    } on TimeoutException {
      // Continue to Login even if the platform storage plugin is unresponsive.
    } catch (_) {
      // The login screen remains usable and a successful login replaces token.
    }
  }

  bool _hasValidJwtExpiry(String token) {
    try {
      final segments = token.split('.');
      if (segments.length != 3) return false;
      final normalized = base64Url.normalize(segments[1]);
      final payload = jsonDecode(utf8.decode(base64Url.decode(normalized)))
          as Map<String, dynamic>;
      final exp = payload['exp'];
      if (exp is! num) return false;
      return DateTime.fromMillisecondsSinceEpoch(exp.toInt() * 1000)
          .isAfter(DateTime.now());
    } catch (_) {
      return false;
    }
  }
}
