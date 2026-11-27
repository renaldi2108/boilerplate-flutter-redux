import 'package:boilerplate/domain/repository/user/user_repository.dart';
import 'package:boilerplate/domain/usecase/user/user_usecase.dart';
import 'package:boilerplate/main.dart';
import 'package:boilerplate/shared/core/redux/app_state.dart';
import 'package:boilerplate/shared/core/redux/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:redux/redux.dart';

import 'di.dart';

/// Pumps the real [MyApp] (router, theme, pages, reducers, middleware and use
/// cases) on top of [repository], and returns the store for assertions.
Future<Store<AppState>> pumpApp(WidgetTester tester, UserRepository repository) async {
  await setUpTestDependencies();
  final store = createStore(
    getUsers: GetUsersUseCase(repository),
    getUser: GetUserUseCase(repository),
  );
  await tester.pumpWidget(MyApp(store: store));
  return store;
}

/// Pumps [MyApp] again on an existing [store], e.g. to simulate re-entering a page.
Future<void> pumpAgain(WidgetTester tester, Store<AppState> store) async {
  await tester.pumpWidget(MyApp(store: store));
  await tester.pumpAndSettle();
}
