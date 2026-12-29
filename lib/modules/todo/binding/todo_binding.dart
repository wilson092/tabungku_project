import 'package:get/get.dart';
import '../../../data/repositories/todo_repository.dart';
import '../controllers/todo_controller.dart';

class TodoBinding extends Bindings {
  @override
  void dependencies() =>
      Get.lazyPut(() => TodoController(Get.find<TodoRepository>()));
}
