import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabungku_project/core/storage/token_storage.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  final values = <String, String>{};

  setUp(() {
    values.clear();
    binding.defaultBinaryMessenger.setMockMethodCallHandler(channel,
        (call) async {
      switch (call.method) {
        case 'write':
          final options = call.arguments as Map<Object?, Object?>;
          values[options['key'] as String] = options['value'] as String;
          return null;
        case 'read':
          return values[
              (call.arguments as Map<Object?, Object?>)['key'] as String];
        case 'delete':
          values.remove(
              (call.arguments as Map<Object?, Object?>)['key'] as String);
          return null;
        default:
          return null;
      }
    });
  });

  tearDown(() =>
      binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));

  test('menyimpan, membaca, dan menghapus token melalui secure storage',
      () async {
    final storage = TokenStorage(const FlutterSecureStorage());
    await storage.write('token-uji');
    expect(await storage.read(), 'token-uji');
    await storage.clear();
    expect(await storage.read(), isNull);
  });
}
