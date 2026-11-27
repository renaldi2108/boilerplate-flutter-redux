import 'package:boilerplate/shared/core/di/di.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// A fresh service locator per test, on in-memory secure storage.
Future<void> setUpTestDependencies() async {
  await getIt.reset();
  FlutterSecureStorage.setMockInitialValues({});
  configureDependencies();
}
