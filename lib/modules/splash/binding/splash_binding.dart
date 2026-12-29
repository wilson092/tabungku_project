import 'package:get/get.dart';
import '../../../app/services/session_service.dart';
import '../../../core/storage/token_storage.dart';
import '../../../data/repositories/auth_repository.dart';
import '../controllers/splash_controller.dart';

class SplashBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SplashController>(
      () => SplashController(
        Get.find<TokenStorage>(),
        Get.find<AuthRepository>(),
        Get.find<SessionService>(),
      ),
      fenix: true,
    );
  }
}
