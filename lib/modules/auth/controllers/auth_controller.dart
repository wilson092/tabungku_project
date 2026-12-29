import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/services/session_service.dart';
import '../../../core/errors/app_exception.dart';
import '../../../data/repositories/auth_repository.dart';

class AuthController extends GetxController {
  AuthController(this._repository, this._session);
  final AuthRepository _repository;
  final SessionService _session;
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final isLoading = false.obs;
  final errorMessage = RxnString();

  Future<void> login() async {
    if (isLoading.value) return;
    isLoading.value = true;
    errorMessage.value = null;
    _session.resetForLogin();
    try {
      final user = await _repository.login(
          usernameController.text.trim(), passwordController.text);
      _session.setUser(user);
      Get.offAllNamed(Routes.home);
    } on AppException catch (error) {
      errorMessage.value = error.message;
    } catch (_) {
      errorMessage.value = 'Terjadi kesalahan yang tidak terduga.';
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    usernameController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
