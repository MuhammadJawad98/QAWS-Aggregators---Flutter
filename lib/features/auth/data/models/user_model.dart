import '../../../../core/utils/json_values.dart';
import '../../domain/entities/user.dart';

class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.role = 'Cashier',
  });

  final String id;
  final String name;
  final String email;
  final String role;

  User toEntity() => User(id: id, name: name, email: email, role: role);

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'role': role,
  };

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final id =
        JsonValues.asStringOrNull(json['id']) ??
        JsonValues.asStringOrNull(json['user_id']);
    if (id == null) {
      throw const FormatException('Saved user is missing an id.');
    }
    return UserModel(
      id: id,
      name:
          JsonValues.asStringOrNull(json['name']) ??
          JsonValues.asStringOrNull(json['email']) ??
          'Cashier',
      email: JsonValues.asString(json['email']),
      role: JsonValues.asString(json['role'], fallback: 'Cashier'),
    );
  }

  factory UserModel.fromLogin({required int userId, required String login}) {
    final name = login.contains('@') ? login.split('@').first : login;
    return UserModel(
      id: '$userId',
      name: name.isEmpty ? 'Cashier' : name,
      email: login,
    );
  }
}
