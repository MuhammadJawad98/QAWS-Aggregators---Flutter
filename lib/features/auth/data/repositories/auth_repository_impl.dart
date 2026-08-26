import '../../../../core/errors/app_exception.dart';
import '../../../../core/services/session_service.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote, this._session);

  final AuthRemoteDataSource _remote;
  final SessionService _session;

  @override
  Future<AuthSession?> restoreSession() async {
    final snapshot = await _session.read();
    if (!snapshot.hasSession) return null;
    final userId = snapshot.userId!;
    if (snapshot.userJson != null) {
      try {
        return AuthSession(
          user: UserModel.fromJson(snapshot.userJson!).toEntity(),
        );
      } catch (_) {
        // Fall through and rebuild a minimal user from the saved id.
      }
    }
    return AuthSession(
      user: User(
        id: '$userId',
        name: snapshot.rememberedEmail?.split('@').first ?? 'Cashier',
        email: snapshot.rememberedEmail ?? '',
      ),
    );
  }

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    try {
      final user = await _remote.login(email: email, password: password);
      await _session.saveSession(
        userId: int.parse(user.id),
        userJson: user.toJson(),
        rememberMe: rememberMe,
        email: email.trim(),
        password: password,
      );
      return AuthSession(user: user.toEntity());
    } on AppException {
      rethrow;
    } catch (error) {
      throw UnknownException(cause: error);
    }
  }

  @override
  Future<void> logout() => _session.clearSession();

  @override
  Future<RememberedCredentials> rememberedCredentials() async {
    final snapshot = await _session.read();
    return RememberedCredentials(
      username: snapshot.rememberedEmail,
      password: snapshot.rememberedPassword,
    );
  }
}
