import 'package:boilerplate/presentation/user/page/user_detail_page.dart';
import 'package:boilerplate/presentation/user/page/user_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

part 'route_path.dart';

GoRouter createRouter(GlobalKey<NavigatorState> navigatorKey) => GoRouter(
      navigatorKey: navigatorKey,
      initialLocation: RoutePath.users,
      routes: [
        GoRoute(
          path: RoutePath.users,
          builder: (context, state) => const UserPage(),
          routes: [
            GoRoute(
              path: ':id',
              builder: (context, state) => UserDetailPage(
                id: int.parse(state.pathParameters['id']!),
              ),
            ),
          ],
        ),
      ],
    );
