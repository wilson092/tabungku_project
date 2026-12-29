import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/errors/app_exception.dart';
import '../../../data/models/todo.dart';
import '../../../data/repositories/todo_repository.dart';

class TodoController extends GetxController {
  TodoController(this._repository);
  final TodoRepository _repository;
  final items = <Todo>[].obs;
  final isLoading = false.obs;
  final isSaving = false.obs;
  final errorMessage = RxnString();
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final dueDateController = TextEditingController();
  final isCompleted = false.obs;
  final formKey = GlobalKey<FormState>();
  Todo? editing;

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments;
    if (arg is Todo) {
      editing = arg;
      titleController.text = arg.title;
      descriptionController.text = arg.description;
      dueDateController.text =
          arg.dueDate == null ? '' : _dateString(arg.dueDate!);
      isCompleted.value = arg.completed;
    }
    if (Get.currentRoute == Routes.todos) load();
  }

  Future<void> load() async {
    if (isLoading.value) {
      return;
    }
    isLoading.value = true;
    errorMessage.value = null;
    try {
      items.assignAll(await _repository.list());
    } on AppException catch (error) {
      errorMessage.value = error.message;
    } catch (_) {
      errorMessage.value = 'Terjadi kesalahan yang tidak terduga.';
    } finally {
      isLoading.value = false;
    }
  }

  void openForm([Todo? todo]) =>
      Get.toNamed(Routes.todoForm, arguments: todo)?.then((_) => load());

  Future<void> save() async {
    if (isSaving.value || !(formKey.currentState?.validate() ?? false)) {
      return;
    }
    isSaving.value = true;
    try {
      final todo = Todo(
        id: editing?.id ?? 0,
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
        dueDate: dueDateController.text.isEmpty
            ? null
            : DateTime.tryParse(dueDateController.text),
        completed: isCompleted.value,
      );
      if (editing == null) {
        await _repository.create(todo);
      } else {
        await _repository.update(todo);
      }
      Get.back(result: true);
    } on AppException catch (error) {
      Get.snackbar('Tidak dapat menyimpan', error.message);
    } catch (_) {
      Get.snackbar(
          'Tidak dapat menyimpan', 'Terjadi kesalahan yang tidak terduga.');
    } finally {
      isSaving.value = false;
    }
  }

  static String _dateString(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    dueDateController.dispose();
    super.onClose();
  }
}
