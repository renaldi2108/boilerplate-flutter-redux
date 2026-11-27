import 'dart:async';

import 'package:boilerplate/domain/entity/user/user_entity.dart';
import 'package:boilerplate/presentation/user/redux/user_actions.dart';
import 'package:boilerplate/shared/core/base/state.dart';
import 'package:boilerplate/shared/core/redux/app_state.dart';
import 'package:flutter/foundation.dart';
import 'package:redux/redux.dart';

/// What the user list page needs from the store.
///
/// Equality covers the data only: the callbacks are new closures on every
/// conversion, and comparing them would rebuild the page on every action.
@immutable
class UserListViewModel {
  final BaseState<List<UserEntity>> users;
  final VoidCallback retry;
  final Future<void> Function() refresh;

  const UserListViewModel({required this.users, required this.retry, required this.refresh});

  factory UserListViewModel.fromStore(Store<AppState> store) => UserListViewModel(
        users: store.state.user.users,
        retry: () => store.dispatch(const FetchUsersAction()),
        refresh: () {
          final completer = Completer<void>();
          store.dispatch(FetchUsersAction(refresh: true, completer: completer));
          return completer.future;
        },
      );

  @override
  bool operator ==(Object other) => other is UserListViewModel && other.users == users;

  @override
  int get hashCode => users.hashCode;
}
