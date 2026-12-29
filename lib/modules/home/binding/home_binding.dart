import 'package:get/get.dart';
import '../controllers/home_controller.dart';
import '../../../app/services/session_service.dart';
import '../../../data/repositories/todo_repository.dart';
import '../../../data/repositories/transaction_repository.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => HomeController(
      Get.find<TodoRepository>(),
      Get.find<TransactionRepository>(),
      Get.find<SessionService>()));
}
