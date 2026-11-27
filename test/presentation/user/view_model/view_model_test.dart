import 'package:boilerplate/domain/usecase/user/user_usecase.dart';
import 'package:boilerplate/presentation/user/redux/user_actions.dart';
import 'package:boilerplate/presentation/user/redux/user_middleware.dart';
import 'package:boilerplate/presentation/user/view_model/user_detail_view_model.dart';
import 'package:boilerplate/presentation/user/view_model/user_list_view_model.dart';
import 'package:boilerplate/shared/core/base/state.dart';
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
  late List<dynamic> dispatched;

  setUp(() {
    repository = MockUserRepository();
    when(() => repository.users()).thenAnswer((_) async => Right(users));
    when(() => repository.user(any())).thenAnswer((_) async => Right(users.first));
    dispatched = [];
    store = Store<AppState>(
      appReducer,
      initialState: const AppState(),
      middleware: [
        (store, action, next) {
          dispatched.add(action);
          next(action);
        },
        ...createUserMiddleware(getUsers: GetUsersUseCase(repository), getUser: GetUserUseCase(repository)),
      ],
    );
  });

  group('UserListViewModel', () {
    test('equality ignores callbacks, so unchanged data does not rebuild', () {
      final a = UserListViewModel.fromStore(store);
      final b = UserListViewModel.fromStore(store);

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(UserListViewModel(users: const LoadingState(), retry: a.retry, refresh: a.refresh)));
    });

    test('retry fetches; refresh fetches in place and completes', () async {
      final vm = UserListViewModel.fromStore(store);

      vm.retry();
      expect(dispatched.last, isA<FetchUsersAction>().having((a) => a.refresh, 'refresh', isFalse));

      await vm.refresh();
      expect(dispatched.whereType<FetchUsersAction>().last.refresh, isTrue);
    });
  });

  group('UserDetailViewModel', () {
    test('equality ignores callbacks', () {
      final a = UserDetailViewModel.fromStore(store, 1);
      final b = UserDetailViewModel.fromStore(store, 1);

      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('title is the name once loaded', () async {
      expect(UserDetailViewModel.fromStore(store, 1).title, isNull);

      store.dispatch(FetchUserDetailSucceededAction(users.first));

      expect(UserDetailViewModel.fromStore(store, 1).title, 'Leanne Graham');
      expect(UserDetailViewModel.fromStore(store, 1).user, SuccessState(users.first));
    });

    test('retry fetches the same id', () {
      UserDetailViewModel.fromStore(store, 7).retry();

      expect(dispatched.last, isA<FetchUserDetailAction>().having((a) => a.id, 'id', 7));
    });
  });
}
