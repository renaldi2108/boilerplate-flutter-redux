part of 'app_router.dart';

class RoutePath {
  static const String users = '/users';
  static const String userDetail = '/users/:id';

  static String userDetailOf(int id) => '/users/$id';
}
