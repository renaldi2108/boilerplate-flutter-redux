import 'package:boilerplate/presentation/user/redux/user_state.dart';
import 'package:flutter/foundation.dart';

/// The whole app state: one slice per feature.
@immutable
class AppState {
  final UserState user;

  const AppState({this.user = const UserState()});

  AppState copyWith({UserState? user}) => AppState(user: user ?? this.user);

  @override
  bool operator ==(Object other) => other is AppState && other.user == user;

  @override
  int get hashCode => user.hashCode;
}
