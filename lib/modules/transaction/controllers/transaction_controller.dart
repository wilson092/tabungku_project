import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/errors/app_exception.dart';
import '../../../data/models/transaction.dart';
import '../../../data/repositories/transaction_repository.dart';

class TransactionController extends GetxController {
  TransactionController(this._repository);
  final TransactionRepository _repository;
  final items = <MoneyTransaction>[].obs;
  final isLoading = false.obs;
  final isSaving = false.obs;
  final errorMessage = RxnString();
  final titleController = TextEditingController();
  final amountController = TextEditingController();
  final categoryController = TextEditingController();
  final dateController = TextEditingController();
  final type = 'pengeluaran'.obs;
  final formKey = GlobalKey<FormState>();
  MoneyTransaction? editing;

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments;
    if (arg is MoneyTransaction) {
      editing = arg;
      titleController.text = arg.title;
      amountController.text = arg.amount.toString();
      categoryController.text = arg.category;
      dateController.text = _dateString(arg.date);
      type.value = arg.type;
    }
    if (Get.currentRoute == Routes.transactions) load();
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

  void openForm([MoneyTransaction? transaction]) =>
      Get.toNamed(Routes.transactionForm, arguments: transaction)
          ?.then((_) => load());

  Future<void> save() async {
    if (isSaving.value || !(formKey.currentState?.validate() ?? false)) {
      return;
    }
    isSaving.value = true;
    try {
      final transaction = MoneyTransaction(
        id: editing?.id ?? 0,
        title: titleController.text.trim(),
        amount: int.parse(amountController.text.trim()),
        type: type.value,
        category: categoryController.text.trim(),
        date: DateTime.parse(dateController.text),
      );
      if (editing == null) {
        await _repository.create(transaction);
      } else {
        await _repository.update(transaction);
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
    amountController.dispose();
    categoryController.dispose();
    dateController.dispose();
    super.onClose();
  }
}
