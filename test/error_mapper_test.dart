import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabungku_project/core/errors/error_mapper.dart';

DioException dioError({
  DioExceptionType type = DioExceptionType.badResponse,
  int? status,
  dynamic data,
}) =>
    DioException(
      requestOptions: RequestOptions(path: '/test'),
      type: type,
      response: status == null
          ? null
          : Response<dynamic>(
              requestOptions: RequestOptions(path: '/test'),
              statusCode: status,
              data: data,
            ),
    );

void main() {
  test('memetakan 401 login dan sesi secara berbeda', () async {
    final login =
        await ErrorMapper.fromDio(dioError(status: 401), duringLogin: true);
    final session = await ErrorMapper.fromDio(dioError(status: 401));
    expect(login.message, 'Email/username atau password salah.');
    expect(login.isUnauthorized, isFalse);
    expect(session.message, 'Sesi berakhir, silakan login lagi.');
    expect(session.isUnauthorized, isTrue);
  });

  test('memetakan 403, 404, validasi string dan list, serta 5xx', () async {
    expect((await ErrorMapper.fromDio(dioError(status: 403))).message,
        'Anda tidak memiliki akses.');
    expect((await ErrorMapper.fromDio(dioError(status: 404))).message,
        'Data tidak ditemukan.');
    expect(
        (await ErrorMapper.fromDio(
                dioError(status: 400, data: {'detail': 'Judul wajib diisi'})))
            .message,
        'Judul wajib diisi');
    expect(
        (await ErrorMapper.fromDio(dioError(status: 422, data: {
          'detail': [
            {'msg': 'Nominal tidak valid'}
          ]
        })))
            .message,
        'Nominal tidak valid');
    expect((await ErrorMapper.fromDio(dioError(status: 500))).message,
        'Server sedang bermasalah.');
  });

  test('memetakan timeout secara spesifik', () async {
    for (final type in [
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.receiveTimeout,
    ]) {
      expect((await ErrorMapper.fromDio(dioError(type: type))).message,
          'Server terlalu lama merespons.');
    }
  });

  test('memetakan server tak terjangkau dan respons tak terduga', () async {
    final unreachable = await ErrorMapper.fromDio(
        dioError(type: DioExceptionType.connectionError));
    expect(unreachable.message, isNotEmpty);
    expect(
        (await ErrorMapper.fromDio(
                dioError(type: DioExceptionType.badResponse)))
            .message,
        'Terjadi kesalahan yang tidak terduga.');
  });
}
