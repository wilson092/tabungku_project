import 'package:get/get.dart';

import '../../modules/auth/binding/auth_binding.dart';
import '../../modules/auth/views/login_view.dart';
import '../../modules/home/binding/home_binding.dart';
import '../../modules/home/views/home_view.dart';
import '../../modules/splash/binding/splash_binding.dart';
import '../../modules/splash/views/splash_view.dart';
import '../../modules/todo/binding/todo_binding.dart';
import '../../modules/todo/views/todo_form_view.dart';
import '../../modules/todo/views/todo_list_view.dart';
import '../../modules/transaction/binding/transaction_binding.dart';
import '../../modules/transaction/views/transaction_form_view.dart';
import '../../modules/transaction/views/transaction_list_view.dart';
import 'app_routes.dart';
import 'auth_middleware.dart';

abstract final class AppPages {
  static final pages = <GetPage<dynamic>>[
    GetPage(
        name: Routes.splash,
        page: () => const SplashView(),
        binding: SplashBinding()),
    GetPage(
        name: Routes.login,
        page: () => const LoginView(),
        binding: AuthBinding()),
    GetPage(
        name: Routes.home,
        page: () => const HomeView(),
        binding: HomeBinding(),
        middlewares: [AuthMiddleware()]),
    GetPage(
        name: Routes.todos,
        page: () => const TodoListView(),
        binding: TodoBinding(),
        middlewares: [AuthMiddleware()]),
    GetPage(
        name: Routes.todoForm,
        page: () => const TodoFormView(),
        binding: TodoBinding(),
        middlewares: [AuthMiddleware()]),
    GetPage(
        name: Routes.transactions,
        page: () => const TransactionListView(),
        binding: TransactionBinding(),
        middlewares: [AuthMiddleware()]),
    GetPage(
        name: Routes.transactionForm,
        page: () => const TransactionFormView(),
        binding: TransactionBinding(),
        middlewares: [AuthMiddleware()]),
  ];
}
