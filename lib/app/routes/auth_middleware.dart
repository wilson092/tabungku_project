import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import '../services/session_service.dart';
import 'app_routes.dart';

class AuthMiddleware extends GetMiddleware {
  @override
  int? get priority => -1;

  @override
  RouteSettings? redirect(String? route) {
    final session = Get.find<SessionService>();
    if (session.isAuthenticated) {
      return null;
    }
    return const RouteSettings(name: Routes.login);
  }
}
