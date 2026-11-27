part of 'network_util.dart';

@lazySingleton
class ApiClient {
  final Dio _dio;

  ApiClient(this._dio);

  Future<ApiResponse> exec(
    ApiMethod method,
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? dataParameters,
  }) async {
    try {
      final response = await _executeRequest(
        method,
        endpoint,
        queryParameters: queryParameters,
        dataParameters: dataParameters,
      );
      return ApiResponse.success(response.data);
    } on DioException catch (e) {
      return ApiResponse.error(handleError(e), statusCode: e.response?.statusCode);
    } catch (e) {
      // Catch any other errors not related to Dio
      return ApiResponse.error('An unknown error occurred');
    }
  }

  Future<Response> _executeRequest(
    ApiMethod method,
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? dataParameters,
  }) {
    switch (method) {
      case ApiMethod.get:
        return _dio.get(endpoint, queryParameters: queryParameters);
      case ApiMethod.post:
        return _dio.post(
          endpoint,
          queryParameters: queryParameters,
          data: dataParameters,
          options: Options(headers: {
            HttpHeaders.contentTypeHeader: 'application/json',
            HttpHeaders.acceptHeader: '*/*',
          }),
        );
      case ApiMethod.delete:
        return _dio.delete(endpoint, queryParameters: queryParameters, data: dataParameters);
      case ApiMethod.put:
        return _dio.put(endpoint, queryParameters: queryParameters, data: dataParameters);
    }
  }
}

enum ApiMethod { get, post, delete, put }
