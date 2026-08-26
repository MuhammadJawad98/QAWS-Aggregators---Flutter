import '../entities/user.dart';

class AuthSession {
  const AuthSession({required this.user});

  final User user;
}

class RememberedCredentials {
  const RememberedCredentials({this.username, this.password});

  final String? username;
  final String? password;

  bool get hasUsername => username != null && username!.isNotEmpty;
  bool get hasPassword => password != null && password!.isNotEmpty;
}

abstract class AuthRepository {
  Future<AuthSession?> restoreSession();

  Future<AuthSession> login({
    required String email,
    required String password,
    required bool rememberMe,
  });

  Future<void> logout();

  Future<RememberedCredentials> rememberedCredentials();
}
