import 'package:boilerplate/main.dart' as app;
import 'package:boilerplate/presentation/user/page/user_detail_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers.dart';

/// Smoke test against the real API (https://jsonplaceholder.typicode.com).
/// Needs internet on the device; run `app_flow_test.dart` for offline,
/// deterministic coverage of the same flows.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('real app loads users from the live API and opens a detail', (tester) async {
    app.main();

    await pumpUntilFound(tester, find.text('Leanne Graham'));
    expect(find.text('Clementina DuBuque'), findsOneWidget);

    await tester.tap(find.text('Leanne Graham'));
    await pumpUntilFound(tester, find.text('@Bret'));
    // The list page stays mounted underneath, so look inside the detail page.
    expect(
      find.descendant(of: find.byType(UserDetailPage), matching: find.text('Sincere@april.biz')),
      findsOneWidget,
    );
  });
}
