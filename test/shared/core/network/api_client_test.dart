import 'dart:io';

import 'package:boilerplate/shared/core/network/network_util.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/mocks.dart';

void main() {
  late FakeHttpAdapter adapter;
  late ApiClient apiClient;

  setUp(() {
    adapter = FakeHttpAdapter({
      'GET /users': const FakeResponse(200, [{'id': 1}]),
      'POST /users': const FakeResponse(201, {'id': 11}),
      'PUT /users/1': const FakeResponse(200, {'id': 1}),
      'DELETE /users/1': const FakeResponse(200, {}),
      'GET /secret': const FakeResponse(401, {'message': 'nope'}),
      'GET /slow': const FakeResponse.error(DioExceptionType.receiveTimeout),
    });
    apiClient = ApiClient(fakeDio(adapter));
  });

  group('ApiClient.exec', () {
    test('GET sends query parameters and returns data', () async {
      final response = await apiClient.exec(ApiMethod.get, '/users', queryParameters: {'page': 1});

      expect(response.isSuccess, isTrue);
      expect(response.data, [{'id': 1}]);
      expect(response.error, isNull);
      expect(adapter.requests.single.queryParameters, {'page': 1});
    });

    test('POST sends a JSON body with JSON headers', () async {
      final response = await apiClient.exec(ApiMethod.post, '/users', dataParameters: {'name': 'Renaldi'});

      final request = adapter.requests.single;
      expect(response.data, {'id': 11});
      expect(request.data, {'name': 'Renaldi'});
      expect(request.headers[HttpHeaders.contentTypeHeader], 'application/json');
      expect(request.headers[HttpHeaders.acceptHeader], '*/*');
    });

    test('PUT and DELETE hit the right method', () async {
      expect((await apiClient.exec(ApiMethod.put, '/users/1', dataParameters: {'name': 'x'})).isSuccess, isTrue);
      expect((await apiClient.exec(ApiMethod.delete, '/users/1')).isSuccess, isTrue);
      expect(adapter.requests.map((r) => r.method), ['PUT', 'DELETE']);
    });

    test('HTTP errors become ApiResponse.error with status code', () async {
      final response = await apiClient.exec(ApiMethod.get, '/secret');

      expect(response.isSuccess, isFalse);
      expect(response.data, isNull);
      expect(response.error, 'Unauthorized');
      expect(response.statusCode, 401);
    });

    test('transport errors become ApiResponse.error without status code', () async {
      final response = await apiClient.exec(ApiMethod.get, '/slow');

      expect(response.error, 'Receive Timeout');
      expect(response.statusCode, isNull);
    });

    test('non-Dio errors are caught as unknown errors', () async {
      final dio = MockDio();
      when(() => dio.get(any(), queryParameters: any(named: 'queryParameters'))).thenThrow(StateError('bug'));

      final response = await ApiClient(dio).exec(ApiMethod.get, '/users');

      expect(response.isSuccess, isFalse);
      expect(response.error, 'An unknown error occurred');
    });
  });
}
