import 'package:boilerplate/presentation/user/redux/user_state.dart';
import 'package:boilerplate/shared/core/base/state.dart';
import 'package:boilerplate/shared/core/redux/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fixtures.dart';

void main() {
  // ignore_for_file: prefer_const_constructors

  test('UserState compares by value, maps included', () {
    final a = UserState(users: SuccessState(users), details: {1: SuccessState(users.first)});
    final b = UserState(users: SuccessState(users), details: {1: SuccessState(users.first)});

    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(b.copyWith(details: {})));
    expect(a, isNot(b.copyWith(users: LoadingState())));
  });

  test('copyWith keeps what it is not given', () {
    final a = UserState(users: LoadingState(), details: {1: LoadingState()});
    expect(a.copyWith(), a);
  });

  test('AppState compares by value', () {
    expect(AppState(), AppState());
    expect(AppState().hashCode, AppState().hashCode);
    expect(AppState().copyWith(), AppState());
    expect(AppState(), isNot(AppState(user: UserState(users: LoadingState()))));
  });
}
