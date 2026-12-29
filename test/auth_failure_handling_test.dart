import 'dart:convert';

import 'package:dio/dio.dart' as dio;
import 'package:dio/dio.dart'
    show
        DioException,
        DioExceptionType,
        ErrorInterceptorHandler,
        Interceptor,
        RequestOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:tabungku_project/app/routes/app_routes.dart';
import 'package:tabungku_project/app/services/session_service.dart';
import 'package:tabungku_project/core/errors/error_mapper.dart';
import 'package:tabungku_project/core/network/auth_interceptor.dart';
import 'package:tabungku_project/core/network/api_client.dart';
import 'package:tabungku_project/core/storage/token_storage.dart';
import 'package:tabungku_project/data/models/user.dart';
import 'package:tabungku_project/data/repositories/auth_repository.dart';
import 'package:tabungku_project/modules/splash/controllers/splash_controller.dart';

class _MemoryTokenStorage extends TokenStorage {
  _MemoryTokenStorage(this.value) : super(const FlutterSecureStorage());

  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> clear() async => value = null;
}

class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository()
      : super(
          ApiClient(_MemoryTokenStorage(null), () async {}),
          _MemoryTokenStorage(null),
        );

  @override
  Future<AppUser> me() async => const AppUser(id: 1, username: 'uji');

  @override
  Future<void> logout() async {}
}

String _jwtWithExp(int seconds) {
  final payload = base64Url.encode(utf8.encode(jsonEncode({'exp': seconds})));
  return 'header.$payload.signature';
}

DioException _dioError(
    {DioExceptionType type = DioExceptionType.badResponse, int? status}) {
  final options = RequestOptions(path: '/protected');
  return DioException(
    requestOptions: options,
    type: type,
    response: status == null
        ? null
        : dio.Response<void>(requestOptions: options, statusCode: status),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('timeout mostra mensagem específica', () async {
    final result = await ErrorMapper.fromDio(
      _dioError(type: DioExceptionType.receiveTimeout),
    );
    expect(result.message, 'Server terlalu lama merespons.');
  });

  test('galat 500 menunjukkan pesan server bermasalah', () async {
    final result = await ErrorMapper.fromDio(_dioError(status: 500));
    expect(result.message, 'Server sedang bermasalah.');
  });

  testWidgets('JWT kedaluwarsa dibersihkan dan Splash mengarahkan ke login',
      (tester) async {
    final storage = _MemoryTokenStorage(_jwtWithExp(1));
    final session = SessionService(_FakeAuthRepository());
    Get.testMode = true;
    Get.reset();
    await tester.pumpWidget(GetMaterialApp(
      initialRoute: Routes.splash,
      getPages: [
        GetPage(name: Routes.splash, page: () => const SizedBox()),
        GetPage(name: Routes.login, page: () => const SizedBox()),
      ],
    ));
    final controller =
        SplashController(storage, _FakeAuthRepository(), session);
    Get.put<SplashController>(controller);
    controller.onReady();
    await tester.pumpAndSettle();

    expect(Get.currentRoute, Routes.login);
    expect(storage.value, isNull);
    expect(controller.isChecking.value, isFalse);
    await tester.pumpWidget(const SizedBox());
    Get.reset();
    Get.testMode = false;
  });

  test('401 token terlindungi memanggil pengalihan sesi sekali', () async {
    var unauthorizedCalls = 0;
    final interceptor = AuthInterceptor(
      tokenStorage: _MemoryTokenStorage('bad-token'),
      onUnauthorized: () async => unauthorizedCalls++,
    );
    final handler = _RecordingErrorHandler();

    await interceptor.onError(_dioError(status: 401), handler);

    expect(unauthorizedCalls, 1);
    expect((handler.rejected?.error as dynamic).message,
        'Sesi berakhir, silakan login lagi.');
  });
}

class _RecordingErrorHandler extends ErrorInterceptorHandler {
  DioException? rejected;

  @override
  void reject(DioException error,
      [bool callFollowingErrorInterceptor = false]) {
    rejected = error;
  }
}
