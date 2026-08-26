import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../utils/json_values.dart';

class SessionSnapshot {
  const SessionSnapshot({
    required this.userId,
    required this.userJson,
    required this.rememberedEmail,
    required this.rememberedPassword,
    required this.selectedConfigId,
  });

  final int? userId;
  final Map<String, dynamic>? userJson;
  final String? rememberedEmail;
  final String? rememberedPassword;
  final int? selectedConfigId;

  bool get hasSession => userId != null && userId! > 0;
}

class SessionService {
  SessionService({SharedPreferences? preferences}) : _prefs = preferences;

  static const userIdKey = 'auth_user_id';
  static const _userKey = 'auth_user';
  static const _rememberKey = 'remembered_email';
  static const _rememberPasswordKey = 'remembered_password';
  static const _configKey = 'selected_config_id';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _store() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<SessionSnapshot> read() async {
    final prefs = await _store();
    return SessionSnapshot(
      userId: _readUserId(prefs),
      userJson: JsonValues.asMap(prefs.getString(_userKey)),
      rememberedEmail: prefs.getString(_rememberKey),
      rememberedPassword: prefs.getString(_rememberPasswordKey),
      selectedConfigId: prefs.getInt(_configKey),
    );
  }

  Future<void> saveSession({
    required int userId,
    required Map<String, dynamic> userJson,
    required bool rememberMe,
    required String email,
    required String password,
  }) async {
    final prefs = await _store();
    await prefs.setInt(userIdKey, userId);
    await prefs.setString(_userKey, jsonEncode(userJson));
    if (rememberMe) {
      await prefs.setString(_rememberKey, email);
      await prefs.setString(_rememberPasswordKey, password);
    } else {
      await prefs.remove(_rememberKey);
      await prefs.remove(_rememberPasswordKey);
    }
  }

  Future<void> saveSelectedConfigId(int? configId) async {
    final prefs = await _store();
    if (configId == null) {
      await prefs.remove(_configKey);
    } else {
      await prefs.setInt(_configKey, configId);
    }
  }

  Future<void> clearSession({bool keepRememberedCredentials = true}) async {
    final prefs = await _store();
    await prefs.remove(userIdKey);
    await prefs.remove(_userKey);
    await prefs.remove(_configKey);
    if (!keepRememberedCredentials) {
      await prefs.remove(_rememberKey);
      await prefs.remove(_rememberPasswordKey);
    }
  }

  int? _readUserId(SharedPreferences prefs) {
    final asInt = prefs.getInt(userIdKey);
    if (asInt != null && asInt > 0) return asInt;
    return JsonValues.asIntOrNull(prefs.getString(userIdKey));
  }
}
