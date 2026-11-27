import 'package:boilerplate/data/local/auth_local_source.dart';
import 'package:boilerplate/main.dart';
import 'package:boilerplate/presentation/user/widget/error_view.dart';
import 'package:boilerplate/shared/core/di/di.dart';
import 'package:boilerplate/shared/core/redux/store.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/helpers/fake_http_adapter.dart';
import '../test/helpers/fixtures.dart';

/// End-to-end flows on a real device/emulator.
///
/// Everything is real (the injectable graph, Dio + interceptors, secure
/// storage, Alice, go_router, store, middleware, reducers, widgets) except the
/// HTTP transport, which is swapped for an in-memory backend so the flows are
/// deterministic.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const latency = Duration(milliseconds: 300);
  late FakeHttpAdapter backend;

  Future<void> launchApp(WidgetTester tester) async {
    await getIt.reset();
    configureDependencies();
    getIt<Dio>().httpClientAdapter = backend;

    await tester.pumpWidget(MyApp(store: createStore(getUsers: getIt(), getUser: getIt())));
  }

  setUp(() {
    backend = FakeHttpAdapter({
      'GET /users': const FakeResponse(200, usersJson, delay: latency),
      'GET /users/1': FakeResponse(200, usersJson[0], delay: latency),
      'GET /users/2': FakeResponse(200, usersJson[1], delay: latency),
    });
  });

  testWidgets('browse users: list -> detail -> back', (tester) async {
    await launchApp(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Leanne Graham'), findsOneWidget);
    expect(find.text('Ervin Howell'), findsOneWidget);

    await tester.tap(find.text('Leanne Graham'));
    await tester.pumpAndSettle();
    expect(find.text('@Bret'), findsOneWidget);
    expect(find.text('hildegard.org'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Ervin Howell'), findsOneWidget);

    expect(backend.countOf('GET /users'), 1, reason: 'the list is kept in the store');
    expect(backend.countOf('GET /users/1'), 1);
  });

  testWidgets('server error shows message, Retry recovers', (tester) async {
    backend.routes['GET /users'] = const FakeResponse(500, {'message': 'boom'}, delay: latency);
    await launchApp(tester);
    await tester.pumpAndSettle();

    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text('Internal Server Error'), findsOneWidget);

    backend.routes['GET /users'] = const FakeResponse(200, usersJson, delay: latency);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.byType(ErrorView), findsNothing);
    expect(find.text('Leanne Graham'), findsOneWidget);
  });

  testWidgets('offline shows a connection error', (tester) async {
    backend.routes['GET /users'] = const FakeResponse.error(DioExceptionType.connectionError, delay: latency);
    await launchApp(tester);
    await tester.pumpAndSettle();

    expect(find.text('No Internet Connection'), findsOneWidget);
  });

  testWidgets('detail page shows error for unknown user', (tester) async {
    backend.routes['GET /users'] = const FakeResponse(200, [
      {'id': 99, 'name': 'Ghost', 'username': 'ghost', 'email': 'ghost@void.io'},
    ]);
    await launchApp(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ghost'));
    await tester.pumpAndSettle();

    expect(find.text('Not Found'), findsOneWidget);
  });

  testWidgets('pull to refresh fetches the latest data', (tester) async {
    await launchApp(tester);
    await tester.pumpAndSettle();

    backend.routes['GET /users'] = FakeResponse(200, [usersJson[1]], delay: latency);
    await tester.fling(find.text('Leanne Graham'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    expect(find.text('Leanne Graham'), findsNothing);
    expect(find.text('Ervin Howell'), findsOneWidget);
    expect(backend.countOf('GET /users'), 2);
  });

  testWidgets('stored token is sent as bearer header', (tester) async {
    await launchApp(tester);
    final auth = getIt<AuthLocalSource>();
    addTearDown(auth.clearToken);
    await auth.saveToken('integration-token');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ervin Howell'));
    await tester.pumpAndSettle();

    final detailRequest = backend.requests.lastWhere((r) => r.path == '/users/2');
    expect(detailRequest.headers['Authorization'], 'Bearer integration-token');
  });

  testWidgets('Alice inspector lists the captured requests', (tester) async {
    await launchApp(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('HTTP Inspector'));
    await tester.pumpAndSettle();

    expect(find.text('Alice'), findsOneWidget);
    expect(find.textContaining('/users'), findsWidgets);
  });
}
