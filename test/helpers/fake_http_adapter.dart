import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

class FakeResponse {
  final int statusCode;
  final Object? body;
  final DioExceptionType? errorType;
  final Duration delay;

  const FakeResponse(this.statusCode, this.body, {this.delay = Duration.zero}) : errorType = null;

  /// Simulates a transport-level failure (timeout, no connection, ...).
  const FakeResponse.error(DioExceptionType this.errorType, {this.delay = Duration.zero})
      : statusCode = 0,
        body = null;
}

/// In-memory HTTP backend for Dio. Routes are keyed by `'METHOD /path'`
/// and can be swapped mid-test to simulate a server that recovers.
class FakeHttpAdapter implements HttpClientAdapter {
  final Map<String, FakeResponse> routes;
  final List<RequestOptions> requests = [];

  FakeHttpAdapter([Map<String, FakeResponse>? routes]) : routes = routes ?? {};

  int countOf(String route) => requests.where((r) => '${r.method} ${r.path}' == route).length;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final response = routes['${options.method} ${options.path}'] ?? const FakeResponse(404, {'message': 'Not Found'});
    if (response.delay > Duration.zero) await Future<void>.delayed(response.delay);

    if (response.errorType != null) {
      throw DioException(requestOptions: options, type: response.errorType!);
    }
    return ResponseBody.fromString(
      jsonEncode(response.body),
      response.statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio fakeDio(FakeHttpAdapter adapter) =>
    Dio(BaseOptions(baseUrl: 'https://fake.api'))..httpClientAdapter = adapter;
