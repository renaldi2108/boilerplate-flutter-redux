import 'package:boilerplate/presentation/user/redux/user_actions.dart';
import 'package:boilerplate/presentation/user/redux/user_reducer.dart';
import 'package:boilerplate/presentation/user/redux/user_state.dart';
import 'package:boilerplate/shared/core/base/state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fixtures.dart';

void main() {
  const initial = UserState();
  final loaded = UserState(users: SuccessState(users));

  group('list', () {
    test('fetching shows loading', () {
      expect(userReducer(initial, const FetchUsersAction()).users, const LoadingState<List<dynamic>>());
    });

    test('a refresh keeps the loaded list on screen', () {
      expect(userReducer(loaded, const FetchUsersAction(refresh: true)), same(loaded));
    });

    test('a refresh with nothing loaded yet shows loading', () {
      final errored = initial.copyWith(users: const ErrorState('x'));
      expect(userReducer(errored, const FetchUsersAction(refresh: true)).users, isA<LoadingState>());
    });

    test('success stores the users, failure the message', () {
      expect(userReducer(initial, FetchUsersSucceededAction(users)).users, SuccessState(users));
      expect(userReducer(loaded, const FetchUsersFailedAction('Offline')).users, const ErrorState<List<dynamic>>('Offline'));
    });
  });

  group('detail', () {
    test('tracks each user id on its own', () {
      var state = userReducer(initial, const FetchUserDetailAction(1));
      state = userReducer(state, const FetchUserDetailAction(2));
      state = userReducer(state, FetchUserDetailSucceededAction(users.first));
      state = userReducer(state, const FetchUserDetailFailedAction(2, 'Not Found'));

      expect(state.detailOf(1), SuccessState(users.first));
      expect(state.detailOf(2), const ErrorState<dynamic>('Not Found'));
      expect(state.detailOf(3), isA<InitialState>());
      expect(state.users, isA<InitialState>(), reason: 'the list is untouched');
    });

    test('fetching a detail shows loading for that id only', () {
      final state = userReducer(initial, const FetchUserDetailAction(1));
      expect(state.detailOf(1), isA<LoadingState>());
    });
  });

  test('actions from other features leave the state untouched', () {
    expect(userReducer(loaded, 'some other action'), same(loaded));
  });
}
