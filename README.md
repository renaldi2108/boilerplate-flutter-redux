# Flutter Boilerplate with Redux and DDD

A streamlined Flutter boilerplate implementing **Domain-Driven Design (DDD)** and **Redux** state management. Designed for scalable, testable, and modular applications.

Sibling projects with the same architecture:
- [boilerplate-flutter-bloc](https://github.com/renaldi2108/boilerplate-flutter-bloc)
- [boilerplate-flutter-getx](https://github.com/renaldi2108/boilerplate-flutter-getx)
- [boilerplate-flutter-riverpod](https://github.com/renaldi2108/boilerplate-flutter-riverpod)

## ✨ Features

- **DDD Architecture**: Organized layers for domain, data, and presentation.
- **Redux**: A single immutable store with `redux` + `flutter_redux`. Reducers are pure; side effects live in middleware.
- **Dependency Injection**: `injectable` + `get_it`, as in the BLoC and GetX boilerplates.
- **Routing**: Declarative navigation with `go_router` (path parameters + nested routes).
- **Networking**: HTTP requests with `dio` and `pretty_dio_logger`, plus a bearer-token interceptor backed by `flutter_secure_storage`.
- **Debugging**: HTTP inspector with `alice` (shake the device or tap the 🐞 icon, debug builds only).
- **Functional Error Handling**: `fpdart` `Either<Failure, T>` from data source to use case.
- **JSON Models**: Generated with `json_serializable`.
- **Testing**: 100% line coverage (generated code excluded) with unit, reducer, middleware, view model and widget tests, plus integration tests on a real device.

## 📂 Project Structure

```
lib/
├── data/                  # Data layer
│   ├── local/             # Local data sources (secure storage, cache)
│   └── remote/            # Remote data sources (API services)
├── domain/                # Domain layer
│   ├── entity/            # Core entities
│   ├── repository/        # Repository interfaces + implementations
│   └── usecase/           # Use case definitions
├── presentation/          # Presentation layer
│   └── user/              # Feature module
│       ├── redux/         # Actions, state, reducer, middleware
│       ├── view_model/    # What each page reads from the store
│       ├── page/          # UI pages (StoreConnector)
│       └── widget/        # Feature widgets
├── shared/
│   ├── core/
│   │   ├── alice/         # HTTP inspector
│   │   ├── base/          # Base classes (Failure, BaseState, Repository, RemoteSource, UseCase)
│   │   ├── di/            # get_it + injectable setup
│   │   ├── network/       # ApiClient, error mapping
│   │   ├── redux/         # AppState, root reducer, store factory
│   │   ├── routes/        # go_router config & paths
│   │   └── core_module.dart  # Third-party types for DI (Dio, secure storage, navigator key)
│   └── utils/             # Reusable utility functions
└── main.dart              # App entry point
```

Generated files are written next to their source in a `generated/` folder (see `build.yaml`), except `di.config.dart`, which injectable writes beside `di.dart`.

## 🔁 Data Flow

```
UserPage ── StoreConnector<AppState, UserListViewModel>(distinct: true)
   │  dispatch(FetchUsersAction)
   ▼
UserMiddleware ── GetUsersUseCase ── UserRepository ── UserRemoteSource ── ApiClient → Dio
   │  dispatch(FetchUsersSucceededAction | FetchUsersFailedAction)
   ▼
userReducer (pure) ── UserState.users: BaseState<List<UserEntity>>
   │
   ▼
UserListViewModel changed? ── rebuild
```

- **Actions** are sealed classes, so reducers `switch` over them exhaustively.
- **`BaseState`** (`Initial` / `Loading` / `Success` / `Error`) compares by value, and view models compare their data only. With `distinct: true`, a page rebuilds only when its own slice changed.
- **Pull-to-refresh** dispatches `FetchUsersAction(refresh: true, completer: ...)`. The list stays on screen, and the completer tells `RefreshIndicator` when to stop.
- **Detail pages** are keyed by user id in `UserState.details`, so pages on the back stack never overwrite each other.

The store takes its use cases as arguments rather than reading `get_it`, so tests build it with fakes:

```dart
final store = createStore(
  getUsers: GetUsersUseCase(mockRepository),
  getUser: GetUserUseCase(mockRepository),
);
```

## 🧩 Adding a Feature

1. **Remote source**: `lib/data/remote/<feature>/<feature>_remote_source.dart` extending `BaseRemoteSource`, annotated `@lazySingleton`.
2. **Entity**: `lib/domain/entity/<feature>/<feature>_entity.dart` annotated with `@JsonSerializable()`.
3. **Repository**: interface + `Impl` extending `BaseRepository`, annotated `@LazySingleton(as: ...)`.
4. **Use case**: extend `UseCase<Either<Failure, T>, Params>`, annotated `@injectable`.
5. **Redux**: in `presentation/<feature>/redux/` add the actions, the state slice, a pure reducer and the middleware. Register the slice in `AppState` and `appReducer`, and the middleware in `createStore`.
6. **View model + page**: a view model with data-only equality, and a page using `StoreConnector(distinct: true)`. Register the page in `app_router.dart`.
7. Run `build_runner`.

## 🛠️ Setup

1. Clone the repository:
   ```bash
   git clone https://github.com/renaldi2108/boilerplate-flutter-redux.git
   ```
2. Install dependencies (the Flutter version is pinned in `.fvmrc`):
   ```bash
   fvm use
   fvm flutter pub get
   ```
3. Generate code:
   ```bash
   fvm dart run build_runner build
   ```
4. Run the app (optionally with a custom API base URL):
   ```bash
   fvm flutter run --dart-define=BASE_URL=https://jsonplaceholder.typicode.com
   ```

## 🧪 Testing

| Suite | Location | What it covers |
|---|---|---|
| Unit | `test/data`, `test/domain`, `test/shared` | Sources, repositories, use cases, entities, `ApiClient`, error mapping, the injectable graph, Dio interceptors, `BaseState` equality |
| Redux | `test/presentation/**/redux` | Every reducer branch, middleware on the real store (success, failure, thrown errors, completers), state equality |
| View model | `test/presentation/**/view_model` | Data-only equality and the actions each callback dispatches |
| Widget | `test/presentation/**/page`, `test/main_test.dart` | Loading, data, error + Retry, pull-to-refresh without a spinner, navigation without refetching, Alice, app bootstrap |
| Integration | `integration_test/` | Full app on a device: the real stack with an in-memory backend (`app_flow_test.dart`) and a smoke test against the live API (`live_api_test.dart`) |

`test/` mirrors `lib/`. Shared helpers live in `test/helpers/`, including `FakeHttpAdapter`, an in-memory backend for Dio that keeps the whole network stack real in tests.

```bash
# unit + widget tests with coverage (fails below 100%)
fvm flutter test --coverage
fvm dart run tool/coverage.dart            # or --min=90

# integration tests (emulator or device)
fvm flutter test integration_test -d <device-id>
```

`tool/coverage.dart` removes generated files from `coverage/lcov.info`, writes `coverage/lcov.filtered.info`, lists any uncovered lines, and also flags `lib/` files that no test imports. Without that check, such files would be left out of the percentage entirely.

## 📦 Dependencies

- `redux` & `flutter_redux` for state management.
- `injectable` & `get_it` for dependency injection.
- `go_router` for navigation.
- `dio` & `pretty_dio_logger` for HTTP requests.
- `alice` & `alice_dio` for debugging.
- `fpdart` for functional programming (`Either`).
- `json_serializable` for JSON models.
- `flutter_secure_storage` for token storage.
- `mocktail` & `integration_test` for testing.

## 🤝 Contributions

Contributions are welcome! Feel free to open issues or submit pull requests.

## 📄 License

This project is licensed under the MIT License.
