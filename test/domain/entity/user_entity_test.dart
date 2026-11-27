import 'package:boilerplate/domain/entity/user/user_entity.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixtures.dart';

void main() {
  test('fromJson/toJson round trip keeps every field', () {
    for (final json in usersJson) {
      final user = UserEntity.fromJson(json);
      expect(user.toJson(), {'phone': null, 'website': null, ...json});
    }
  });

  test('fromJson throws when a required field is missing', () {
    expect(() => UserEntity.fromJson({'id': 1}), throwsA(isA<TypeError>()));
  });
}
