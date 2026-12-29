import 'package:get/get.dart';
import '../../app/routes/app_routes.dart';
import '../../data/models/user.dart';
import '../../data/repositories/auth_repository.dart';

class SessionService extends GetxService {
  SessionService(this._authRepository);

  final AuthRepository _authRepository;
  final user = Rxn<AppUser>();
  bool _expiring = false;
  bool _expirationNoticeShown = false;

  bool get isAuthenticated => user.value != null;

  void setUser(AppUser value) => user.value = value;

  Future<void> clear() async {
    user.value = null;
    await _authRepository.logout();
  }

  void resetForLogin() => user.value = null;

  Future<void> expireSession() async {
    if (_expiring) return;
    _expiring = true;
    try {
      user.value = null;
      await _authRepository.logout();
      if (Get.currentRoute != Routes.login) {
        Get.offAllNamed(Routes.login);
        if (!_expirationNoticeShown) {
          _expirationNoticeShown = true;
          Get.snackbar('Sesi berakhir', 'Sesi berakhir, silakan login lagi.');
        }
      }
    } finally {
      _expiring = false;
    }
  }
}
