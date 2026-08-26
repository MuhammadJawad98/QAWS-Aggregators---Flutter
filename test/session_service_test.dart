import 'package:flutter_test/flutter_test.dart';
import 'package:qaws_aggregator/core/services/session_service.dart';
import 'package:qaws_aggregator/features/auth/data/models/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('saves user id and restores a session without login', () async {
    SharedPreferences.setMockInitialValues({});
    final session = SessionService();

    await session.saveSession(
      userId: 12761,
      userJson: UserModel.fromLogin(userId: 12761, login: 'cashier').toJson(),
      rememberMe: true,
      email: 'cashier',
      password: 'secret',
    );

    final snapshot = await session.read();
    expect(snapshot.userId, 12761);
    expect(snapshot.hasSession, isTrue);
  });

  test(
    'restores a session from user id even if user json is missing',
    () async {
      SharedPreferences.setMockInitialValues({SessionService.userIdKey: 12761});

      final snapshot = await SessionService().read();
      expect(snapshot.userId, 12761);
      expect(snapshot.hasSession, isTrue);
      expect(snapshot.userJson, isNull);
    },
  );
}
