import 'package:dio/dio.dart';
import '../../core/errors/app_exception.dart';
import '../../core/errors/error_mapper.dart';
import '../../core/network/api_client.dart';
import '../models/transaction.dart';

class TransactionRepository {
  TransactionRepository(this._api);
  final ApiClient _api;

  Future<List<MoneyTransaction>> list() async {
    try {
      final response = await _api.dio.get<List<dynamic>>('/transactions');
      return (response.data ?? [])
          .map(
              (item) => MoneyTransaction.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (error) {
      throw error.error is AppException
          ? error.error! as AppException
          : await ErrorMapper.fromDio(error);
    }
  }

  Future<MoneyTransaction> create(MoneyTransaction transaction) async {
    try {
      final response = await _api.dio.post<Map<String, dynamic>>(
          '/transactions',
          data: transaction.toJson());
      return MoneyTransaction.fromJson(response.data!);
    } on DioException catch (error) {
      throw error.error is AppException
          ? error.error! as AppException
          : await ErrorMapper.fromDio(error);
    }
  }

  Future<MoneyTransaction> update(MoneyTransaction transaction) async {
    try {
      final response = await _api.dio.put<Map<String, dynamic>>(
          '/transactions/${transaction.id}',
          data: transaction.toJson());
      return MoneyTransaction.fromJson(response.data!);
    } on DioException catch (error) {
      throw error.error is AppException
          ? error.error! as AppException
          : await ErrorMapper.fromDio(error);
    }
  }
}
