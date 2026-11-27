import 'package:json_annotation/json_annotation.dart';

part 'generated/user_entity.g.dart';

@JsonSerializable()
class UserEntity {
  final int id;
  final String name;
  final String username;
  final String email;
  final String? phone;
  final String? website;

  const UserEntity({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    this.phone,
    this.website,
  });

  factory UserEntity.fromJson(Map<String, dynamic> json) => _$UserEntityFromJson(json);

  Map<String, dynamic> toJson() => _$UserEntityToJson(this);
}
