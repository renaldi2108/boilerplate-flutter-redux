import 'package:boilerplate/domain/usecase/user/user_usecase.dart';
import 'package:boilerplate/presentation/user/page/user_detail_page.dart';
import 'package:boilerplate/shared/core/base/failure.dart';
import 'package:boilerplate/shared/core/redux/store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_redux/flutter_redux.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fixtures.dart';
import '../../../helpers/mocks.dart';

void main() {
  late MockUserRepository repository;

  setUp(() => repository = MockUserRepository());

  Future<void> pump(WidgetTester tester, int id) => tester.pumpWidget(StoreProvider(
        store: createStore(getUsers: GetUsersUseCase(repository), getUser: GetUserUseCase(repository)),
        child: MaterialApp(home: UserDetailPage(id: id)),
      ));

  testWidgets('shows placeholder title while loading, then all fields', (tester) async {
    when(() => repository.user(1)).thenAnswer((_) async => Right(users[0]));

    await pump(tester, 1);
    expect(find.text('User'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Leanne Graham'), findsNWidgets(2)); // app bar + tile
    expect(find.text('@Bret'), findsOneWidget);
    expect(find.text('1-770-736-8031 x56442'), findsOneWidget);
    expect(find.text('hildegard.org'), findsOneWidget);
  });

  testWidgets('hides phone and website when absent', (tester) async {
    when(() => repository.user(2)).thenAnswer((_) async => Right(users[1]));

    await pump(tester, 2);
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.phone), findsNothing);
    expect(find.byIcon(Icons.language), findsNothing);
  });

  testWidgets('shows error and recovers after Retry', (tester) async {
    when(() => repository.user(1)).thenAnswer((_) async => const Left(Failure('Not Found', statusCode: 404)));
    await pump(tester, 1);
    await tester.pumpAndSettle();

    expect(find.text('Not Found'), findsOneWidget);

    when(() => repository.user(1)).thenAnswer((_) async => Right(users[0]));
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('@Bret'), findsOneWidget);
  });
}
