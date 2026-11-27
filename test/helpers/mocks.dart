import 'package:boilerplate/data/remote/user/user_remote_source.dart';
import 'package:boilerplate/domain/repository/user/user_repository.dart';
import 'package:boilerplate/domain/usecase/user/user_usecase.dart';
import 'package:boilerplate/shared/core/network/network_util.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mocktail/mocktail.dart';

class MockDio extends Mock implements Dio {}

class MockApiClient extends Mock implements ApiClient {}

class MockUserRemoteSource extends Mock implements UserRemoteSource {}

class MockUserRepository extends Mock implements UserRepository {}

class MockGetUsersUseCase extends Mock implements GetUsersUseCase {}

class MockGetUserUseCase extends Mock implements GetUserUseCase {}

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}
