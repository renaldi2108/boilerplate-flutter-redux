import 'package:boilerplate/domain/entity/user/user_entity.dart';
import 'package:boilerplate/shared/core/base/state.dart';
import 'package:flutter/foundation.dart';

@immutable
class UserState {
  final BaseState<List<UserEntity>> users;

  /// One entry per opened detail page, keyed by user id, so two detail pages
  /// on the stack never overwrite each other.
  final Map<int, BaseState<UserEntity>> details;

  const UserState({
    this.users = const InitialState(),
    this.details = const {},
  });

  BaseState<UserEntity> detailOf(int id) => details[id] ?? const InitialState();

  UserState copyWith({
    BaseState<List<UserEntity>>? users,
    Map<int, BaseState<UserEntity>>? details,
  }) =>
      UserState(
        users: users ?? this.users,
        details: details ?? this.details,
      );

  @override
  bool operator ==(Object other) =>
      other is UserState && other.users == users && mapEquals(other.details, details);

  @override
  int get hashCode => Object.hash(users, Object.hashAllUnordered(details.entries.map((e) => Object.hash(e.key, e.value))));
}
