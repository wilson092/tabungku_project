import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/services/session_service.dart';
import '../../../core/errors/app_exception.dart';
import '../../../data/models/todo.dart';
import '../../../data/models/transaction.dart';
import '../../../data/repositories/todo_repository.dart';
import '../../../data/repositories/transaction_repository.dart';

class HomeController extends GetxController {
  HomeController(this._todos, this._transactions, this._session);
  final TodoRepository _todos;
  final TransactionRepository _transactions;
  final SessionService _session;
  final todoItems = <Todo>[].obs;
  final transactionItems = <MoneyTransaction>[].obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();
  String get balance => _money(income - expense);
  int get income => transactionItems
      .where((item) => item.isIncome)
      .fold(0, (sum, item) => sum + item.amount);
  String get formattedIncome => _money(income);
  int get expense => transactionItems
      .where((item) => !item.isIncome)
      .fold(0, (sum, item) => sum + item.amount);
  String get formattedExpense => _money(expense);
  int get pendingTodos => todoItems.where((item) => !item.completed).length;

  @override
  void onInit() {
    super.onInit();
    Future<void>.microtask(refreshData);
  }

  Future<void> refreshData() async {
    if (isLoading.value) {
      return;
    }
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final results = await Future.wait([_todos.list(), _transactions.list()]);
      todoItems.assignAll(results[0] as List<Todo>);
      transactionItems.assignAll(results[1] as List<MoneyTransaction>);
    } on AppException catch (error) {
      errorMessage.value = error.message;
    } catch (_) {
      errorMessage.value = 'Terjadi kesalahan yang tidak terduga.';
    } finally {
      isLoading.value = false;
    }
  }

  void openTodos() => Get.toNamed(Routes.todos)?.then((_) => refreshData());
  void openTransactions() =>
      Get.toNamed(Routes.transactions)?.then((_) => refreshData());
  Future<void> logout() async {
    try {
      await _session.clear();
    } finally {
      Get.offAllNamed(Routes.login);
    }
  }

  String _money(int amount) =>
      'Rp ${NumberFormat('#,###', 'id_ID').format(amount).replaceAll(',', '.')}';
  String formatMoney(int amount) => _money(amount);
}
