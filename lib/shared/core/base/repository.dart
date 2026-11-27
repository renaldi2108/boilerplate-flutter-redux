import 'package:boilerplate/shared/core/base/entity.dart';
import 'package:boilerplate/shared/core/base/failure.dart';
import 'package:fpdart/fpdart.dart';

abstract class BaseRepository {
  /// Maps a raw remote result into a domain object.
  ///
  /// Set [useBaseResponse] to `true` when the API wraps its payload in
  /// `{ code, status, data, error }` (see [BaseEntity]).
  Future<Either<Failure, T>> handleRemoteResponse<T>(
    Future<Either<Failure, dynamic>> remoteCall,
    T Function(dynamic) fromJson, {
    bool useBaseResponse = false,
  }) async {
    final res = await remoteCall;
    return res.flatMap((response) {
      try {
        if (!useBaseResponse) return Right(fromJson(response));

        final baseResponse = BaseEntity<T>.fromJson(response, fromJson);
        if (baseResponse.code == 200 && baseResponse.data != null) {
          return Right(baseResponse.data as T);
        }
        return Left(Failure(
          baseResponse.error ?? 'Unknown error',
          statusCode: baseResponse.code,
        ));
      } catch (e) {
        return Left(Failure('Failed to parse response: $e'));
      }
    });
  }
}
