import 'package:boilerplate/shared/core/alice/app_alice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('uses the app navigator key', () {
    final key = GlobalKey<NavigatorState>();
    expect(AppAlice(key).alice.getNavigatorKey(), same(key));
  });

  testWidgets('showInspector opens the Alice screen', (tester) async {
    final key = GlobalKey<NavigatorState>();
    final appAlice = AppAlice(key);
    await tester.pumpWidget(MaterialApp(navigatorKey: key, home: const SizedBox()));

    appAlice.showInspector();
    await tester.pumpAndSettle();

    expect(find.text('Alice'), findsOneWidget);
  });
}
