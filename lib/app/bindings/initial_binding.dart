import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../services/session_service.dart';
import '../../core/network/api_client.dart';
import '../../core/storage/token_storage.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/todo_repository.dart';
import '../../data/repositories/transaction_repository.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(TokenStorage(const FlutterSecureStorage()), permanent: true);
    Get.put(
        ApiClient(Get.find<TokenStorage>(), () async {
          if (Get.isRegistered<SessionService>()) {
            await Get.find<SessionService>().expireSession();
          }
        }),
        permanent: true);
    Get.put(AuthRepository(Get.find<ApiClient>(), Get.find<TokenStorage>()),
        permanent: true);
    Get.put(SessionService(Get.find<AuthRepository>()), permanent: true);
    Get.put(TodoRepository(Get.find<ApiClient>()), permanent: true);
    Get.put(TransactionRepository(Get.find<ApiClient>()), permanent: true);
  }
}
