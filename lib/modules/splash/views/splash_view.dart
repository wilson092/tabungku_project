import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_theme.dart';
import '../controllers/splash_controller.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.pagePadding),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            width: 92,
                            height: 92,
                            decoration: BoxDecoration(
                              color: AppTheme.primary.withOpacity(.1),
                              borderRadius: BorderRadius.circular(28),
                            ),
                            child: const Icon(
                              Icons.savings_rounded,
                              size: 52,
                              color: AppTheme.primary,
                            ),
                          ),
                          const SizedBox(height: 22),
                          Text(
                            'TabungKu',
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.text,
                                ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Atur keuangan dan rencana harianmu.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 32),
                          Obx(() {
                            if (controller.isChecking.value) {
                              return const CircularProgressIndicator();
                            }
                            final message = controller.error.value;
                            if (message == null) {
                              return const SizedBox.shrink();
                            }
                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(message, textAlign: TextAlign.center),
                                const SizedBox(height: 10),
                                FilledButton(
                                  onPressed: controller.checkSession,
                                  child: const Text('Coba lagi'),
                                ),
                                TextButton(
                                  onPressed: controller.openLogin,
                                  child: const Text('Ke halaman masuk'),
                                ),
                              ],
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
