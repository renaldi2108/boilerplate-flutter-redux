import 'package:boilerplate/main.dart' as app;
import 'package:boilerplate/presentation/user/page/user_page.dart';
import 'package:boilerplate/shared/core/di/di.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('main() boots the app on the real dependency graph', (tester) async {
    await getIt.reset();
    FlutterSecureStorage.setMockInitialValues({});

    app.main();
    await tester.pump();

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(UserPage), findsOneWidget);

    // Let the real (mocked-out by flutter_test) HTTP call fail, then let Dio's
    // timeout timers expire so no timer outlives the test.
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpWidget(const SizedBox());
  });
}
