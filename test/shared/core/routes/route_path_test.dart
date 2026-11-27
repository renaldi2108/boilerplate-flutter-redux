import 'package:boilerplate/shared/core/routes/app_router.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('route paths', () {
    expect(RoutePath.users, '/users');
    expect(RoutePath.userDetail, '/users/:id');
    expect(RoutePath.userDetailOf(7), '/users/7');
  });
}
