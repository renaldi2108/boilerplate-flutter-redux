import 'package:boilerplate/domain/entity/user/user_entity.dart';

const usersJson = [
  {
    'id': 1,
    'name': 'Leanne Graham',
    'username': 'Bret',
    'email': 'Sincere@april.biz',
    'phone': '1-770-736-8031 x56442',
    'website': 'hildegard.org',
  },
  {
    'id': 2,
    'name': 'Ervin Howell',
    'username': 'Antonette',
    'email': 'Shanna@melissa.tv',
  },
];

final users = usersJson.map(UserEntity.fromJson).toList();
