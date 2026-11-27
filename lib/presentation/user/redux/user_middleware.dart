import 'package:boilerplate/domain/usecase/user/user_usecase.dart';
import 'package:boilerplate/presentation/user/redux/user_actions.dart';
import 'package:boilerplate/shared/core/base/usecase.dart';
import 'package:boilerplate/shared/core/redux/app_state.dart';
import 'package:redux/redux.dart';

/// Side effects of the user feature: turns request actions into use case
/// calls and their outcome into succeeded / failed actions.
List<Middleware<AppState>> createUserMiddleware({
  required GetUsersUseCase getUsers,
  required GetUserUseCase getUser,
}) =>
    [
      TypedMiddleware<AppState, FetchUsersAction>((store, action, next) async {
        next(action); // the reducer shows loading first
        store.dispatch(await _guard(
          () async => (await getUsers(const NoParams())).match(
            (failure) => FetchUsersFailedAction(failure.message),
            FetchUsersSucceededAction.new,
          ),
          FetchUsersFailedAction.new,
        ));
        action.completer?.complete();
      }).call,
      TypedMiddleware<AppState, FetchUserDetailAction>((store, action, next) async {
        next(action);
        store.dispatch(await _guard(
          () async => (await getUser(action.id)).match(
            (failure) => FetchUserDetailFailedAction(action.id, failure.message),
            FetchUserDetailSucceededAction.new,
          ),
          (message) => FetchUserDetailFailedAction(action.id, message),
        ));
      }).call,
    ];

/// Use cases report expected errors as `Left`. Anything thrown is a bug, but
/// it must still end the request, or the screen would spin forever.
Future<UserAction> _guard(
  Future<UserAction> Function() request,
  UserAction Function(String message) onError,
) async {
  try {
    return await request();
  } catch (e) {
    return onError('Unexpected error: $e');
  }
}
