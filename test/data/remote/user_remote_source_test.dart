import 'package:boilerplate/data/remote/user/user_remote_source.dart';
import 'package:boilerplate/shared/core/network/network_util.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/mocks.dart';

void main() {
  late MockApiClient apiClient;
  late UserRemoteSource remoteSource;

  setUp(() {
    apiClient = MockApiClient();
    remoteSource = UserRemoteSource(apiClient);
  });

  void stubGet(String endpoint, ApiResponse response) {
    when(() => apiClient.exec(
          ApiMethod.get,
          endpoint,
          dataParameters: any(named: 'dataParameters'),
          queryParameters: any(named: 'queryParameters'),
        )).thenAnswer((_) async => response);
  }

  test('users() returns Right with raw json', () async {
    stubGet('/users', ApiResponse.success(usersJson));

    expect((await remoteSource.users()).getRight().toNullable(), usersJson);
  });

  test('user(id) calls /users/{id}', () async {
    stubGet('/users/1', ApiResponse.success(usersJson.first));

    expect((await remoteSource.user(1)).getRight().toNullable(), usersJson.first);
  });

  test('returns Left with message and status code when request fails', () async {
    stubGet('/users/99', ApiResponse.error('Not Found', statusCode: 404));

    final failure = (await remoteSource.user(99)).getLeft().toNullable()!;
    expect(failure.message, 'Not Found');
    expect(failure.statusCode, 404);
  });

  test('falls back to a generic message when error is null', () async {
    stubGet('/users', ApiResponse.error(null));

    expect((await remoteSource.users()).getLeft().toNullable()!.message, 'Unknown error occurred');
  });
}
