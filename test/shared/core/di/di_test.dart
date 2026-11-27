import 'package:alice_dio/alice_dio_adapter.dart';
import 'package:boilerplate/data/local/auth_local_source.dart';
import 'package:boilerplate/data/remote/user/user_remote_source.dart';
import 'package:boilerplate/domain/repository/user/user_repository.dart';
import 'package:boilerplate/domain/usecase/user/user_usecase.dart';
import 'package:boilerplate/shared/core/alice/app_alice.dart';
import 'package:boilerplate/shared/core/di/di.dart';
import 'package:boilerplate/shared/core/network/network_util.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../../../helpers/di.dart';
import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/mocks.dart';

void main() {
  setUp(setUpTestDependencies);

  test('the whole graph resolves, singletons once and use cases per call', () {
    expect(getIt<UserRepository>(), isA<UserRepositoryImpl>());
    expect(getIt<UserRemoteSource>().apiClient, same(getIt<ApiClient>()));
    expect(getIt<FlutterSecureStorage>(), same(getIt<FlutterSecureStorage>()));
    expect(getIt<GlobalKey<NavigatorState>>(), same(getIt<GlobalKey<NavigatorState>>()));
    expect(getIt<GetUsersUseCase>(), isNot(same(getIt<GetUsersUseCase>())));
    expect(getIt<GetUserUseCase>(), isA<GetUserUseCase>());
  });

  test('dio has base url, timeouts and debug interceptors', () {
    final dio = getIt<Dio>();

    expect(dio.options.baseUrl, 'https://jsonplaceholder.typicode.com');
    expect(dio.options.connectTimeout, const Duration(seconds: 30));
    expect(dio.options.receiveTimeout, const Duration(seconds: 30));
    expect(dio.interceptors.whereType<PrettyDioLogger>(), hasLength(1));
    expect(dio.interceptors.whereType<AliceDioAdapter>().single, same(getIt<AppAlice>().dioAdapter));
  });

  group('auth interceptor', () {
    late MockFlutterSecureStorage storage;

    // Swap secure storage before anything that depends on it is created.
    setUp(() {
      storage = MockFlutterSecureStorage();
      getIt
        ..unregister<FlutterSecureStorage>()
        ..registerLazySingleton<FlutterSecureStorage>(() => storage)
        ..unregister<AuthLocalSource>()
        ..registerLazySingleton(() => AuthLocalSource(getIt()));
    });

    Future<Map<String, dynamic>> sendRequest() async {
      final adapter = FakeHttpAdapter({'GET /users': const FakeResponse(200, [])});
      final dio = getIt<Dio>()..httpClientAdapter = adapter;
      await dio.get('/users');
      return adapter.requests.single.headers;
    }

    test('adds bearer token when one is stored', () async {
      when(() => storage.read(key: 'access_token')).thenAnswer((_) async => 'abc123');

      expect((await sendRequest())['Authorization'], 'Bearer abc123');
    });

    test('sends no Authorization header without a token', () async {
      when(() => storage.read(key: 'access_token')).thenAnswer((_) async => null);

      expect((await sendRequest()).containsKey('Authorization'), isFalse);
    });
  });
}
