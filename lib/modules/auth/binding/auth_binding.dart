import 'package:get/get.dart';
import '../../../app/services/session_service.dart';
import '../../../data/repositories/auth_repository.dart';
import '../controllers/auth_controller.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() =>
      AuthController(Get.find<AuthRepository>(), Get.find<SessionService>()));
}
