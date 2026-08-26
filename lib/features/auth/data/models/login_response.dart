import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/json_values.dart';
import 'user_model.dart';

class LoginResponse {
  const LoginResponse({required this.code, required this.message, this.userId});

  final int code;
  final String message;
  final int? userId;

  factory LoginResponse.fromJson(dynamic raw) {
    final json = JsonValues.unwrapRpc(raw);
    return LoginResponse(
      code: JsonValues.asInt(json['code']),
      message: JsonValues.asString(
        json['message'],
        fallback: 'Something went wrong. Please try again.',
      ),
      userId: JsonValues.asIntOrNull(json['user_id']),
    );
  }

  UserModel toUser(String login) {
    final id = userId;
    if (id == null) {
      throw const AuthException(
        message: 'We could not sign you in. Please try again.',
      );
    }
    return UserModel.fromLogin(userId: id, login: login);
  }
}
