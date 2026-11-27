import 'package:boilerplate/domain/entity/user/user_entity.dart';
import 'package:boilerplate/presentation/user/redux/user_actions.dart';
import 'package:boilerplate/shared/core/base/state.dart';
import 'package:boilerplate/shared/core/redux/app_state.dart';
import 'package:flutter/foundation.dart';
import 'package:redux/redux.dart';

/// What the detail page of user [id] needs from the store. Equality covers
/// the data only, as in `UserListViewModel`.
@immutable
class UserDetailViewModel {
  final BaseState<UserEntity> user;
  final VoidCallback retry;

  const UserDetailViewModel({required this.user, required this.retry});

  factory UserDetailViewModel.fromStore(Store<AppState> store, int id) => UserDetailViewModel(
        user: store.state.user.detailOf(id),
        retry: () => store.dispatch(FetchUserDetailAction(id)),
      );

  /// The name for the app bar, once loaded.
  String? get title => switch (user) {
        SuccessState(:final data) => data.name,
        _ => null,
      };

  @override
  bool operator ==(Object other) => other is UserDetailViewModel && other.user == user;

  @override
  int get hashCode => user.hashCode;
}
