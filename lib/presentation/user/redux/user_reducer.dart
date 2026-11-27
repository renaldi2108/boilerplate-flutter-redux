import 'package:boilerplate/domain/entity/user/user_entity.dart';
import 'package:boilerplate/presentation/user/redux/user_actions.dart';
import 'package:boilerplate/presentation/user/redux/user_state.dart';
import 'package:boilerplate/shared/core/base/state.dart';

/// Pure: no I/O, no dispatching. Side effects live in the middleware.
UserState userReducer(UserState state, dynamic action) {
  if (action is! UserAction) return state;

  return switch (action) {
    // A refresh keeps the list on screen; anything else shows a spinner.
    FetchUsersAction(refresh: true) when state.users is SuccessState => state,
    FetchUsersAction() => state.copyWith(users: const LoadingState()),
    FetchUsersSucceededAction(:final users) => state.copyWith(users: SuccessState(users)),
    FetchUsersFailedAction(:final message) => state.copyWith(users: ErrorState(message)),
    FetchUserDetailAction(:final id) => _withDetail(state, id, const LoadingState()),
    FetchUserDetailSucceededAction(:final user) => _withDetail(state, user.id, SuccessState(user)),
    FetchUserDetailFailedAction(:final id, :final message) => _withDetail(state, id, ErrorState(message)),
  };
}

UserState _withDetail(UserState state, int id, BaseState<UserEntity> detail) =>
    state.copyWith(details: {...state.details, id: detail});
