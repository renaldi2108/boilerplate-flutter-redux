import 'package:boilerplate/domain/usecase/user/user_usecase.dart';
import 'package:boilerplate/shared/core/di/di.dart';
import 'package:boilerplate/shared/core/redux/app_state.dart';
import 'package:boilerplate/shared/core/redux/store.dart';
import 'package:boilerplate/shared/core/routes/app_router.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_redux/flutter_redux.dart';
import 'package:go_router/go_router.dart';
import 'package:redux/redux.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  configureDependencies();

  runApp(MyApp(
    store: createStore(getUsers: getIt<GetUsersUseCase>(), getUser: getIt<GetUserUseCase>()),
  ));
}

class MyApp extends StatefulWidget {
  final Store<AppState> store;

  const MyApp({super.key, required this.store});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // Created once: a new router on every rebuild would reset navigation.
  late final GoRouter _router = createRouter(getIt<GlobalKey<NavigatorState>>());

  @override
  Widget build(BuildContext context) {
    return StoreProvider<AppState>(
      store: widget.store,
      child: MaterialApp.router(
        title: 'Flutter Redux Boilerplate',
        debugShowCheckedModeBanner: kDebugMode,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        routerConfig: _router,
      ),
    );
  }
}
