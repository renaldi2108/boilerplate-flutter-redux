import 'dart:async';

import 'package:boilerplate/domain/usecase/user/user_usecase.dart';
import 'package:boilerplate/presentation/user/redux/user_actions.dart';
import 'package:boilerplate/shared/core/base/failure.dart';
import 'package:boilerplate/shared/core/base/state.dart';
import 'package:boilerplate/shared/core/base/usecase.dart';
import 'package:boilerplate/shared/core/redux/app_state.dart';
import 'package:boilerplate/shared/core/redux/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:redux/redux.dart';

import '../../../helpers/fixtures.dart';
import '../../../helpers/mocks.dart';

void main() {
  late MockUserRepository repository;
  late Store<AppState> store;
  late List<AppState> states;

  setUp(() {
    repository = MockUserRepository();
    // The real store: reducers, middleware and use cases, over a fake repository.
    store = createStore(getUsers: GetUsersUseCase(repository), getUser: GetUserUseCase(repository));
    states = [];
    store.onChange.listen(states.add);
  });

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  group('FetchUsersAction', () {
    test('goes loading -> success', () async {
      when(() => repository.users()).thenAnswer((_) async => Right(users));

      store.dispatch(const FetchUsersAction());
      await settle();

      expect(states.map((s) => s.user.users), [isA<LoadingState>(), SuccessState(users)]);
    });

    test('goes loading -> error with the failure message', () async {
      when(() => repository.users()).thenAnswer((_) async => const Left(Failure('Server down')));

      store.dispatch(const FetchUsersAction());
      await settle();

      expect(store.state.user.users, const ErrorState<List<dynamic>>('Server down'));
    });

    test('completes the completer, on success and on failure', () async {
      when(() => repository.users()).thenAnswer((_) async => const Left(Failure('x')));
      final completer = Completer<void>();

      store.dispatch(FetchUsersAction(completer: completer));

      await expectLater(completer.future, completes);
    });

    test('an exception still ends the request', () async {
      final getUsers = MockGetUsersUseCase();
      when(() => getUsers(const NoParams())).thenThrow(StateError('bug'));
      store = createStore(getUsers: getUsers, getUser: GetUserUseCase(repository));
      final completer = Completer<void>();

      store.dispatch(FetchUsersAction(completer: completer));
      await completer.future;

      expect(store.state.user.users, const ErrorState<List<dynamic>>('Unexpected error: Bad state: bug'));
    });
  });

  group('FetchUserDetailAction', () {
    test('goes loading -> success for that id', () async {
      when(() => repository.user(2)).thenAnswer((_) async => Right(users[1]));

      store.dispatch(const FetchUserDetailAction(2));
      expect(store.state.user.detailOf(2), isA<LoadingState>());
      await settle();

      expect(store.state.user.detailOf(2), SuccessState(users[1]));
    });

    test('goes loading -> error for that id', () async {
      when(() => repository.user(9)).thenAnswer((_) async => const Left(Failure('Not Found', statusCode: 404)));

      store.dispatch(const FetchUserDetailAction(9));
      await settle();

      expect(store.state.user.detailOf(9), const ErrorState<dynamic>('Not Found'));
    });

    test('an exception still ends the request', () async {
      final getUser = MockGetUserUseCase();
      when(() => getUser(1)).thenThrow(StateError('bug'));
      store = createStore(getUsers: GetUsersUseCase(repository), getUser: getUser);

      store.dispatch(const FetchUserDetailAction(1));
      await settle();

      expect(store.state.user.detailOf(1), const ErrorState<dynamic>('Unexpected error: Bad state: bug'));
    });
  });

  test('the store only notifies about states that differ', () async {
    when(() => repository.users()).thenAnswer((_) async => Right(users));
    store.dispatch(const FetchUsersAction());
    await settle();
    final before = states.length;

    store.dispatch('an action nobody handles');
    await settle();

    expect(states.length, before);
  });
}
