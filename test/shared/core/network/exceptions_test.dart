import 'package:boilerplate/shared/core/network/network_util.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final request = RequestOptions(path: '/users');

  DioException transportError(DioExceptionType type, {String? message}) =>
      DioException(requestOptions: request, type: type, message: message);

  DioException httpError(int? statusCode) => DioException(
        requestOptions: request,
        type: DioExceptionType.badResponse,
        response: Response(requestOptions: request, statusCode: statusCode),
      );

  group('handleError maps transport errors', () {
    final cases = {
      DioExceptionType.connectionTimeout: 'Connection Timeout',
      DioExceptionType.sendTimeout: 'Send Timeout',
      DioExceptionType.receiveTimeout: 'Receive Timeout',
      DioExceptionType.cancel: 'Request Cancelled',
      DioExceptionType.connectionError: 'No Internet Connection',
      DioExceptionType.badCertificate: 'Unknown Error',
    };
    cases.forEach((type, message) {
      test('${type.name} -> $message', () {
        expect(handleError(transportError(type)), message);
      });
    });

    test('unknown uses the exception message when present', () {
      expect(handleError(transportError(DioExceptionType.unknown, message: 'Socket closed')), 'Socket closed');
    });

    test('unknown falls back to Unexpected Error', () {
      expect(handleError(transportError(DioExceptionType.unknown)), 'Unexpected Error');
    });
  });

  group('handleError maps HTTP status codes', () {
    final cases = {
      null: 'Unknown HTTP Error',
      400: 'Bad Request',
      401: 'Unauthorized',
      403: 'Forbidden',
      404: 'Not Found',
      500: 'Internal Server Error',
      502: 'HTTP Error: 502',
    };
    cases.forEach((code, message) {
      test('$code -> $message', () {
        expect(handleError(httpError(code)), message);
      });
    });
  });
}
