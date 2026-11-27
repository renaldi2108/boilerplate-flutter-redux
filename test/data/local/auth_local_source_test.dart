import 'package:boilerplate/data/local/auth_local_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';

void main() {
  late MockFlutterSecureStorage storage;
  late AuthLocalSource source;

  setUp(() {
    storage = MockFlutterSecureStorage();
    source = AuthLocalSource(storage);
  });

  test('getToken reads the access token', () async {
    when(() => storage.read(key: 'access_token')).thenAnswer((_) async => 'abc');

    expect(await source.getToken(), 'abc');
  });

  test('saveToken writes the access token', () async {
    when(() => storage.write(key: any(named: 'key'), value: any(named: 'value'))).thenAnswer((_) async {});

    await source.saveToken('abc');

    verify(() => storage.write(key: 'access_token', value: 'abc')).called(1);
  });

  test('clearToken deletes the access token', () async {
    when(() => storage.delete(key: any(named: 'key'))).thenAnswer((_) async {});

    await source.clearToken();

    verify(() => storage.delete(key: 'access_token')).called(1);
  });
}
