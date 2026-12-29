import 'package:get/get.dart';
import '../../../data/repositories/transaction_repository.dart';
import '../controllers/transaction_controller.dart';

class TransactionBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(
      () => TransactionController(Get.find<TransactionRepository>()));
}
