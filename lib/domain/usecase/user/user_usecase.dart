import 'package:boilerplate/domain/entity/user/user_entity.dart';
import 'package:boilerplate/domain/repository/user/user_repository.dart';
import 'package:boilerplate/shared/core/base/failure.dart';
import 'package:boilerplate/shared/core/base/usecase.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetUsersUseCase extends UseCase<Either<Failure, List<UserEntity>>, NoParams> {
  final UserRepository _repository;

  GetUsersUseCase(this._repository);

  @override
  Future<Either<Failure, List<UserEntity>>> call(NoParams params) => _repository.users();
}

@injectable
class GetUserUseCase extends UseCase<Either<Failure, UserEntity>, int> {
  final UserRepository _repository;

  GetUserUseCase(this._repository);

  @override
  Future<Either<Failure, UserEntity>> call(int id) => _repository.user(id);
}
