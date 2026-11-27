part of 'network_util.dart';

String handleError(DioException error) {
  if (error.response != null) {
    return _handleHttpError(error.response?.statusCode);
  }

  switch (error.type) {
    case DioExceptionType.connectionTimeout:
      return 'Connection Timeout';
    case DioExceptionType.sendTimeout:
      return 'Send Timeout';
    case DioExceptionType.receiveTimeout:
      return 'Receive Timeout';
    case DioExceptionType.cancel:
      return 'Request Cancelled';
    case DioExceptionType.connectionError:
      return 'No Internet Connection';
    case DioExceptionType.unknown:
      return error.message ?? 'Unexpected Error';
    default:
      return 'Unknown Error';
  }
}

String _handleHttpError(int? statusCode) {
  switch (statusCode) {
    case null:
      return 'Unknown HTTP Error';
    case 400:
      return 'Bad Request';
    case 401:
      return 'Unauthorized';
    case 403:
      return 'Forbidden';
    case 404:
      return 'Not Found';
    case 500:
      return 'Internal Server Error';
    default:
      return 'HTTP Error: $statusCode';
  }
}
