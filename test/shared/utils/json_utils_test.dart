import 'package:boilerplate/domain/entity/user/user_entity.dart';
import 'package:boilerplate/shared/utils/json_utils.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixtures.dart';

void main() {
  test('convertList maps every item', () {
    final result = JsonUtils.convertList(usersJson, UserEntity.fromJson);
    expect(result.map((u) => u.username), ['Bret', 'Antonette']);
  });

  test('convertToClass maps a single object', () {
    final result = JsonUtils.convertToClass(usersJson.first, UserEntity.fromJson);
    expect(result.name, 'Leanne Graham');
  });
}
