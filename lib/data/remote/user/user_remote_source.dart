import 'package:boilerplate/shared/core/base/failure.dart';
import 'package:boilerplate/shared/core/base/remote_source.dart';
import 'package:boilerplate/shared/core/network/network_util.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class UserRemoteSource extends BaseRemoteSource {
  UserRemoteSource(super.apiClient);

  Future<Either<Failure, dynamic>> users() => executeRequest(ApiMethod.get, '/users');

  Future<Either<Failure, dynamic>> user(int id) => executeRequest(ApiMethod.get, '/users/$id');
}
