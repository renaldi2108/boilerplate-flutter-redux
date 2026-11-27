part of 'network_util.dart';

class ApiResponse {
  final bool isSuccess;
  final dynamic data;
  final String? error;
  final int? statusCode;

  ApiResponse.success(this.data)
      : isSuccess = true,
        error = null,
        statusCode = null;

  ApiResponse.error(this.error, {this.statusCode})
      : isSuccess = false,
        data = null;
}
