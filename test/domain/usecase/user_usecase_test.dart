import 'package:boilerplate/domain/usecase/user/user_usecase.dart';
import 'package:boilerplate/shared/core/base/failure.dart';
import 'package:boilerplate/shared/core/base/usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/mocks.dart';

void main() {
  late MockUserRepository repository;

  setUp(() => repository = MockUserRepository());

  test('GetUsersUseCase delegates to repository.users()', () async {
    when(() => repository.users()).thenAnswer((_) async => Right(users));

    final result = await GetUsersUseCase(repository)(const NoParams());

    expect(result.getRight().toNullable(), users);
  });

  test('GetUserUseCase delegates to repository.user(id)', () async {
    when(() => repository.user(2)).thenAnswer((_) async => const Left(Failure('Not Found', statusCode: 404)));

    final result = await GetUserUseCase(repository)(2);

    expect(result.getLeft().toNullable()!.statusCode, 404);
    verify(() => repository.user(2)).called(1);
  });
}
