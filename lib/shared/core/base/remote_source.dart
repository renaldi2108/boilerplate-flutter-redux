import 'package:boilerplate/shared/core/base/failure.dart';
import 'package:boilerplate/shared/core/network/network_util.dart';
import 'package:fpdart/fpdart.dart';

abstract class BaseRemoteSource {
  final ApiClient apiClient;

  BaseRemoteSource(this.apiClient);

  Future<Either<Failure, dynamic>> executeRequest(
    ApiMethod method,
    String endpoint, {
    Map<String, dynamic>? dataParameters,
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await apiClient.exec(
      method,
      endpoint,
      dataParameters: dataParameters,
      queryParameters: queryParameters,
    );

    if (response.isSuccess) return Right(response.data);
    return Left(Failure(
      response.error ?? 'Unknown error occurred',
      statusCode: response.statusCode,
    ));
  }
}
