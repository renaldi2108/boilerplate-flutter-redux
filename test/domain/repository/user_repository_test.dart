import 'package:boilerplate/domain/repository/user/user_repository.dart';
import 'package:boilerplate/shared/core/base/failure.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/mocks.dart';

void main() {
  late MockUserRemoteSource remoteSource;
  late UserRepository repository;

  setUp(() {
    remoteSource = MockUserRemoteSource();
    repository = UserRepositoryImpl(remoteSource);
  });

  test('users() maps json list into entities', () async {
    when(() => remoteSource.users()).thenAnswer((_) async => const Right(usersJson));

    final data = (await repository.users()).getRight().toNullable()!;

    expect(data.map((u) => u.name), ['Leanne Graham', 'Ervin Howell']);
  });

  test('user(id) maps a single json object', () async {
    when(() => remoteSource.user(2)).thenAnswer((_) async => Right(usersJson[1]));

    final user = (await repository.user(2)).getRight().toNullable()!;

    expect(user.username, 'Antonette');
    expect(user.phone, isNull);
  });

  test('returns parse Failure when json is malformed', () async {
    when(() => remoteSource.users()).thenAnswer((_) async => const Right({'unexpected': true}));

    expect((await repository.users()).getLeft().toNullable()!.message, startsWith('Failed to parse response'));
  });

  test('forwards remote Failure untouched', () async {
    when(() => remoteSource.user(1)).thenAnswer((_) async => const Left(Failure('Unauthorized', statusCode: 401)));

    expect((await repository.user(1)).getLeft().toNullable()!.statusCode, 401);
  });
}
