import 'package:boilerplate/data/remote/user/user_remote_source.dart';
import 'package:boilerplate/domain/entity/user/user_entity.dart';
import 'package:boilerplate/shared/core/base/failure.dart';
import 'package:boilerplate/shared/core/base/repository.dart';
import 'package:boilerplate/shared/utils/json_utils.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

abstract class UserRepository {
  Future<Either<Failure, List<UserEntity>>> users();

  Future<Either<Failure, UserEntity>> user(int id);
}

@LazySingleton(as: UserRepository)
class UserRepositoryImpl extends BaseRepository implements UserRepository {
  final UserRemoteSource _remoteSource;

  UserRepositoryImpl(this._remoteSource);

  @override
  Future<Either<Failure, List<UserEntity>>> users() => handleRemoteResponse(
        _remoteSource.users(),
        (data) => JsonUtils.convertList(data as List, UserEntity.fromJson),
      );

  @override
  Future<Either<Failure, UserEntity>> user(int id) => handleRemoteResponse(
        _remoteSource.user(id),
        (data) => UserEntity.fromJson(data as Map<String, dynamic>),
      );
}
