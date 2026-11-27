import 'package:boilerplate/domain/usecase/user/user_usecase.dart';
import 'package:boilerplate/presentation/user/redux/user_middleware.dart';
import 'package:boilerplate/presentation/user/redux/user_reducer.dart';
import 'package:boilerplate/shared/core/redux/app_state.dart';
import 'package:redux/redux.dart';

/// Combines the feature reducers. Add a line per feature slice.
AppState appReducer(AppState state, dynamic action) => AppState(
      user: userReducer(state.user, action),
    );

/// Builds the store. Dependencies are passed in rather than read from get_it,
/// so tests can hand over fakes without touching the service locator.
Store<AppState> createStore({
  required GetUsersUseCase getUsers,
  required GetUserUseCase getUser,
  AppState initialState = const AppState(),
}) =>
    Store<AppState>(
      appReducer,
      initialState: initialState,
      middleware: [
        ...createUserMiddleware(getUsers: getUsers, getUser: getUser),
      ],
      // Listeners are only told about states that actually differ.
      distinct: true,
    );
