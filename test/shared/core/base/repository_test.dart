import 'package:boilerplate/shared/core/base/failure.dart';
import 'package:boilerplate/shared/core/base/repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

class TestRepository extends BaseRepository {}

void main() {
  final repository = TestRepository();
  String parseName(dynamic json) => (json as Map<String, dynamic>)['name'] as String;

  Future<Either<Failure, String>> handle(dynamic response, {bool useBaseResponse = false}) =>
      repository.handleRemoteResponse(
        Future.value(Right(response)),
        parseName,
        useBaseResponse: useBaseResponse,
      );

  group('handleRemoteResponse (plain response)', () {
    test('maps raw json', () async {
      final result = await handle({'name': 'Leanne'});
      expect(result.getRight().toNullable(), 'Leanne');
    });

    test('returns parse Failure when mapper throws', () async {
      final result = await handle(['not', 'a', 'map']);
      expect(result.getLeft().toNullable()!.message, startsWith('Failed to parse response'));
    });

    test('forwards remote Failure without calling the mapper', () async {
      final result = await repository.handleRemoteResponse<String>(
        Future.value(const Left(Failure('Timeout'))),
        (_) => fail('mapper must not be called'),
      );
      expect(result.getLeft().toNullable()!.message, 'Timeout');
    });
  });

  group('handleRemoteResponse (BaseEntity envelope)', () {
    test('unwraps data when code is 200', () async {
      final result = await handle(
        {'code': 200, 'status': 'OK', 'data': {'name': 'Ervin'}},
        useBaseResponse: true,
      );
      expect(result.getRight().toNullable(), 'Ervin');
    });

    test('returns envelope error and code when code is not 200', () async {
      final result = await handle(
        {'code': 422, 'status': 'FAILED', 'error': 'Invalid email'},
        useBaseResponse: true,
      );
      final failure = result.getLeft().toNullable()!;
      expect(failure.message, 'Invalid email');
      expect(failure.statusCode, 422);
    });

    test('returns Unknown error when code is 200 but data is missing', () async {
      final result = await handle({'code': 200, 'status': 'OK'}, useBaseResponse: true);
      expect(result.getLeft().toNullable()!.message, 'Unknown error');
    });
  });
}
