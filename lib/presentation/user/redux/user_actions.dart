import 'dart:async';

import 'package:boilerplate/domain/entity/user/user_entity.dart';

/// Every action of the user feature. Sealed, so reducers and middleware can
/// switch over them exhaustively.
sealed class UserAction {
  const UserAction();
}

/// Loads the user list.
///
/// With [refresh] the current list stays on screen while reloading, for
/// pull-to-refresh. [completer] completes when the request ends, whatever the
/// outcome, so a `RefreshIndicator` knows when to stop spinning.
final class FetchUsersAction extends UserAction {
  final bool refresh;
  final Completer<void>? completer;

  const FetchUsersAction({this.refresh = false, this.completer});
}

final class FetchUsersSucceededAction extends UserAction {
  final List<UserEntity> users;

  const FetchUsersSucceededAction(this.users);
}

final class FetchUsersFailedAction extends UserAction {
  final String message;

  const FetchUsersFailedAction(this.message);
}

/// Loads one user for the detail page.
final class FetchUserDetailAction extends UserAction {
  final int id;

  const FetchUserDetailAction(this.id);
}

final class FetchUserDetailSucceededAction extends UserAction {
  final UserEntity user;

  const FetchUserDetailSucceededAction(this.user);
}

final class FetchUserDetailFailedAction extends UserAction {
  final int id;
  final String message;

  const FetchUserDetailFailedAction(this.id, this.message);
}
