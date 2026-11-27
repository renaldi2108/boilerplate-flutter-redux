import 'package:boilerplate/presentation/user/redux/user_actions.dart';
import 'package:boilerplate/presentation/user/widget/error_view.dart';
import 'package:boilerplate/shared/core/base/failure.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fixtures.dart';
import '../../../helpers/mocks.dart';
import '../../../helpers/pump_app.dart';

void main() {
  late MockUserRepository repository;

  setUp(() => repository = MockUserRepository());

  testWidgets('shows loading then the list of users', (tester) async {
    when(() => repository.users()).thenAnswer((_) async => Right(users));

    await pumpApp(tester, repository);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Leanne Graham'), findsOneWidget);
    expect(find.text('Shanna@melissa.tv'), findsOneWidget);
  });

  testWidgets('opens detail page and comes back without refetching', (tester) async {
    when(() => repository.users()).thenAnswer((_) async => Right(users));
    when(() => repository.user(2)).thenAnswer((_) async => Right(users[1]));
    await pumpApp(tester, repository);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ervin Howell'));
    await tester.pumpAndSettle();
    expect(find.text('@Antonette'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Leanne Graham'), findsOneWidget);
    verify(() => repository.users()).called(1);
  });

  testWidgets('a list already in the store is not fetched again', (tester) async {
    when(() => repository.users()).thenAnswer((_) async => Right(users));
    final store = await pumpApp(tester, repository);
    await tester.pumpAndSettle();

    // Rebuild the page from scratch on the same store.
    await tester.pumpWidget(const SizedBox());
    store.dispatch(FetchUsersSucceededAction(users));
    await pumpAgain(tester, store);

    verify(() => repository.users()).called(1);
  });

  testWidgets('shows error and recovers after Retry', (tester) async {
    when(() => repository.users()).thenAnswer((_) async => const Left(Failure('Internal Server Error')));
    await pumpApp(tester, repository);
    await tester.pumpAndSettle();

    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text('Internal Server Error'), findsOneWidget);

    when(() => repository.users()).thenAnswer((_) async => Right(users));
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.byType(ErrorView), findsNothing);
    expect(find.text('Leanne Graham'), findsOneWidget);
  });

  testWidgets('pull to refresh reloads while keeping the list on screen', (tester) async {
    when(() => repository.users()).thenAnswer((_) async => Right(users));
    await pumpApp(tester, repository);
    await tester.pumpAndSettle();

    when(() => repository.users()).thenAnswer((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      return Right([users.first]);
    });
    await tester.fling(find.text('Leanne Graham'), const Offset(0, 400), 1000);
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(CircularProgressIndicator), findsNothing, reason: 'no full-screen spinner on refresh');

    await tester.pumpAndSettle();
    expect(find.text('Leanne Graham'), findsOneWidget);
    expect(find.text('Ervin Howell'), findsNothing);
  });

  testWidgets('bug icon opens the Alice HTTP inspector', (tester) async {
    when(() => repository.users()).thenAnswer((_) async => Right(users));
    await pumpApp(tester, repository);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('HTTP Inspector'));
    await tester.pumpAndSettle();

    expect(find.text('Alice'), findsOneWidget);
  });
}
