import 'package:dio/dio.dart';
import '../../core/errors/app_exception.dart';
import '../../core/errors/error_mapper.dart';
import '../../core/network/api_client.dart';
import '../../core/storage/token_storage.dart';
import '../models/user.dart';

class AuthRepository {
  AuthRepository(this._api, this._storage);
  final ApiClient _api;
  final TokenStorage _storage;

  Future<AppUser> login(String username, String password) async {
    try {
      final response = await _api.dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {'username': username, 'password': password},
        options: Options(
            contentType: Headers.formUrlEncodedContentType,
            extra: {'skipAuth': true}),
      );
      final token = response.data?['access_token'] as String?;
      if (token == null || token.isEmpty) {
        throw const AppException('Respons login tidak sesuai kontrak API.');
      }
      await _storage.write(token);
      try {
        return await me();
      } catch (_) {
        await _storage.clear();
        rethrow;
      }
    } on DioException catch (error) {
      throw error.error is AppException
          ? error.error! as AppException
          : await ErrorMapper.fromDio(error, duringLogin: true);
    }
  }

  Future<AppUser> me() async {
    try {
      final response = await _api.dio.get<Map<String, dynamic>>('/auth/me');
      return AppUser.fromJson(response.data!);
    } on DioException catch (error) {
      throw error.error is AppException
          ? error.error! as AppException
          : await ErrorMapper.fromDio(error);
    }
  }

  Future<void> logout() => _storage.clear();
}
