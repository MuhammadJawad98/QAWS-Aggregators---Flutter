import 'package:flutter/foundation.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';

enum AuthStatus {
  initial,
  initializing,
  unauthenticated,
  authenticating,
  authenticated,
  error,
}

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository);

  final AuthRepository _repository;

  AuthStatus _status = AuthStatus.initial;
  User? _user;
  String? _errorMessage;
  String? _rememberedEmail;
  String? _rememberedPassword;

  AuthStatus get status => _status;
  User? get user => _user;
  String? get errorMessage => _errorMessage;
  String? get rememberedEmail => _rememberedEmail;
  String? get rememberedPassword => _rememberedPassword;
  bool get isAuthenticated =>
      _status == AuthStatus.authenticated && _user != null;
  bool get isInitializing =>
      _status == AuthStatus.initial || _status == AuthStatus.initializing;
  bool get isAuthenticating => _status == AuthStatus.authenticating;

  Future<void> initialize() async {
    if (_status == AuthStatus.initializing) return;
    _status = AuthStatus.initializing;
    notifyListeners();

    try {
      final remembered = await _repository.rememberedCredentials();
      _rememberedEmail = remembered.username;
      _rememberedPassword = remembered.password;
      final session = await _repository.restoreSession();
      if (session != null) {
        _user = session.user;
        _status = AuthStatus.authenticated;
      } else {
        _status = AuthStatus.unauthenticated;
      }
    } catch (error) {
      _status = AuthStatus.unauthenticated;
      _errorMessage = ErrorMapper.userMessage(error);
    }
    notifyListeners();
  }

  Future<bool> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    _status = AuthStatus.authenticating;
    _errorMessage = null;
    notifyListeners();

    try {
      final session = await _repository.login(
        email: email,
        password: password,
        rememberMe: rememberMe,
      );
      _user = session.user;
      if (rememberMe) {
        _rememberedEmail = email.trim();
        _rememberedPassword = password;
      } else {
        _rememberedEmail = null;
        _rememberedPassword = null;
      }
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } catch (error) {
      _status = AuthStatus.error;
      _errorMessage = ErrorMapper.userMessage(error);
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    if (_status == AuthStatus.error) {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }
}
