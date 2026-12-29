import 'package:dio/dio.dart';
import '../../core/errors/app_exception.dart';
import '../../core/errors/error_mapper.dart';
import '../../core/network/api_client.dart';
import '../models/todo.dart';

class TodoRepository {
  TodoRepository(this._api);
  final ApiClient _api;

  Future<List<Todo>> list() async {
    try {
      final response = await _api.dio.get<List<dynamic>>('/todos');
      return (response.data ?? [])
          .map((item) => Todo.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (error) {
      throw error.error is AppException
          ? error.error! as AppException
          : await ErrorMapper.fromDio(error);
    }
  }

  Future<Todo> create(Todo todo) async {
    try {
      final response = await _api.dio
          .post<Map<String, dynamic>>('/todos', data: todo.toJson());
      return Todo.fromJson(response.data!);
    } on DioException catch (error) {
      throw error.error is AppException
          ? error.error! as AppException
          : await ErrorMapper.fromDio(error);
    }
  }

  Future<Todo> update(Todo todo) async {
    try {
      final response = await _api.dio
          .put<Map<String, dynamic>>('/todos/${todo.id}', data: todo.toJson());
      return Todo.fromJson(response.data!);
    } on DioException catch (error) {
      throw error.error is AppException
          ? error.error! as AppException
          : await ErrorMapper.fromDio(error);
    }
  }
}
