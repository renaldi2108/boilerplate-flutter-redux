import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs before every test file.
///
/// `flutter_test` reports Android as the platform, so Alice starts its shake
/// detector (sensors_plus). There is no native side in unit tests, so the
/// sensor channels are stubbed to do nothing.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  // An EventChannel subscribes through `listen`/`cancel` method calls on a
  // MethodChannel with the same name, so both are answered with a no-op.
  for (final name in ['method', 'accelerometer']) {
    messenger.setMockMethodCallHandler(
      MethodChannel('dev.fluttercommunity.plus/sensors/$name'),
      (_) async => null,
    );
  }

  await testMain();
}
